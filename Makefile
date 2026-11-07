DOCKER_COMPOSE = docker compose --env-file .env --env-file .env.local --progress quiet

DOCKER_REGISTRY = ghcr.io

# Assign PWD explicitly, as PWD is user home when called via ansible make module
PWD :=  $(abspath $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST))))))

# Read environment variable files, in case they exist
-include .env .env.local

# Default target when running `make`
.PHONY: all
all: docker-up

# SFTP server config
etc/sftp/users.conf:
	mkdir -p etc/sftp
	touch etc/sftp/users.conf
etc/sftp/ssh_host_ed25519_key:
	mkdir -p etc/sftp
	ssh-keygen -f etc/sftp/ssh_host_ed25519_key -t ed25519 -N '' -C 'MobiData BW SFTP server' -q
etc/sftp/ssh_host_rsa_key:
	mkdir -p etc/sftp
	ssh-keygen -f etc/sftp/ssh_host_rsa_key -t rsa -b 4096 -N '' -C 'MobiData BW SFTP server' -q

.PHONY: init
init: etc/sftp/users.conf etc/sftp/ssh_host_ed25519_key etc/sftp/ssh_host_rsa_key
	mkdir -p var/gtfs
	touch -a var/gtfs/pgbouncer-dsn.txt
	mkdir -p var/geoserver/datadir
	touch -a var/geoserver/datadir/global.xml
	mkdir -p var/geoserver/gwc_cache_dir
	mkdir -p var/log/traefik
	mkdir -p var/log/geoserver/tomcat
	mkdir -p var/log/geoserver/geoserver
	mkdir -p var/log/goaccess
	mkdir -p var/goaccess/data
	mkdir -p var/goaccess/report
	mkdir -p var/ocpdb/logs
	mkdir -p var/ocpdb/temp
	mkdir -p var/park-api/logs
	mkdir -p var/park-api/temp
	mkdir -p var/gbfs/temp
	mkdir -p var/www/datasets/traffic/incidents-bw
	mkdir -p var/dagster/tmp

# Container management
# --------------------

# Login to Docker registry
.PHONY: docker-login
docker-login:
	docker login $(DOCKER_REGISTRY)

# Builds and starts all docker containers. Supports starting by SERVICE (e.g. `make docker-up SERVICE=redis`)
.PHONY: docker-up
docker-up: init
	$(DOCKER_COMPOSE) up --wait-timeout 900 $(SERVICE)

# Start containers in background (or recreate containers while they are running attached to another terminal). Supports starting or
# restarting by SERVICE (e.g. `make docker-up-detached SERVICE=redis`)
.PHONY: docker-up-detached
docker-up-detached: init
	$(DOCKER_COMPOSE) up --detach --wait --wait-timeout 900 $(SERVICE)
	# Reload geoserver config. Might fail with service "geoserver"
	# is not running if geoserver has not yet been started. This can be ignored
	$(DOCKER_COMPOSE) exec geoserver /usr/local/bin/geoserver-rest-reload.sh || true

.PHONY: docker-down
docker-down:
	$(DOCKER_COMPOSE) down --remove-orphans --timeout 60 $(SERVICE)

.PHONY: docker-kill
docker-kill:
	$(DOCKER_COMPOSE) kill --remove-orphans $(SERVICE)

# Restart all containers (default) or only the containers specified by SERVICE (e.g. `make docker-restart SERVICE=redis`)
.PHONY: docker-restart
docker-restart: init
	$(DOCKER_COMPOSE) restart $(SERVICE)

# Pull all images or only the containers specified by SERVICE (e.g. `make docker-pull SERVICE=redis`)
.PHONY: docker-pull
docker-pull:
	$(DOCKER_COMPOSE) --profile import-new-gtfs,import-access-logs pull $(SERVICE)

# Tear down all containers and delete all volumes
.PHONY: docker-purge
docker-purge:
	$(DOCKER_COMPOSE) down --remove-orphans --volumes

# Prints the entire Compose config, with environment variables filled in.
# Optionally, a SERVICE can be specified to restrict the config.
.PHONY: docker-config
docker-config:
	$(DOCKER_COMPOSE) config $(SERVICE)

# Lists all docker containers. Supports filtering by SERVICE (e.g. `make docker-ps SERVICE=lamassu`).
.PHONY: docker-ps
docker-ps:
	$(DOCKER_COMPOSE) ps $(SERVICE)

.PHONY: docker-container-ip
docker-container-ip:
	@docker inspect "$$($(DOCKER_COMPOSE) ps $(SERVICE) --format '{{print .Name}}')" | jq -rc '.[0].NetworkSettings.Networks.ipl_ipl.IPAddress'

# Geoserver management
# --------------------

.PHONY: reload-geoserver
reload-geoserver:
	$(DOCKER_COMPOSE) exec geoserver /usr/local/bin/geoserver-rest-reload.sh

# Syncs Geoserver's var workspace dir to etc, excluding the overwritten datastore.xml
.PHONY: prepare-geoserver-workspace-for-commit
prepare-geoserver-workspace-for-commit:
	rsync -av --exclude='*/datastore.xml' var/geoserver/datadir/workspaces etc/geoserver
	rsync -av var/geoserver/datadir/gwc etc/geoserver
	rsync -av var/geoserver/datadir/gwc-layers etc/geoserver

# GTFS data management
# --------------------

.PHONY: import-new-gtfs
import-new-gtfs: init
	$(DOCKER_COMPOSE) build main-gtfs-importer amarillo-gtfs-importer
	$(DOCKER_COMPOSE) --profile import-new-gtfs run --rm main-gtfs-importer
	# > To reload the configuration via signal, send a SIGUSR2 signal to the server process.
	# Note: We assume here that the PostgREST process is the container's root/only process.
	$(DOCKER_COMPOSE) --profile import-new-gtfs kill --signal USR2 main-gtfs-api
	$(DOCKER_COMPOSE) --profile import-new-gtfs run --rm amarillo-gtfs-importer

.PHONY: gtfs-db-psql
gtfs-db-psql:
	$(DOCKER_COMPOSE) exec gtfs-db /bin/sh -c 'env PGUSER="$$POSTGRES_USER" PGPASSWORD="$$POSTGRES_PASSWORD" PGDATABASE="$$POSTGRES_DB" psql'

.PHONY: main-gtfs-latest-import
main-gtfs-latest-import:
	$(DOCKER_COMPOSE) exec gtfs-db /bin/sh -c 'env PGUSER="$$POSTGRES_USER" PGPASSWORD="$$POSTGRES_PASSWORD" PGDATABASE="$$POSTGRES_DB" psql -b -t --csv -c "SELECT extract(epoch FROM main_gtfs.gtfs_data_imported_at())::INT || '\''_'\'' || main_gtfs.gtfs_feed_digest()"'
.PHONY: amarillo-gtfs-latest-import
amarillo-gtfs-latest-import:
	$(DOCKER_COMPOSE) exec gtfs-db /bin/sh -c 'env PGUSER="$$POSTGRES_USER" PGPASSWORD="$$POSTGRES_PASSWORD" PGDATABASE="$$POSTGRES_DB" psql -b -t --csv -c "SELECT extract(epoch FROM amarillo_gtfs.gtfs_data_imported_at())::INT || '\''_'\'' || main_gtfs.gtfs_feed_digest()"'



# OCPDB management
# ------------------

.PHONY: ocpdb-upgrade
ocpdb-upgrade:
	$(DOCKER_COMPOSE) exec ocpdb-flask /bin/sh -c 'flask db upgrade'

.PHONY: ocpdb-shell
ocpdb-shell:
	$(DOCKER_COMPOSE) exec ocpdb-flask /bin/sh

.PHONY: ocpdb-re-assign-regionalschluessel
ocpdb-re-assign-regionalschluessel:
	$(DOCKER_COMPOSE) exec ocpdb-flask /bin/sh -c 'flask location assign-regionalschluessel --re-assign'

# ParkAPI management
# ------------------

.PHONY: park-api-upgrade
park-api-upgrade:
	$(DOCKER_COMPOSE) exec park-flask /bin/sh -c 'flask db upgrade'

.PHONY: park-api-shell
park-api-shell:
	$(DOCKER_COMPOSE) exec park-api-flask /bin/sh

# management of Traefik's access logs
# -----------------------------------
TRAEFIK_ACCESS_LOG_FILENAME ?= access.log
.PHONY: import-access-logs
import-access-logs:
	$(DOCKER_COMPOSE) --profile import-access-logs run --rm -e "TRAEFIK_ACCESS_LOG_FILENAME=$(TRAEFIK_ACCESS_LOG_FILENAME)" import-access-logs-into-goaccess
	$(DOCKER_COMPOSE) --profile import-access-logs run --rm --build -e "TRAEFIK_ACCESS_LOG_FILENAME=$(TRAEFIK_ACCESS_LOG_FILENAME)" import-access-logs-into-parquet
