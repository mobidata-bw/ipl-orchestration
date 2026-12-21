# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.8.3`](https://hub.docker.com/layers/library/traefik/v3.8.3/images/sha256-dcd30d229a11fabc2294845349b5a5b12b9d7a7a7fba5fde72c799394e1de56d) ([`v3.8.3` changelog](https://github.com/traefik/traefik/blob/v3.8.3/CHANGELOG.md))
- `gtfs-api-docs`: upgrade to a [temporary custom image](https://github.com/orgs/mobidata-bw/packages/container/elements-cli/1815573486?tag=702c01e) of [`skriptfabrik/elements-cli`](https://github.com/skriptfabrik/elements-cli) – This upgrade fixes [CVE-2026-143945)](https://nodejs.org/en/blog/vulnerability/december-2026-json-parse-vulnerability) in Node.js!
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-e21bd02629d12feae1f30d6d3791a7bd4c1d68d8ecbebeba5099d5f829da7278))

## 2026-12-21
- ⚠️ Split environment/Docker Compose variable `$DOCKER_LOCAL_USER` into two variables `$DOCKER_LOCAL_USER_UID` and `$DOCKER_LOCAL_USER_GID`. If you are using `$DOCKER_LOCAL_USER` (e.g. in `.env.local`) you must adapt your config, otherwise you can ignore this change.
- ⚠️ GeoServer
  - switch to the official Docker image by the GeoServer project
  - switch from v2 to v3 \u2013 This change requires the following migration steps:
    1. shut down the `geoserver` Compose Service via `make docker-down SERVICE=geoserver`
    2. delete `var/geoserver` via `rm -rf var/geoserver` \u2013 Note that this assumes that all configuration has been checked into Git (using `make prepare-geoserver-workspace-for-commit`)!
    3. deploy the new `ipl-orchestration` release using `ipl-ansible`, or
      a. check out the release in Git
      b. run `make docker-up-detached SERVICE=geoserver`
  - move the directory for externally (as in: not by `ipl-orchestration` itself) provided datasets from `var/geoserver/datadir/data/ansible-files` to `var/geoserver/datasets`
- Lamassu: Bump to [lamassu:2026-12-02T13-35-22](https://github.com/entur/lamassu/blob/9ab28504cf3925d0ae780ee83617bf15889a4b11/Changelog.md#130-under-development).
- ⚠️ [ipl dagster pipeline 2026-12-21](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/5eafc8783a2ed51b48b1696728631533475dbc21/CHANGELOG.md#2026-12-21), this includes i.e.
  - [ipl dagster pipelin 2026-12-18]((https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/1223ec3a2fbdb9f2a325535c065f0cbf6d07d524/CHANGELOG.md#2026-12-18)) changes for the GTFS import, see below.
  -  ⚠️ `ipl-db` table `roadworks` changed:
    - new column `schedule`, an OSM Opening Hours string encoding recurring time windows of the roadworks per weekday. As a result, multiple roadworks which were split into individual shorter incidents before are now grouped.
    - new data: short- and long-term roadworks of `Autobahngesellschaft mbH`. Note that these cover complete Germany, not only Baden-Wurttemberg
    - new publication `datasets/traffic/roadworks/roadworks_and_events_bw.cifs.json`, which includes Autobahn roadworks and will eventually replace `datasets/traffic/roadworks/roadworks_cifs.json`


### GTFS import changes

- ⚠️ upgrade `gtfs_importer` to [`postgis-gtfs-importer#v8`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [v8](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/v8), which switches [from a one-database-per-import-based import to a schema-based import](https://github.com/mobidata-bw/postgis-gtfs-importer/pull/41). Migrate as follows:
  1. *Before upgrading to the new `ipl-orchestration` release*,
    - stop all GTFS-related Compose services using `make docker-down SERVICE='gtfs-db gtfs-importer gtfs-api gtfs-api-docs pgbouncer dagster-pipeline geoserver'`;
    - delete `gtfs-db`'s data by running `rm -rf var/gtfs/gtfs-db` (note that you might need administrative permissions because if it's owned by `root`).
  2. Upgrade to the new `ipl-orchestration` release.
  3. Run a GTFS import via `make import-new-gtfs`.
  4. Start the (renamed) services again using `make docker-up-detached SERVICE='gtfs-db gtfs-api gtfs-api-docs pgbouncer dagster-pipeline geoserver'`.


## 2026-12-16

- [OCPDB 2.18.1](https://github.com/binary-butterfly/ocpdb/blob/ece297ad83835417be3fbc387b5366e23873fd4c/CHANGELOG.md#2181)
  - fix per-minute prices in DATEX II: OCPI `TIME` and `PARKING_TIME` prices are per hour

## 2026-12-15

- [ParkAPI 0.55.0](https://github.com/ParkenDD/park-api-v3/blob/eab99acc9f71e86d32b37611758f6ea8fdae85af/CHANGELOG.md#0550)
  - more DATEX II converters and data sources via Mobilithek, new Konstanz disabled converter, Freiburg parking spot type, Esslingen adaptions
  - platform-independent coordinate rounding, Contipark mapping, dependency updates
- [OCPDB 2.18.0](https://github.com/binary-butterfly/ocpdb/blob/08e6242c6842ea6a33959cda01b2a81e9fb1e770/CHANGELOG.md#2180)
  - `modified_since` filter for OCPI endpoints, Mobilithek 503 response mode, Mobilithek push targets via CLI
  - fix `modified` timestamps, tariff association performance improvements, fix database store order
- Lamassu:
  - add `tws_ecarsharing` feed
  - ⚠️ remove `stella` feed

## 2026-12-08

- ⚠️ Lamassu: remove `regiorad_stuttgart` feed
- ⚠️ move `bin/goaccess` to `bin/access-logs/goaccess` – This is only a breaking change if you mount your own scripts to this directory.
- ⚠️ rename Docker Compose profile `import-logs` to `import-access-logs` – This is only a breaking change if you use scripts that rely on this profile.
- ⚠️ rename Docker Compose task `goaccess` to `import-access-logs-into-goaccess` – This is only a breaking change if you run this task by its name.
- add new (opt-in) Docker Compose task `import-access-logs-into-parquet` that imports each `ingress`/Traefik access log file into a corresponding `var/log/traefik/access-$date.log.parquet` for further analysis
- ⚠️ [ipl dagster pipeline 2026-12-07](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/cf69aafbf1aae0c7888d4c4468809c7d122abd39/CHANGELOG.md#2026-12-07). Note that this involves breaking changes for roadworks GeoJSON/GeoParquet consumers (see [changelog](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/cf69aafbf1aae0c7888d4c4468809c7d122abd39/CHANGELOG.md#2026-12-07) for details).

## 2026-12-01

- [OCPDB 2.17.1](https://github.com/binary-butterfly/ocpdb/blob/c34c8ee904c6c8b222508fa088d138a440a13551/CHANGELOG.md#2171)
  - map Datex2 station level prices
  - fix EVSE ID mapping and EVSE schema, improve source status
- OCPDB: add datex2_ewe
- Lamassu: add `dott_friedrichshafen`, `dott_karlsruhe`, `dott_ludwigsburg` feeds
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.35`](https://github.com/skriptfabrik/elements-cli/releases/tag/0.5.35)
- GeoServer: [bump to 2.28.6](https://geoserver.org/announcements/vulnerability/2026/10/19/geoserver-2-28-6-released.html)

## 2026-11-26

- `pgbouncer`: revert upgrade to [`ghcr.io/mobidata-bw/pgbouncer:2026-11-24T13.25.33_5c8a6a0`](https://github.com/mobidata-bw/bitnami-pgbouncer-image/tree/cc990d4186258226c41cf1cf6b75fd37873f9e3e) – The upgrade broke `pgbouncer`'s config reload mechanism because [the `SUSPEND` command is now removed](https://github.com/mobidata-bw/ipl-orchestration/pull/649#pullrequestreview-6060644857).
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.8.0`](https://hub.docker.com/layers/library/traefik/v3.8.0/images/sha256-2e288bd466b23d4c62a76c89ddddb2965798b7a3f925aaa4400982b5028e7f92) ([`v3.8.0` changelog](https://github.com/traefik/traefik/blob/v3.8.0/CHANGELOG.md)) – This upgrade contains security fixes!
- `pgbouncer`: upgrade to [`ghcr.io/mobidata-bw/pgbouncer:2026-11-24T13.25.33_5c8a6a0`](https://github.com/mobidata-bw/bitnami-pgbouncer-image/tree/cc990d4186258226c41cf1cf6b75fd37873f9e3e), which
  - upgrades pgbouncer to [v1.26.1](https://www.pgbouncer.org/2026/10/pgbouncer-1-26-1)
  - upgrades some libraries, e.g. `postgresql-client` from v14.23.0 to v14.14.0
  - contains some changes to bitnami's container helper scripts that should not affect users
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v16.6`](https://github.com/PostgREST/postgrest/releases/tag/v16.6) ([[`v16.5` release](https://github.com/PostgREST/postgrest/releases/tag/v16.5))
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.34`](https://github.com/skriptfabrik/elements-cli/releases/tag/0.5.34)
- Update env `IPL_GTFS_IMPORTER_GTFS_DOWNLOAD_UR` for GTFS import to [actual download url](https://github.com/mobidata-bw/ipl-orchestration/blob/63cbf4c59dda6d594bb07a348e3040e856104fe7/.env#L67)
- OCPDB: add datex2_eulektro
- ⚠️ Lamassu: remove `freibe` feed

## 2026-11-18

- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to [`2.11.9-alpine`](https://hub.docker.com/layers/library/traefik/v3.7.19/images/sha256-44b61e76a251fe586d17d881fc900452d0a7b4a4b08c97ce6eac86d45b4c8b9d) ([v2.11.5 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.5), [v2.11.6 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.6), [v2.11.7 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.7), [v2.11.8 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.8), [v2.11.9 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.9)) – These upgrades contain several security fixes!
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.7.9`](https://hub.docker.com/layers/library/traefik/v3.7.19/images/sha256-44b61e76a251fe586d17d881fc900452d0a7b4a4b08c97ce6eac86d45b4c8b9d) ([v3.7.14-v3.7.19 changelog](https://github.com/traefik/traefik/blob/v3.7.19/CHANGELOG.md)) – These upgrades contain several security fixes!
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-c5fb9e4beb8b7054a4c0b65c5e11df47cc20da95ad6002e88aecff62bab06372))
- Lamassu:
  - Bump to [lamassu:2026-11-17T13-51](https://github.com/entur/lamassu/blob/e9e2a978cca94cf148080f3d675cc8f0a0bfa792/Changelog.md#130-under-development).
  - fix logging configuration (see https://github.com/entur/lamassu/commit/7b6d6e86b98540eaa8d84e02fc29c5d9bbdf9beb)
- ⚠️ Added -XX:-UseBASE64Intrinsics mitigation for Java2Shell. ipl-orchestration admins should install this soon as for lamassu and geoserver, no images are available yet.

## 2026-11-17

- ⚠️ Lamassu: remove `donkey_bamberg` feed
- OCPDB: add datex2_smatrics
- ⚠️ GeoServer: introduce GTFS extended route types for GTFS layers
- ⚠️ OCPDB: add rate limiting for bulk requests
  - Bulk requests are requests to `/ocpdb/api/*` (except the key protected `/ocpdb/api/server/*`) with an `offset` parameter or with `limit` >= 500. Requests from internal clients (`10.0.0.0/8`) are not limited.
  - Bulk requests are limited per client IP to 3 parallel requests (configurable via `OCPDB_BULK_INFLIGHT_PER_IP`) and to 60 requests per minute with a burst of 120 (configurable via `OCPDB_BULK_RATE_LIMIT_PER_MINUTE` and `OCPDB_BULK_RATE_LIMIT_BURST`).
  - Overall, max. 24 parallel bulk requests are allowed (configurable via `OCPDB_BULK_INFLIGHT_GLOBAL`), so that there is always backend capacity left for small requests.
  - Clients exceeding these limits get an HTTP `429` with an explanatory text (`OCPDB_BULK_RATE_LIMIT_MESSAGE`). **Clients fetching the full dataset have to fetch pages sequentially and must handle `429` responses with a retry after a delay.**
  - OCPDB gunicorn now uses the `gthread` worker class with 4 threads per worker.
  - For more infos, [check the access strategies document](https://github.com/binary-butterfly/ocpdb/blob/main/docs/access_strategies.md)

## 2026-11-10

- ⚠️ `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-5eb757b2fac4d15e458ecec96f7edd9101b5efeefb16138b93e9f975075d8825))
  - Although `atmoz/sftp`'s default configuration, which this project relias on, *does not* allow `root` login, this update patches the ["\*sshole" vulnerability](https://sshole.com) ([1](https://pkgs.alpinelinux.org/package/v3.24/main/x86_64/openssh), [2](https://gitlab.alpinelinux.org/alpine/aports/-/commit/384e25e6bd1f2e7b30095900e48b570d46953510)).
- [ipl-proxy 2026-11-06T06-33](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2026-11-06): reactivate nextbike_vehicle_availabilities for nextbike_kk
- ⚠️ Lamassu: remove `ford_carsharing_autohausboelz` feed
- [ipl dagster pipeline 2026-11-10](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/main/CHANGELOG.md#2026-11-10). This includes an update to dagster v1.13.29 and addition of a new dataset `traffic/roadworks/roadworks_and_events_bw.geoparquet`.

## 2026-11-03

- [OCPDB 2.17.0](https://github.com/binary-butterfly/ocpdb/blob/f83c1a903c5005a50ca71cc7ff62f4f540fbf29e/CHANGELOG.md#2170)
  - add Datex2 Inergia and further new Datex2 data sources, and a Mobilithek helper
  - ⚠️ remove Datex2 Erft
  - with strict additional field validation, more character filtering, organization loop support, licence clarifications and dependency updates

## 2026-10-29

- Lamassu:
  - ⚠️ remove `ford_carsharing_autohauskauderer` feed
  - Bump to [2026-10-29T09-22 release](https://github.com/entur/lamassu/blob/55385f383f674fefbc0d8996e108d79e988f7dfd/Changelog.md?#130-under-development). This includes e.g.:
    - Add top-level systems query to GraphQL API [#902](https://github.com/entur/lamassu/pull/902)
    - ⚠️ fix: use patched Liberica JRE base image to distrust compromised eMudhra roots [#920](https://github.com/entur/lamassu/pull/920)

## 2026-10-27

- [ParkAPI 0.54.0](https://github.com/ParkenDD/park-api-v3/blob/main/CHANGELOG.md#0540)
  - add incremental updates, an improved tile server and a type for sources
  - with Mirror Mode support, CORS support for all public endpoints, a negative `realtime_free_capacity` fix, new DATEX II, Karlsruhe and Dortmund converters, migrated ParkAPI v2 converters, several BFRK filters and further converter fixes
- GeoServer ParkAPI layers
  - add `converter_type` and `source_uid`
  - ⚠️ remove `realtime_data_outdated`
  - ⚠️ distinguish between pull and push sources for `has_realtime_data`

## 2026-10-22

- [ParkAPI 0.50.0](https://github.com/ParkenDD/park-api-v3/releases/tag/0.50.0)
  - add parking spot orientation
  - with BFRK bike parking type fixes for `SAFE_WALL_LOOPS` and `WALL_LOOPS`

## 2026-10-20

- Lamassu: add `szabo_mobility`, `epfl_lausanne` feeds
- [x2gbfs 2026-10-14T15-13](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2026-10-09): add MOQO provider `szabo_mobility`
- [ipl-proxy 2026-10-19T05-32](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2026-10-19): deactivate donkey converters
- OCPDB: add datex2_wirelane

## 2026-10-13

- [ipl-proxy 2026-10-13T05-13](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2026-10-12)
  - adapt set_return_constraint converter to zeus 3.0 feeds
  - remove empty station_information/station_status feeds from yoio, zeus
  - deactivate nextbike converters
- Lamassu: ⚠️ remove `publibike_ch`

## 2026-10-06

- Lamassu:
  - add `lastenkarle`, `zeus_donaueschingen`, `zeus_leimen_walldorf_wiesloch`, `zeus_singen`
  - ⚠️ remove `zeus_heidelberg`, `zeus_heilbronn`, `zeus_limburgerhof`, `zeus_pforzheim`, `zeus_schwabisch_gmund`, `zeus_tubingen`, `zeus_goppingen`, `zeus_kempten`, `zeus_reutlingen`, `zem_ch`
- [OCPDB 2.16.4](https://github.com/binary-butterfly/ocpdb/blob/58654c289b1c7a1316127e8b1a42c9cbb8baf24e/CHANGELOG.md#2164)
  - with optimized import removing invalid characters
  - with optimized realtime outputs, a tax included fix and dependency updates
- [ParkAPI 0.49.2](https://github.com/ParkenDD/park-api-v3/blob/50219e7e5335ab39a18fe1226ca36935a6dafe46/CHANGELOG.md#0492)
  - outdated realtime data no longer removes the `realtime_*` fields, it just sets `has_realtime_data` to `false`
  - with OpenAPI docs and schema fixes, better source status at push endpoints, and several converter mapping updates

## 2026-09-29

- GeoServer `MobiData-BW:park-api_bicycle`:
  - query `capacity_charging`, `realtime_capacity_charging` and `realtime_free_capacity_charging` from `parking_restriction` instead of `parking_site` due to removal of deprecated ParkAPI `capacity_{audience}` fields
  - format query
- Lamassu: add `zeus_heilbronn`, `zeus_kempten`, `zeus_limburgerhof`, `zeus_reutlingen`
- [OCPDB 2.16.2](https://github.com/binary-butterfly/ocpdb/blob/de43f19df0639d24a2fb04342a976307a6868928/CHANGELOG.md#2162)
  - with several performance iprovements
- [ParkAPI 0.49.1](https://github.com/ParkenDD/park-api-v3/blob/23e5dcb51d54f78c89bb3f2a1062f6f039906f0d/CHANGELOG.md#0490)
  - ⚠️ with a breaking change removing deprecated `capacity_*`, `restricted_to` and `is_supervised` attributes.

## 2026-09-25

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.7.13`](https://github.com/traefik/traefik/blob/v3.7.13/CHANGELOG.md)
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v16.4`](https://github.com/PostgREST/postgrest/releases/tag/v16.4) ([`v14.15` release](https://github.com/PostgREST/postgrest/releases/tag/v14.15), [`v14.16` release](https://github.com/PostgREST/postgrest/releases/tag/v14.16), [`v16.0` release](https://github.com/PostgREST/postgrest/releases/tag/v16.0), [`v16.1` release](https://github.com/PostgREST/postgrest/releases/tag/v16.1), [`v16.2` release](https://github.com/PostgREST/postgrest/releases/tag/v16.2), [`v16.3` release](https://github.com/PostgREST/postgrest/releases/tag/v16.3)).
- `gtfs-db`: upgrade [`postgis-with-pg-plan-filter`](https://github.com/mobidata-bw/postgis-with-pg-plan-filter) to [`2026-09-09T10.05.47-b4fdee6`](https://github.com/mobidata-bw/postgis-with-pg-plan-filter/tree/b4fdee6)
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-dfa61ea26a339a46bda98accfa31f24d912b19812517ecaf3be49e6a15422b24))
- Lamassu: ⚠️ remove `dott_boblingen`, `dott_karlsruhe`, `dott_mannheim`, `dott_darmstadt`, `dott_friedrichshafen`, `dott_lindau`, `dott_ludwigsburg`, `dott_reutlingen`, `dott_tubingen`, `dott_uberlingen`, `dott_ulm`, `dott_saarbrucken`, `dott_bregenz`,  `citiz` feeds

## 2026-09-15

- Lamassu:
  - add `citiz` feed
  - ⚠️ remove `mulhouse` feed
- OCPDB: add datex2_e_clearing_net

## 2026-09-10

- GeoServer: add `official_region_code` to sharing layers, update description for ParkAPI and OCPDB layers
- [OCPDB 2.16.1](https://github.com/binary-butterfly/ocpdb/blob/d8a0e3f3c5adbaf2abc75c26d0a73c2dee6ada7b/CHANGELOG.md#2161)

## 2026-09-09

- [ipl dagster pipeline 2026-09-08](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/main/CHANGELOG.md#2026-09-08)
- [OCPDB 2.16.0](https://github.com/binary-butterfly/ocpdb/blob/d43b79370af469d4eb025168f9a96e41eb9d18e2/CHANGELOG.md#2160)
  - with Datex2 clearing, a new last modified filter. and dependency updates
- [ParkAPI 0.48.0](https://github.com/ParkenDD/park-api-v3/blob/9edbf38ddcc56e10b473fbff0c03294da83c3b4a/CHANGELOG.md#0480)
  - With modified since filter, new Nagold converter, and several other converters mapping updates
- Lamassu: add `deer` feed. Deer is now integrated directly from the [GoUrban](https://go.api.gourban.services) GBFS API using the `Authorization-GBFS` header (previously generated by x2gbfs from `deer.fleetster.de`)
- GeoServer: [bump to 2.28.5](https://geoserver.org/announcements/vulnerability/2026/08/14/geoserver-2-28-5-released.html)

## 2026-08-12

- [OCPDB 2.5.2](https://github.com/binary-butterfly/ocpdb/blob/6d9f2df01e61b59038752bfc280a48be575617c6/CHANGELOG.md#2151)
  - with tariff and tariff association cleanup logic
- [ipl dagster pipeline 2026-08-10](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/main/CHANGELOG.md#2026-08-10)

- ⚠️ `gtfs-db`: upgrade [`postgis-with-pg-plan-filter`](https://github.com/mobidata-bw/postgis-with-pg-plan-filter) to [`2026-07-15T12.22.32-e46af8c`](https://github.com/mobidata-bw/postgis-with-pg-plan-filter/tree/e46af8c) – Because this upgrades PostgreSQL to v18, to upgrade, you will have to
  1. stop `gtfs-db` (`make docker-down SERVICE=gtfs-db`),
  2. delete (or better: back up) the DB directory (`rm -r var/gtfs/gtfs-db`),
  3. apply the upgrade (`git pull`/`git checkout`),
  4. restart `gtfs-db` (`make docker-up-detached SERVICE=gtfs-db`),
  5. run a GTFS import (either using the Dagster UI or via `make import-new-gtfs`).
- ⚠️ `gtfs-db`: When queries need more memory than allowed via PostgreSQL's parameters (e.g. `work_mem`), their data is written to disk temporarily. This is now capped to 1GB to increase the IPL's operational reliability, while it was *unlimited* before. – This is a breaking change if you have (legitimate) queries that need >1GB of temporary data written to disk.
- ⚠️ `gtfs-db`: Adapt memory- & I/O-related PostgreSQL config parameters to modern-day hardware, i.e. assume >1 cores, 10GB RAM and an SSD being available for the DB. – This change *might be* breaking if you run IPL in a very constrained environment and either use the default parameters or a custom configuration (you'd have to ensure it still applies).
- ⚠️ `gtfs-api`: Cap queries to `gtfs-db` to 10 seconds, using PostgreSQL's `statement_timeout`. Just capping their cost proved to be not enough, e.g. for `/arrivals_departures?stop_id=eq.…`, the query vastly underestimates the query's runtime. – This is a breaking change if you have (legitimate) queries that take longer than 10s.
- ⚠️ `gtfs-importer`: upgrade [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v7-2026-07-15t12.21.50`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/6c38fe5) – Its base image has changed from Debian Trixie to Alpine Linux 3.23, so if you mount any custom scripts into it, you must make sure they keep working.

## 2026-08-04

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.7.10`](https://github.com/traefik/traefik/blob/v3.7.10/CHANGELOG.md)
- GeoServer: add `last_updated` to `MobiData-BW:charge_points`
- [OCPDB 2.15.0](https://github.com/binary-butterfly/ocpdb/blob/main/CHANGELOG.md#2150)
  - Automatically updates location `last_updated` to make filters work
  - group tariffs
  - prometheus: modified

## 2026-07-29

- GeoServer: [Add OGC API Features plugin](https://github.com/mobidata-bw/ipl-geoserver/commit/58b13f327f218c355e288337db58438a4575b9bd)
- [OCPDB 2.14.5](https://github.com/binary-butterfly/ocpdb/blob/9d58fbeccbd1cfa505a18abb377fc3bba1586b02/CHANGELOG.md#2145)
  - with performance improvements

## 2026-07-28

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.7.9`](https://github.com/traefik/traefik/blob/v3.7.9/CHANGELOG.md) (skipping releases [`v3.7.7`](https://github.com/traefik/traefik/blob/v3.7.7/CHANGELOG.md), [`v3.7.8`](https://github.com/traefik/traefik/blob/v3.7.8/CHANGELOG.md))
- [ipl-proxy 2026-07-24T05-00](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2026-07-24): set nextbike_kk station's `vehicle_types_availability`

## 2026-07-20

- GeoServer:
  - `MobiData-BW:park-api_car`: add `capacity_truck`, `realtime_capacity_truck` and `realtime_free_capacity_truck`
  - WFS: allow overwrite of GML attributes for GML 3 and GML 3.2. This solves the problem that, for example, the `name` attribute cannot be queried via the WFS service, since the service does not interpret it as a normal attribute
  - increase number of decimals (GML and GeoJSON output) from 4 to 6 for more coordinate precision
- [OCPDB 2.14.4](https://github.com/binary-butterfly/ocpdb/blob/3f04359e4c378cd861ebb64526faefc5b9f7487b/CHANGELOG.md#2144)
  - with a major handling-improvement of pushed DATEX II data
- [ParkAPI 0.47.4](https://github.com/ParkenDD/park-api-v3/blob/bb8736c7a4d14cd518ab261e54347a0c732d9906/CHANGELOG.md#0474)
  - with several smaller fixes, including a fix for blocking requests during TLS handshake

## 2026-07-14

- GeoServer `MobiData-BW:charge_points`: optimize query, remove redundancies
- Add CSS to [index-page.html](/etc/index-page/index.html)

## 2026-07-08b

- [ParkAPI 0.47.1](https://github.com/ParkenDD/park-api-v3/blob/588a9f27afb0323b4d1b47660f6988eefda10460/CHANGELOG.md#0471)
  - with additional attributes for toll collect parking

## 2026-07-08

- [OCPDB 2.14.2](https://github.com/binary-butterfly/ocpdb/blob/5f4038ce3bd3abcdf0de71b26b9872d7689001ef/CHANGELOG.md#2142)
  - with improvements for Mobilithek and realtime status handling
- Lamassu: ⚠️ remove `dott_frankfurt` feed
- [ParkAPI 0.47.0](https://github.com/ParkenDD/park-api-v3/blob/d44240afb09b97217397d0f0619c052271176420/CHANGELOG.md#0470)
  - with toll collect truck parking and several minor fixes

## 2026-07-03

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.7.6`](https://github.com/traefik/traefik/blob/v3.7.6/CHANGELOG.md) (skipping releases [`v3.7.2`](https://github.com/traefik/traefik/blob/v3.7.2/CHANGELOG.md), [`v3.7.3`](https://github.com/traefik/traefik/blob/v3.7.3/CHANGELOG.md), [`v3.7.4`](https://github.com/traefik/traefik/blob/v3.7.4/CHANGELOG.md), [`v3.7.5`](https://github.com/traefik/traefik/blob/v3.7.5/CHANGELOG.md))
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-a6cb3eb29202ca7f57e73bb7e527286e66e0e822fff65609207c7e0ef2d135a3))
- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to `2.11.4-alpine` ([v2.11.4 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.4)) – Note that this release contains security-relevant fixes.
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.14`](https://github.com/PostgREST/postgrest/releases/tag/v14.14) ([`v14.13` release](https://github.com/PostgREST/postgrest/releases/tag/v14.13)).
- GeoServer layer `MobiData-BW:charge_points`
  -  add `status_last_updated` and `realtime_data_outdated`
  -  remove `chargepoint_bike_count`
  -  count connectors instead of EVSEs for all `chargepoint_<evse.status>_count` attributes

## 2026-06-30

- GeoServer: add `park_and_ride_type` to `MobiData-BW:park-api_car_lines` and `MobiData-BW:park-api_car_polygons`
- Lamassu: add `ford_carsharing_autohausalbert`, `ford_carsharing_autohausboelz` feeds
- [x2gbfs 2026-06-26T13-38](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2026-06-24): add MOQO providers `ford_carsharing_autohausalbert`, `ford_carsharing_autohausboelz`
- [ipl dagster pipeline 2026-06-29](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/9925c13c7c45b7ecffb94e18aa7752506d940594/CHANGELOG.md?plain=1#L8)
- [OCPDB 2.14.1](https://github.com/binary-butterfly/ocpdb/blob/eaec8eca34dc9bc132b2167cb057986d79ccd058/CHANGELOG.md#2141)
  - With fixes for Taubert operator mapping, improved realtime handling and opendata swiss enum fix
- [Higher ulimits for rabbitmq and init improvements](https://github.com/mobidata-bw/ipl-orchestration/pull/626)

## 2026-06-23

- GeoServer: add `has_fee`, `fee_description` and `description` to `MobiData-BW:park-api_car_lines`
- ⚠️ GeoServer: tweak logging
	- write logs to host directory `var/log/geoserver`
	- reduce log verbosity switching to `PRODUCTION_LOGGING` profile
	- disable stdout logging
- Lamassu:
  - Bump to [2026-06-22T09-16 release](https://github.com/entur/lamassu/blob/d6d6695f6edfd4ed679343b98bd5f1311e3714ab/Changelog.md?#130-under-development). This i.e. includes the following changes:
    - Fix: handle mapping geofencing zones without rules gracefully [#867](https://github.com/entur/lamassu/pull/867)
    - fix: station missing from entity caches when station_information lags station_status [#870](https://github.com/entur/lamassu/pull/870)
    - fix(deps): update gbfs libs and switch validator to org.mobilitydata 3.1.0 [#875](https://github.com/entur/lamassu/pull/875)
    - Include scooter_standing when filtering vehicles by the deprecated SCOOTER form factor [#879](https://github.com/entur/lamassu/pull/879)
   - Bump redis to [8.8.0-alpine3.23](https://github.com/redis/redis/releases/tag/8.8.0)

## 2026-06-18

- GeoServer
  - add `official_region_code` (Gemeindeschlüssel) to `MobiData-BW:park-api_car` and `MobiData-BW:park-api_bicycle`
  - `MobiData-BW:charge_points`: set existing `official_region_code` to nillable
- [ParkAPI 0.46.0](https://github.com/ParkenDD/park-api-v3/blob/11ecc2409df77d4a5be16e3234553ade7564c3b5/CHANGELOG.md#0460)
  - with Ellwangen parking via Sensit API
  - with several smaller improvements and maintenance tasks
- [OCPDB 2.14.0](https://github.com/binary-butterfly/ocpdb/blob/d20ccc37148fc03701e4e0b4036b840b9588f04e/CHANGELOG.md#2140)
  - with taubert consultin
  - with eaaze changes adaption
  - with finalization of mobilithek push feature
  - with several smaller improvements and maintenance tasks

## 2026-06-16

- Lamassu: add `velo-fluo` feed
- GeoServer: remove `station_id` from `MobiData-BW:sharing_vehicles`
- [ParkAPI 0.45.0](https://github.com/ParkenDD/park-api-v3/blob/ca25d7df9f1ef9805013c041d4b02e4d7e97d7c6/CHANGELOG.md#0450)
  - with linear_parking_position support
  - with improved has_realtime_data and realtime data output, disabling for data older then 30 min
  - with new source Freiburg Easypark
  - with Regionalschluessel support
  - ⚠️ with numeric lat/lon output
- Add more shm storage to ocpdb db

## 2026-06-09

- `pgbouncer`: upgrade to [`ghcr.io/mobidata-bw/pgbouncer:2026-06-03T11.32.21_717f689`](https://github.com/mobidata-bw/bitnami-pgbouncer-image/tree/f5398478b60b9f952a9866086161e6e69d80f38c), which
  - upgrades pgbouncer to [v1.25.2](https://www.pgbouncer.org/2026/05/pgbouncer-1-25-2)
  - is built on a newer version of the `docker.io/bitnami/minideb:bookworm` base image
  - contains some changes to bitnami's container helper scripts that should not affect users
- GeoServer: increase bounding box for `MobiData-BW:charge_points` to include whole of Switzerland
- OCPDB: ⚠️ remove `chargecloud_stuttgart`

## 2026-06-03

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.7.1`](https://github.com/traefik/traefik/blob/v3.7.1/CHANGELOG.md) (skipping releases [`v3.6.14`](https://github.com/traefik/traefik/blob/v3.6.14/CHANGELOG.md), [`v3.6.15`](https://github.com/traefik/traefik/blob/v3.6.15/CHANGELOG.md), [`v3.6.16`](https://github.com/traefik/traefik/blob/v3.6.16/CHANGELOG.md), [`v3.6.17`](https://github.com/traefik/traefik/blob/v3.6.17/CHANGELOG.md), [`v3.7.0`](https://github.com/traefik/traefik/blob/v3.7.0/CHANGELOG.md))
  - ⚠️ The [`v3.6.14` release](https://github.com/traefik/traefik/blob/v3.6.14/CHANGELOG.md) contains a change in the `ForwardAuth` middleware that *might* break your setup.
  - ⚠️ The [`v3.6.16` release](https://github.com/traefik/traefik/blob/v3.6.16/CHANGELOG.md) [changed the minimum Docker API version to v1.40](https://doc.traefik.io/traefik/v3.7/migrate/v3/#v3616).
- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to `2.11.3-alpine` ([v2.11.3 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.3))
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.12`](https://github.com/PostgREST/postgrest/releases/tag/v14.12) ([`v14.11` release](https://github.com/PostgREST/postgrest/releases/tag/v14.11)).
- Lamassu: ⚠️ remove `lube` feed
- [OCPDB 2.13.0](https://github.com/binary-butterfly/ocpdb/blob/2afd805da7e3be62170e47affde7fdbfbd3a96cb/CHANGELOG.md#2130)
  - with async status handling for DATEX II realtime input
  - with fixes in lat/lon and OpenAPI outputs

## 2026-05-19
- [ipl dagster pipeline 2026-05-18](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/main/CHANGELOG.md#2026-05-18): republishes three Mobilithek roadworks/incidents publications.
- OCPDB: ⚠️ add `datex2_chargecloud`, remove `chargecloud_ludwigsburg`, `chargecloud_pforzheim`, `chargecloud_tuebingen`

## 2026-05-12

- [ipl dagster pipeline 2026-05-08](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/83fc1fe8f31449460b32a959226dbb91450de67b/CHANGELOG.md?plain=1#L7)
- GeoServer: bump to 2.28.3
- Lamassu:
  - Bump to [2026-04-16T18-28 release](https://github.com/entur/lamassu/blob/8707b2566cf0cddfb0855e595b72fdbaebfa6ad5/Changelog.md#130-under-development)
  - Bump redis to [8.6.2-alpine3.23](https://github.com/redis/redis/releases/tag/8.6.2)

## 2026-05-06

- GeoServer: use `LEFT JOIN` instead of `JOIN` to get information on the business for `MobiData-BW:charge_points`
- [ParkAPI 0.44.1](https://github.com/ParkenDD/park-api-v3/blob/ebad94465f798eef20185583e10c28b1470cce5e/CHANGELOG.md#0441)
   - with a fix for a forein key exception when deleting duplicates
  - with recreated konstanz bike converter
  - with an extended bfrk bike parking
- [OCPDB 2.12.3](https://github.com/binary-butterfly/ocpdb/blob/f7abe91bee265111d3f30d2382bdc73f4ed5230a/CHANGELOG.md#2120)
  - with DATEX II v3.7 Import
  - with more DATEX II 3.5 Soures
  - with DATEX II HEAD response fixing Mobilithek push update
  - with a mapper of DATEX II owner field
  - with better business input and output handling

## 2026-04-28

- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.10`](https://github.com/PostgREST/postgrest/releases/tag/v14.10) ([`v14.9` changelog](https://github.com/PostgREST/postgrest/releases/tag/v14.9)).
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-db00e1e6065936ee33d8806b6962b71b715eea7feb758b8d6de927b1607fba55))
- GeoServer: remove outdated `gwc-layers`
- OCPDB 2.11.0
  - with several new Datex2 data sources
  - with optimizations for Location API for faster responses

## 2026-04-21

- GeoServer
  - ⚠️ ParkAPI: remove deprecated layers `MobiData-BW:park-api_car_buildings`, `MobiData-BW:park-api_car_on-street` and `MobiData-BW:park-api_item`
  - ⚠️ `MobiData-BW:bicycle_service_points`: remove deprecated attributes `Externe ID`, `Gebühren`, `Öffnungszeiten`, `Zuständig in RadVIS` and `Servicestation-Typ`. Add `Foto_URL`
  - ⚠️ `MobiData-BW:charge_points`: remove `max_power_value`
- [OCPDB 2.10.2](https://github.com/binary-butterfly/ocpdb/blob/fe74cdf1bdabb9ceadd3fd9232441560538274df/CHANGELOG.md#2102)
  - Fix endpoint for Mobilithek by adding gzip support
  - Fix access management by adding key support
  - Fix Datex2 client by adding iteration mechanism for delta push updates
  - Fix MessageContainer output

## 2026-04-14b

- [OCPDB 2.10.1](https://github.com/binary-butterfly/ocpdb/blob/9d17698f3f9b955cef29ff785f0087727f8fafb4/CHANGELOG.md#2101)
  - with several Bugfixes and a specialized Mobilithek endpoint

## 2026-04-14

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.13`](https://github.com/traefik/traefik/blob/v3.6.13/CHANGELOG.md) ([`v3.6.12` release](https://github.com/traefik/traefik/blob/v3.6.12/CHANGELOG.md))
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.8`](https://github.com/PostgREST/postgrest/releases/tag/v14.8)
- `gtfs-importer`: upgrade [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v5-2026-03-09T13.34.46-696778a`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/696778a)
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-56483e4d6678cbca5afccb1a6c525d95ba8f65dfb69063954a73317eda911579))
- `pgbouncer`: upgrade to [`ghcr.io/mobidata-bw/pgbouncer:2026-01-03T04.37.53_afa4959`](https://github.com/mobidata-bw/bitnami-pgbouncer-image/tree/edae5705da14f318b39ee2c0517a951b18bd77a7), which is just a rebuild based on a new [`docker.io/bitnami/minideb:bookworm` base image](https://github.com/bitnami/containers/blob/afa495962f3fd58d0bbe4b02c9a70cb5dc66d0a2/bitnami/pgbouncer/1/debian-12/Dockerfile#L4C6-L4C40).
- `goaccess`: upgrade GoAccess to [v1.10.2](https://goaccess.io/release-notes#release-1.10.2).
- Lamassu: remove `zeus_heilbronn`, `zeus_kempten`, `zeus_limburgerhof` feeds
- [OCPDB 2.10.0](https://github.com/binary-butterfly/ocpdb/blob/3ae9cc26dd33d54419052ae2faed65225fbb448d/CHANGELOG.md#2100)
  - with Datex2 tariffs, Datex2 3.7 realtime output, and Datex2 client for Mobilithek

## 2026-03-24

- GeoServer: add `official_region_code` (German: "Amtlicher Gemeindeschlüssel") to `MobiData-BW:charge_points`
- Lamassu: add `zeus_heilbronn`, `zeus_kempten`, `zeus_limburgerhof`, `zeus_neustadt`, `zeus_tuttlingen`, `zeus_wurzburg` feeds
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.11`](https://github.com/traefik/traefik/blob/v3.6.11/CHANGELOG.md)
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.7`](https://github.com/PostgREST/postgrest/releases/tag/v14.7).
- [OCPDB 2.9.0](https://github.com/binary-butterfly/ocpdb/blob/ccde338cd6a8808b246799b283a8ac7411475fb1/CHANGELOG.md#version-290)
  - with DATEX2 support: EnBW DATEX2 import, DATEX2 3.5 static and realtime APIs, DATEX2 3.7 static API

## 2026-03-17

- GeoServer: introduce more robust attribute names for `MobiData-BW:bicycle_service_points` to fix WFS GetCapabilities incompability. ⚠️ `Externe ID`, `Gebühren`, `Öffnungszeiten`, `Zuständig in RadVIS` and `Servicestation-Typ` will be removed soon
- [OCPDB 2.8.0](https://github.com/binary-butterfly/ocpdb/blob/71ee2295a1cfeb983125d9a23c6ebfbca2f35290/CHANGELOG.md#version-280)
  - with Regionalschlüssel support. To assign regionalschluessel to existing data, run `make ocpdb-re-assign-regionalschluessel`.
- [ParkAPI 0.43.2](https://github.com/ParkenDD/park-api-v3/blob/e352cf581c2f8af0291491af9f90ac941af34831/CHANGELOG.md#fixes)
  - with more patch abilities, updated BFRK car and heerenberg bike

## 2026-03-13

- GeoServer: add attributes to `MobiData-BW:charge_points`, optimize query and meta data
- [OCPDB 2.7.2](https://github.com/binary-butterfly/ocpdb/blob/e470b997279640d54b209cea90b8a5d500c99dc3/CHANGELOG.md#version-272)
  - with several smaller output and documentation fixes
  - with BNetzA station grouping based on lat/lon

## 2026-03-11

- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.33`](https://github.com/skriptfabrik/elements-cli/releases/tag/0.5.33)
- Lamassu: remove `dott_mainz` feed, add `dott_frankfurt`, `dott_darmstadt` feeds
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-64e27a8b047b8a515aa7eaaef3b7362a336d91446ce148fba913af959bb224cb))
- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to `2.11.2-alpine` ([v2.11.2 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.2))
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.6`](https://github.com/PostgREST/postgrest/releases/tag/v14.6).
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.10`](https://github.com/traefik/traefik/blob/v3.6.10/CHANGELOG.md)
- [OCPDB 2.7.1 with OCPI 3.0 data model change](https://github.com/binary-butterfly/ocpdb/blob/fabc1bca831ceff1b77b4a01914a06126c7e2652/CHANGELOG.md)
- GeoServer: update `MobiData-BW:charge_points` sql query according to OCPI 3.0 changes

## 2026-03-04

- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.9`](https://github.com/traefik/traefik/blob/v3.6.9/CHANGELOG.md)
- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to [`2.11.1-alpine`](https://hub.docker.com/layers/library/caddy/2.11.1-alpine/images/sha256-a4983e09003e598c28ef85197c16bb2fdd34da8b2526487c0d144f38fd3b2970) ([v2.10.2 release](https://github.com/caddyserver/caddy/releases/tag/v2.10.2), [v2.11.0 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.0), [v2.11.1 release](https://github.com/caddyserver/caddy/releases/tag/v2.11.1))
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-db440eed81491c2a8085b2426418c0a070fd3dc5a402b4db48daf5d96c83bd13))

## 2026-02-17

- Lamassu: add `lube` feed
- [x2gbfs 2026-02-13T17-45](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2026-02-13): mikar rental_apps fix
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.32`](https://github.com/skriptfabrik/elements-cli/commits/0.5.32)
- [usage via `make`](Makefile): pass `--progress quiet` to Docker Compose commands
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.5`](https://github.com/PostgREST/postgrest/releases/tag/v14.5).
- `goaccess`: upgrade GoAccess to [v1.10.1](https://goaccess.io/release-notes#release-1.10.1) ([1.10 release](https://goaccess.io/release-notes#release-1.10)).

## 2026-02-10

- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-057b6868280fa4451ce14df9138ebbf9f90aaba385d6b4e7bd59e4a8d35475fe))
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.31`](https://github.com/skriptfabrik/elements-cli/commits/0.5.31)
- [ParkAPI 0.43.0](https://github.com/ParkenDD/park-api-v3/blob/fe4b32c8241598c9df4b22b6f5aa2e3f5c104d70/CHANGELOG.md#0430)
  - with new converters Bielefeld, Basel and Jena, and smaller bugfixes

## 2026-02-03

- Lamassu: add `freibe` feed
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-9f1e4bcd2c5aa53675ce8c0743068d6c7c9ffeb25ed5a3b47ed81ae5e2301820))
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.4`](https://github.com/PostgREST/postgrest/releases/tag/v14.4).
- [OCPDB 2.6.0](https://github.com/binary-butterfly/ocpdb/blob/e34f04c902cab0070bed7f515f7808ab9c982ca0/CHANGELOG.md#version-260)
  - with last_updated filter for incremental updates
  - with bounding box search
  - with an EVSE endpoint for fast status updates
  - with chargecloud ludwigsburg data source
  - with more logging options
  - with several speed optimizations

## 2026-01-28

- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.30`](https://github.com/skriptfabrik/elements-cli/commits/0.5.30) ([`0.5.29` changelog](https://github.com/skriptfabrik/elements-cli/commits/0.5.29))
- ⚠️ Lamassu: rename `lime_stuttgart` to `lime_bw` (contains Stuttgart, Konstanz)
- [ipl-proxy 2026-01-14T08-35](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#unrelease): GBFSv3 support, yoio fix
- [x2gbfs 2026-01-26T12-52](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2026-01-26): free2move fix

## 2026-01-20

* [ParkAPI 0.42.0 including ParkAPI 0.41.3](https://github.com/ParkenDD/park-api-v3/blob/1edea61b73dff96cb78c7bbbefacb8a49233096c/CHANGELOG.md#0420)
  * with outputting existing duplicates and several smaller fixes at data converters

## 2026-01-16

* [ParkAPI 0.41.2](https://github.com/ParkenDD/park-api-v3/blob/fa2447582123ef01833699239d68abf7c2ac19c6/CHANGELOG.md#0412)
  * with a TLS fix for karlsruhe disabled

## 2026-01-13

- x2gbfs 2026-01-10T09-59: update free2move geofencing_zones
- [ParkAPI 0.41.1](https://github.com/ParkenDD/park-api-v3/blob/a4f19e928c5aefc4a215e7ee7469e640f7bbab2b/CHANGELOG.md#0411)
  - enabling realtime sources at karlsruhe disabled


## 2026-01-07

- ⚠️ Lamassu: remove `dott_winterthur` feed
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.6`](https://github.com/traefik/traefik/blob/v3.6.6/CHANGELOG.md)
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.3`](https://github.com/PostgREST/postgrest/releases/tag/v14.3) ([`v14.2` changelog](https://github.com/PostgREST/postgrest/releases/tag/v14.2)).
- [OCPDB v2.5.1](https://github.com/binary-butterfly/ocpdb/blob/520cba1514fb92b9975a4dd72bafe79b3699ae8f/CHANGELOG.md#version-251)
  - with Ladenetz Charset fix
- [ParkAPI 0.41.0](https://github.com/ParkenDD/park-api-v3/blob/b5aeccf38b58384b052e236c846f47ab2c30687f/CHANGELOG.md#0410)
  - with Stadtwerke Heilbronn: GOLDBECK Parking Services and Karlsruhe Disabled: Realtime Extension
  - with audience CARGOBIKE
  - with more REST endpoints for parking sites and spots

## 2025-12-19

- ⚠️ Lamassu: remove `deer` feed
- [ParkAPI 0.40.1](https://github.com/ParkenDD/park-api-v3/blob/045551ddf53289aaf88b15a526a453e30c158007/CHANGELOG.md#0401)
  - with various fixes in ParkAPI Sources

## 2025-12-15

- [x2gbfs 2025-12-15T14-24](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-12-15): generate feeds in gbfs v3.
- Lamassu: Bump to the [2025-12-08T06-47 release](https://github.com/entur/lamassu/blob/13c108d1aa836c5af787cafdf118a0fbd209ee9e/Changelog.md#130-under-development) and ingest local feeds in v3.
  - ⚠️ remove `coono` feed
  - add `hertlein_carsharing` feed
  - add `ford_carsharing_autohauskauderer` feed
- GeoServer
	- make `MobiData-BW:sharing_stations` integers nillable
	- remove `Datengeber` from `MobiData-BW:bicycle_service_points`
   	- add `max_stay` to `MobiData-BW:park-api_car`, `MobiData-BW:park-api_car_lines` and `MobiData-BW:park-api_car_polygons`

## 2025-12-11

- Lamassu: add `hopp_konstanz` feed
- Geoserver
	- join capacity attributes from park-api-db table `parking_restriction` in `MobiData-BW:park-api_car`, `MobiData-BW:park-api_car_lines` and `MobiData-BW:park-api_car_polygons`
 	- ⚠️ rename all fields including *woman* to *women*, for instance `capacity_woman` to `capacity_women`

## 2025-12-09

- [ipl-ansible](https://github.com/mobidata-bw/ipl-ansible/commit/d7b066d4bc2e87850c58f5c77cc22b2810890f4d): change URL for GeoServer layer `MobiData-BW:bicycle_service_points`
- GeoServer: updated GeoServer from 2.25.3 to [2.28.1](https://github.com/geoserver/geoserver/releases/tag/2.28.1);
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.4`](https://hub.docker.com/layers/library/traefik/v3.6.4/images/sha256-10d11eab6d1254a3dc1a9015a33bd7deb3e779c852e89bbbf2cb69194f82ee90)
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.28`](https://github.com/skriptfabrik/elements-cli/commits/0.5.28)
- Internal: Redis Upgrade to [8.4.0](https://github.com/redis/redis/releases/tag/8.4.0)
- [ParkAPI 0.40.0](https://github.com/ParkenDD/park-api-v3/blob/f83c5cd83a02295d7b73168c406597ffa1190162/CHANGELOG.md#0400)
  - with relation between parking sites and spots, and several model assignement improvements, plus a fix for an unhandled exception at REST PATCH requests

## 2025-12-02

- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-5ad837cd01d03085c799249389cc17f7d72dd2ece2c4b525d545fb994e96fdca))
- GeoServer: add `postal_code`, `city` and `state` to `MobiData-BW:charge_points`

## 2025-11-26

- GeoServer: add `orientation`, `side` and `parking_type` to ParkAPI car layers and include `MULTILINESTRING` geometries in `MobiData-BW:park-api_car_polygons`
- ⚠️ lamassu: remove `gmuend_bewegt` feed
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.2`](https://hub.docker.com/layers/library/traefik/v3.6.2/images/sha256-ec4fce4588f239530c79af7e2dd873877e51a5548cc51cfbf318ae6e1727e138)
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.1`](https://github.com/PostgREST/postgrest/releases/tag/v14.1).
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.27`](https://github.com/skriptfabrik/elements-cli/commits/0.5.27)
- [OCPDB 2.5.0](https://github.com/binary-butterfly/ocpdb/blob/7f984f5f37b6a66806a5d3efc73412147b7e0adc/CHANGELOG.md#version-250)
  - with eaaze pbw source and several fixes bringing search functionality back and speeding it up using indices and better loading stategies

## 2025-11-18

- Lamassu: add `conficars_ulm` feed
- [x2gbfs 2025-11-17T08-03](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-11-17): add `conficars_ulm` converter
- `ingess`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.6.1`](https://hub.docker.com/layers/library/traefik/v3.6.1/images/sha256-2ba9a6e99daf342de4268279e3f90cdfc1f9d33349b04384be145247a1ef3871)
- GTFS import: use `\getenv` instead of `\set` & shell expansion. – This fixes the setting of the `gtfs-api` query cost limit in an edge case.
- `gtfs-api`: fix service health check on `linux/amd64`
- `gtfs-api`: Hard-code `platform` to `linux/amd64` to avoid problems on `arm64` platforms.
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v14.0`](https://github.com/PostgREST/postgrest/releases/tag/v14.0) ([`v13.0.0` release](https://github.com/PostgREST/postgrest/releases/tag/v13.0.0)).
- `gtfs-api`: add service health check.
- `pgbouncer`: upgrade to [`ghcr.io/mobidata-bw/pgbouncer:2025-10-22T09.46.22_afa4959`](https://github.com/mobidata-bw/bitnami-pgbouncer-image/tree/edae5705da14f318b39ee2c0517a951b18bd77a7), upgrading pgbouncer to [`afa4959`](https://github.com/bitnami/containers/tree/afa4959/bitnami/pgbouncer).
- `ipl-db`: upgrade [`postgis/postgis`](https://hub.docker.com/r/postgis/postgis) to [`15-3.5-alpine`](https://hub.docker.com/layers/postgis/postgis/14-3.5-alpine/images/sha256-7692666cfbff5a0ea6f949b7a3a4e76f35a08cf6c3b68cb56dc20cf0d83c7aa0)
- `sftp`: upgrade [`atmoz/sftp`](https://hub.docker.com/r/atmoz/sftp) to the latest ([`alpine`](https://hub.docker.com/layers/atmoz/sftp/alpine/images/sha256-61313b2ba0b9aa95a5bf5ff51386963219dd019ad9a7b5f4017bedf8d7309e11))
- [ParkAPI 0.39.0](https://github.com/ParkenDD/park-api-v3/blob/99f037f56dba5bfbe1a1b867e330c7c9c95ef0af/CHANGELOG.md#0390)
  - with Sachsenheim and Kehl ParkRaumCheck converter and several smaller improvements
- [OCPDB 2.4.0](https://github.com/binary-butterfly/ocpdb/blob/12165e9eae5e8838b14203820e4fef43dd157c3c/CHANGELOG.md#version-240)
  - with search for operator names, better string input handling at BNetzA and maintenance updates

## 2025-11-12

- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.26`](https://github.com/skriptfabrik/elements-cli/commits/0.5.26)
- [ParkAPI 0.38.1](https://github.com/ParkenDD/park-api-v3/blob/f2a1c0da9a9eb09537be7c256cec72bf6a88e009/CHANGELOG.md#0380)
  - with bfrk disabled spots, legacy restricted_to support and more tests

## 2025-11-05

- GeoServer layer `MobiData-BW:bicycle_service_points`: add style, change SRS to `EPSG:25832`, add attribute descriptions
- `gtfs-importer`: upgraded [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v5-2025-11-04t11.28.22-494c209`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/494c209) – This fixes the GTFS import on non-`linux/arm64` (e.g. `linux/amd64`) platforms.
- [ParkAPI 0.37.0](https://github.com/ParkenDD/park-api-v3/blob/33d4b0f3d1f81c89467017795a71492924a4e65e/CHANGELOG.md#0370)
  - with Freiburg VAG bike boxes, legacy api support and documentation fixes

## 2025-10-28

- ⚠️ `gtfs-importer`: upgraded [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v5-2025-10-22T10.41.11-588c98b`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/588c98b) – If you have not disabled the GTFS tidying (using `GTFSTIDY_BEFORE_IMPORT=false`), [`gtfsclean`](https://github.com/public-transport/gtfsclean) (a fork) will now be used instead of [`gtfstidy`](https://github.com/patrickbr/gtfstidy).
- [ParkAPI 0.36.0](https://github.com/ParkenDD/park-api-v3/blob/512f6e91b79ef49989ac8f0bc8e38b08547a4b37/CHANGELOG.md#0360)
  - with bounding box search
- [OCPDB 2.3.1](https://github.com/binary-butterfly/ocpdb/blob/d657e5aa2af5a09d5b4153860f7498b9becb63f5/CHANGELOG.md#version-231)
  - with better geo-validation

## 2025-10-21

- `pgbouncer`: switch our own [`ghcr.io/mobidata-bw/pgbouncer` image](https://github.com/mobidata-bw/bitnami-pgbouncer-image/pkgs/container/pgbouncer) because bitnami's upstream image is not maintained anymore
  - Refer to [#422](https://github.com/mobidata-bw/ipl-orchestration/issues/422) for more details.
- Lamassu: add `bird-schaffhausen`, `nextbike_ms`, `mybuxi_ch` feeds
- [x2gbfs 2025-10-20T07-21](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-10-20)
- [ParkAPI 0.35.0](https://github.com/ParkenDD/park-api-v3/blob/1c9f68891526b5091c347d9789838f5f0cb748bb/CHANGELOG.md#0350)
  - ⚠️ with new restriction system
      - ParkingSites and ParkingSpots: `restricted_to` array is deprecated. Instead, this information can be set in the `restrictions` array, e.g.: `"type": "CHARGING"`
      - ParkingSites: `capacity_{audience}`, `realtime_capacity_{audience}` and `realtime_free_capacity_{audience}` are deprecated. Instead, these fields can be set in combination with a specific audience in the `restrictions` array, e.g.: `"capacity": 2` and `"type": "DISABLED"`. `max_stay` is deprecated and must be set in `restrictions` array as well

## 2025-10-15

- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.23`](https://github.com/skriptfabrik/elements-cli/commits/0.5.23)
- [ParkAPI 0.34.1](https://github.com/ParkenDD/park-api-v3/blob/08d7ba21504af31dcf387c3d58633d5368820ba9/CHANGELOG.md#0341)
  - with a fix for the Sensade API converter

## 2025-10-14

- Lamassu: Bump to [the 2025-10-06T15-58 release](https://github.com/entur/lamassu/releases/tag/2025-10-06T15-58), which (according to [changelog](https://github.com/entur/lamassu/blob/87727f50d4d3b4b39d3f234852b83133e5f14bc7/Changelog.md) includes:
  - Enable system hours to opening hours mapping (https://github.com/entur/lamassu/pull/715)
  - fix: handle duplicate entities gracefully with warning logs (https://github.com/entur/lamassu/pull/730)
  - fix: handle duplicate entities in delta calculator (https://github.com/entur/lamassu/pull/731)
  - upgraded spring-boot dependencies, which fixes a broken graphiql client
- Lamassu: add `stadtwerke_wertheim` feed
- [x2gbfs 2025-10-07T14-24](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-10-06)
- [ParkAPI 0.34.0](https://github.com/ParkenDD/park-api-v3/blob/c2ed8339898eeba2e7c329ffd1949df288ad31af/CHANGELOG.md#0340)
  - with P+M or carpooling from Sensade API and several bugfixes

## 2025-10-07

- Lamassu: remove `dott_ellwangen` feed
- GeoServer: fix `feature type` issue for `MobiData-BW:bicycle_service_points`

## 2025-09-30

- GeoServer: fix duplicate filter for park-api_bicycle, add new layer `MobiData-BW:bicycle_service_points` and data store `ansible-radservicepunkte`
- [x2gbfs 2025-09-26T13-42](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-09-26)

## 2025-09-23

- [ParkAPI 0.33.0](https://github.com/ParkenDD/park-api-v3/blob/23e39df1bb7495f0f8034712cd33987d4456178f/CHANGELOG.md#0330)
  - with reset duplicate admin functionality and logging fixes

## 2025-09-19

- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to [`2.10.2-alpine`](https://hub.docker.com/layers/library/caddy/2.10.2-alpine/images/sha256-e9fd95fd7cea0c3403c622c5c2457cddcaf355a5eba11048b17cb3d99a828f33) ([v2.10.1 release](https://github.com/caddyserver/caddy/releases/tag/v2.10.1), [v2.10.2 release](https://github.com/caddyserver/caddy/releases/tag/v2.10.2))
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.21`](https://github.com/skriptfabrik/elements-cli/commits/0.5.21)
- `pgbouncer`: switch to [`bitnamilegacy/pgbouncer` image](https://hub.docker.com/r/bitnamilegacy/pgbouncer)
  - Follow [#422](https://github.com/mobidata-bw/ipl-orchestration/issues/422) for updates.

## 2025-09-16

- [ParkAPI 0.32.1](https://github.com/ParkenDD/park-api-v3/blob/ca0a3c121fa2bae5f982f1063b3d84e417ac8c24/CHANGELOG.md#0321)
  - allowing linestrings at rudolfzell

## 2025-09-11

- [x2gbfs 2025-09-09T13-53](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-09-09)
- [ParkAPI 0.32.0 with config-based logging approach](https://github.com/ParkenDD/park-api-v3/blob/a787b31c264e89a5b185bab9a3876ab7bc711753/CHANGELOG.md#0320)

## 2025-09-09

- Lamassu: add `dott_saarbrucken`, `dott_st_gallen`feeds, remove `dott_schwabisch_gmund` feed
- [x2gbfs 2025-09-09T06-05](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-09-05)
  - add MOQO provider `einfach_unterwegs`
  - update Cantamen provider app links and deeplinks
- [ParkAPI 0.30.0](https://github.com/ParkenDD/park-api-v3/blob/f21d36e1bbe579db2600a9af0c6ab926223cdb36/CHANGELOG.md#0300)
  - with multiple new convertes: Kienzler: Ulm, Radolfzell, Ladenburg Parkraumcheck, Karlsruhe Disabled, Heidelberg Disabled
  - with Bugfixes for BFRK and Konstanz
- [ParkAPI 0.31.0](https://github.com/ParkenDD/park-api-v3/blob/99ef4642bc4a9234a2b5f4feeebb734bc5b48d43/CHANGELOG.md#0310)
  - with success metrics
  - with several smaller bugfixes at duration handling, VRN P+R link, ...

## 2025-08-22

- [ipl-proxy 2025-08-21T05-12](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-08-20)
- [x2gbfs 2025-08-22T05-03](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-08-21)
- GeoServer
	- new ParkAPI layers `MobiData-BW:park-api_car_lines` and `MobiData-BW:park-api_car_polygons` with respective styles
 	- ⚠️ change name from `num_scooters_standing_available` to `num_scooters_available` in `MobiData-BW:sharing_stations`

## 2025-08-19

- GeoServer: create new layer `MobiData-BW:park-api_car` that contains combined data from `MobiData-BW:park-api_car_buildings` and `MobiData-BW:park-api_car_on-street`, add purpose == `ITEM` to `MobiData-BW:park-api_bicycle`
- [ParkAPI 0.29.1 with several fixes, smaller data improvements and dependency updates](https://github.com/ParkenDD/park-api-v3/blob/419363ce2d14ad5a79df2f4d49c60dda49c9dc33/CHANGELOG.md#fixes)

## 2025-08-12

- Lamassu: add `ford_carsharing_autohausbaur`feed
- [x2gbfs 2025-08-12T08-45](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-08-11)
- [ParkAPI 0.29.0](https://github.com/ParkenDD/park-api-v3/blob/49713526091ac5488acd405b92f9f32f5fc9aa07/CHANGELOG.md#0290):
  - Aalen and Konstanz Disabled converter
  - Unified Patching to supporting ParkingSpot patches
  - Additional type filter

## 2025-08-08

- GeoServer: add `is_virtual_station` to sharing stations layer
- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.17`](https://github.com/skriptfabrik/elements-cli/commits/0.5.17)

## 2025-08-06

- GeoServer: set `realtime_data_outdated` to 30 minutes and add `RESERVED` for `status` for `MobiData-BW:charge_points`

## 2025-08-05

- [OCPDB 2.3.0](https://github.com/binary-butterfly/ocpdb/blob/44309e836c0c19d5e80d759c24321d940d55e820/CHANGELOG.md#version-230)
  - with more search params
  - with `chargecloud tuebingen` importer

## 2025-07-30

- [OCPDB 2.2.2](https://github.com/binary-butterfly/ocpdb/blob/7e50004633cec56daef787cb472220af0b507e56/CHANGELOG.md#version-222)
  - with bnetza fix after bnetza api change

## 2025-07-29

- Lamassu: add `dott_ellwangen`, `dott_schwabisch_gmund`feeds
- [ParkAPI 0.28.0](https://github.com/ParkenDD/park-api-v3/blob/57cac0e5a41e5c91041fcd80eb6bc4422357ffb5/CHANGELOG.md#0280)
  - ⚠️ From admin management perspective, this release is breaking, as the endpoint for generic uploads changes from
    `/api/admin/v1/generic-parking-sites` to `/api/admin/v1/generic`. Data consumers do not experience any breaking
    changes.
  - larger data model extension
  - new data sources: Esslingen, Freiburg Scanner, Heidelberg EasyPark, Keltern, Reutlingen Disabled

## 2025-07-22

- Lamassu:
  - add `mikar` feed
  - reactivate `pickebike_aubonne`, `pickebike_basel`, `pickebike_fribourg`, `liemobil_liechtenstein` feeds
- [x2gbfs 2025-07-16T14-21](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-07-16)
- [OCPDB 2.2.1](https://github.com/binary-butterfly/ocpdb/blob/f55753055d601908bf67317c575249079adcf2c0/CHANGELOG.md#version-220)
  - with new source filters
  - with better opendata swiss status handling
- [ParkAPI 0.27.0](https://github.com/ParkenDD/park-api-v3/blob/e8570b33bc8f24c84059951da79377df95916f35/CHANGELOG.md#0270)
  - with generic parking site push endpoint
  - with fixes at Friedrichshafen Datex2 converter
  - with more parking spots per default
  - with maintenance updates
- [fix various webcam overview page issues by using mtime at webcam sync](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/145770fdbcf447b326a674bea5be9adfa15dba4f/CHANGELOG.md#2025-07-21)

## 2025-07-15

- [ParkAPI 0.26.0](https://github.com/ParkenDD/park-api-v3/blob/d17d0e90e8daa4f152d09f1e67fe92f5e7497491/CHANGELOG.md#0260):
   - Integrate B+B Parkhaus Push Converter
   - Freiburg: fixed closed status

## 2025-07-10

- Lamassu:
  - add `bird-biel`, `bird-grenchen` feeds
  - remove obsolete `pickebike_basel`, `pickebike_aubonne`, `liemobil_liechtenstein`feeds
- GeoServer:
  	- change `MobiData-BW:sharing_vehicles` from `feature type` to `sql view`, add attribute `realtime_data_outdated`
  	- set attribute `realtime_data_outdated` from 15 to 20 minutes

## 2025-07-08

- Lamassu: add `swu2go` feed
- [x2gbfs 2025-07-03T12-57](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-07-03)
- [ParkAPI 0.25.1 with small fixes in Freiburg converters](https://github.com/ParkenDD/park-api-v3/blob/d19ff10ba5df722f54146eb1c34365ff0fdf4965/CHANGELOG.md#0251)
- GeoServer:
  	- summarize `MobiData-BW:sharing_stations_car`, `MobiData-BW:sharing_stations_bicycle`, `MobiData-BW:sharing_stations_scooters_standing`, `MobiData-BW:sharing_stations_cargo_bicycle` into new layer `MobiData-BW:sharing_stations`
  	- filter `ON_STREET` parking spots for `MobiData-BW:park-api_car_buildings` and `MobiData-BW:park-api_on-street` where `type` is set

## 2025-07-02

- Hotfix for geoserver radvis_cycle_network layer

## 2025-07-01

- Lamassu: add `stella` feed
- GeoServer: add `WebMercatorQuadx2` GridSet to `MobiData-BW:roadworks`, change style `MobiData-BW:mdbw_charge_points_dynamic`, update `MobiData-BW:radvis_cycle_network` bounding box
- [x2gbfs 2025-06-30T07-46](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-06-25)
- [ipl-proxy 2025-07-01T06-01](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-06-25)

## 2025-06-24

- [x2gbfs 2025-06-24T05-53](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-06-23)
- [ParkAPI 0.25.0 with Freiburg P+R Converters](https://github.com/ParkenDD/park-api-v3/blob/596044d678d34e0a648ed4d8c20a197ba3444912/CHANGELOG.md#0250)


## 2025-06-06

- [ipl dagster pipeline 2025-06-06](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/205a5afa47fc35be6b422912647923a02686e0f4/CHANGELOG.md#2025-06-06)
  with enhanced webcam download and change to Python 3.12
- Lamassu:
  - reactivate feed `mobility_ch`
- [x2gbfs 2025-06-06T13-38](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-06-06)


## 2025-06-05

- [ParkAPI 0.24.0](https://github.com/ParkenDD/park-api-v3/blob/97a9f7293ad895a58d7539cfb771759addc81f46/CHANGELOG.md#0240)
  with an admin REST API for pushing sources and parking spots without ParkAPI Sources converter.
- GeoServer: add `realtime_data_outdated` to `MobiData-BW:sharing_stations_car`, `MobiData-BW:sharing_stations_bicycle` and `MobiData-BW:sharing_stations_cargo_bicycle`


### 2025-06-02

- [ParkAPI 0.23.1](https://github.com/ParkenDD/park-api-v3/blob/6ac1413954fe5c484fe9d604364cf7c342e238e2/CHANGELOG.md#0231)
  with extended static data for Freiburg


## 2025-05-27

### Changed

- `gtfs-api-docs`: upgrade to [`skriptfabrik/elements-cli:0.5.13`](https://github.com/skriptfabrik/elements-cli/commits/0.5.13)
- GeoServer: add parking spots to `MobiData-BW:park-api_car_buildings`, add more types to style `mdbw_park-api_bicycle_types`
- [2025-05-23T14-24](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-05-23)
- [OCPDB 2.1.1](https://github.com/binary-butterfly/ocpdb/blob/35e70c0b3d8d7cd2151e54743166090c7462cc5c/CHANGELOG.md#version-210)
  with more efficient evse status updates, fixing BNetzA Cron and other small fixes


## 2025-05-20 2nd

### Changed

- Lamassu:
  - deactivate feed `mobility_ch` because of duplicate station_ids

## 2025-05-20

### Changed

- Lamassu:
  - add feed `lime_stuttgart`, `herrenberg_alf`, `herrenberg_fare`, `herrenberg_guelf`, `herrenberg_stadtrad`
  - remove feed `pickebike_fribourg`
  - Bump to [the 2025-05-12T15-10 release](https://github.com/entur/lamassu/releases/tag/2025-05-12T15-10), which includes
    - Fix: Use station coords for docked vehicles without coords [bump serialization id] https://github.com/entur/lamassu/pull/662
    - Feature/graphql subscriptions https://github.com/entur/lamassu/pull/670
  - Bump to Redis-8
- GeoServer:
	- change default style for `MobiData-BW:charge_points` to `mdbw_charge_points_dynamic`
   	- change bounding boxes and add attribute names for gtfs layers for `MobiData-BW:transit_shapes_with_routes`, `MobiData-BW:transit_stations_with_served_routes` and `MobiData-BW:transit_stops`
   	- remove restriction to Baden-Wuerttemberg for `MobiData-BW:transit_stations_with_served_routes`
- [ipl-proxy 2025-05-19T05-02](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-05-16)
- [⚠️ Breaking OCPDB 2.0](https://github.com/binary-butterfly/ocpdb/blob/5b0d8ceb455d9a7ba21ca465514e9e026fae696a/CHANGELOG.md#version-200)
    - With new config file layout
    - With new OpenTelemetry compatible logging system
    - With normalized naming schema for importers
    - With OpenData Swiss as data source
    - With Heilbronn Neckarbogen as data source
- [OCPDB 2.1](https://github.com/binary-butterfly/ocpdb/blob/4e8da81da52c8dbffb48acc1b30f3467ae2a8c17/CHANGELOG.md#features)
    - With simple filter mechanism for BNetzA operators
- [ParkAPI 0.23.0](https://github.com/ParkenDD/park-api-v3/blob/b01f82092548c0fb035e6303f05d3a1b29a7e407/CHANGELOG.md#0230)
    - With ParkingSite patch system
    - With Freiburg ParkingSpots
    - With Ulm Sensors ParkingSites and ParkingSpots
    - With ParkingSpot type support for Friedrichshafen Sensors


## 2025-05-13

### Changed

- GeoServer
	- add `realtime_data_outdated` attribute to ParkAPI layers
 	- add additional layer for outdated realtimedata to `mdbw_park-api_sites_occupancy` and `mdbw_park-api_sites_occupancy`
  	- add attribut descriptions to `MobiData-BW:park-api_bicycle`
  	- remove truck and bus capacity attributes from ParkAPI layers
  	- add charging capacity attributes to `MobiData-BW:park-api_car_on-street`
- activate OCPDB source `pforzheim`

## 2025-05-12

### Changed

- `dagster-pipeline`/`dagster-daemon`/`dagster-dagit`: upgrade to [`2025-05-09T14-13`](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/2025-05-09/CHANGELOG.md#2025-05-09)
- GTFS import: Allow manually resolving a domain name using `$IPL_GTFS_IMPORTER_EXTRA_HOST_HOSTNAME` & `$IPL_GTFS_IMPORTER_EXTRA_HOST_IP`.
  - This applies to the Compose services `gtfs-importer` and `dagster-pipeline`.
  - To make the GTFS import work with the *MobiData-BW IPL deployment*, we manually resolve the GTFS server's domain.
  - However, the IPL default configuration resolves `random.alt` (an RFC 6761 special-use domain) to `127.0.0.1`, so it shouldn't interfere with IPL setups elsewhere.
- GeoServer: reduce maxZoom levels for vector tile caching and add description to some layers
- [ParkAPI 0.21.3 fixing realtime updates](https://github.com/ParkenDD/park-api-v3/blob/8b0f03237a096fd462efefd482580b43a44aa640/CHANGELOG.md#0213)


## 2025-05-06

### Changed

- GeoServer
	- add new park-api layer `MobiData-BW:park-api_car_on-street` for on-street parking
 	- rename other existing layers like `MobiData-BW:park-api_car_buildings` (`MobiData-BW:parking_sites_car` before), `MobiData-BW:park-api_bicycle` (`MobiData-BW:parking_sites_bicycle` before) and `MobiData-BW:park-api_item` (`MobiData-BW:parking_sites_item` before)
  	- remove all parking sites from `MobiData-BW:park-api_car_buildings` with the type `ON_STREET`
  	- rename several styles like `mdbw_park-api_sites_occupancy` (`mdbw_parking_sites_default` before), `mdbw_parking_sites_types_bicycle` (`mdbw_park-api_bicycle_types` before), `mdbw_park-api_car_types` (`mdbw_parking_sites_types` before)
  	- add new `styles mdbw_park-api_spots_occupancy` and `mdbw_park-api_parking-object`
- [ipl-proxy 2025-05-06T05-07](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-05-05)
- [x2gbfs 2025-05-06T06-53](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-05-06)

## 2025-04-29

### Changed

- remove invalid feed `donkey_le_locle` and empty feed `donkey_le_sion`
- [OCPDB 1.5.1 with Albwerk, Pforzheim and BNetzA API support](https://github.com/binary-butterfly/ocpdb/blob/4db1c82d72f324461909b7d36a70f5b6f25a4495/CHANGELOG.md#version-150)


## 2025-04-22

### Changed

- [ParkAPI 0.21.1](https://github.com/mobidata-bw/park-api-v3/blob/c9f08f533bdb5926be04d90a0aa569f30c9aed29/CHANGELOG.md#0211)
  This release introduces automated OpenAPI docs testing in integration tests.
- [ParkAPI 0.21.0](https://github.com/mobidata-bw/park-api-v3/blob/c9f08f533bdb5926be04d90a0aa569f30c9aed29/CHANGELOG.md#0210)
  This release is a major change, as it introduces parking spots.

## 2025-04-11

### Changed

- [ipl-proxy 2025-04-10T13-48](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-04-09)

## 2025-04-09

### Changed

- `ingress`: Configure Traefik's handling of CORS preflight requests to allow requests with a `Content-Type` header.
  - Since the Lamassu upgrade in the [2025-03-26 release](#2025-03-26), GraphQL requests must be sent to it using `POST`, which was not possible cross-origin due to CORS restrictions.
  - Sending a `User-Agent` is also allowed now.
  - CORS Clients (e.g. browsers) are now allowed to cache the preflight results for 1 hour.
- [x2gbfs 2025-04-08T14-06](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-04-08)

## 2025-04-03

### Changed

- [x2gbfs 2025-04-03T08-11](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-04-03)
- [Several smaller ParkAPI fixes](https://github.com/ParkenDD/park-api-v3/releases/tag/0.20.4)
- `goaccess`: upgrade GoAccess to [v1.9.4](https://goaccess.io/release-notes#release-1.9.4)
- remove deactivated feed `dott_schaffhausen`
- remove obsolete feed `callabike_ice`, which is not part of `callabike`

## 2025-03-26

### Changed

- ⚠️ Lamassu: Bump to [the 2025-03-19 release](https://github.com/entur/lamassu/releases/tag/2025-03-19T09-09), which
  - provides metrics for outdated feeds (https://github.com/entur/lamassu/pull/659)
  - fixes an issue with stations not declaring (optional) `isVirtualStation` (https://github.com/entur/lamassu/issues/655)
  – is a breaking change [because GraphQL requests must now be made via `POST`](https://github.com/entur/lamassu/blob/2025-03-19T09-09/Changelog.md?plain=1#L11)
- Dagster: Bump to [2025-03-15T08-20](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/d9e295224ce577aa2e577ebecb335b2efc5baaa4/CHANGELOG.md?plain=1#L5-L10)


## 2025-03-20

### Changed

- fix: reactivate voi_de feed

## 2025-03-18

### Added

- add MOQO provider coono
- add lime_hamburg, lime_frankfurt feeds

### Changed

- reactivate zem_ch feed
- [ipl-proxy 2025-03-18T06-25](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-03-10)
- [x2gbfs 2025-03-13T08-15](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2025-03-13)
- remove deactivated GBFS feed `dott_st_gallen`
- GeoServer: add MatrixTileSet WebMercatorQuad for vector tile layer roadworks
- Lamassu: With the 2025-03-04 release, lamassu was upgraded to version [2025-03-01T04-51](https://hub.docker.com/layers/entur/lamassu/2025-03-01T04-51/images/sha256-742f539b77ded7173da2e5b66db922e8cd657d344531417de7e86cd5591fd7d5). This had side effects which clients need to adapt to:
  - Endpoint `/sharing/graphql` now only accepts `POST` requests. Sending GraphQL queries vie `GET` with `query` parameter is not supported any longer
  - the `graphiql` client needs to explicitly specify `/sharing/graphql` as `path` param, e.g. `https://<host:port>/sharing/graphiql?path=/sharing/graphql`


## 2025-03-11

### Changed

- [ParkAPI Sources: Fix and reduce validation errors in converters](https://github.com/ParkenDD/park-api-v3/blob/68b36bcbf75189a740085c1b6163c5c0e6bb222b/CHANGELOG.md#0203)


## 2025-03-04

### Changed

- GeoServer: fix image name in `.env` (`geoserver` -> `ipl-geoserver`), pulling the image should now be possible again
- GeoServer: hard-code platform `linux/amd64` because there are currently no other platforms supported
- `lamassu`: upgraded [`lamassu`](https://github.com/entur/lamassu) to [2025-03-01T04-51](https://hub.docker.com/layers/entur/lamassu/2025-03-01T04-51/images/sha256-742f539b77ded7173da2e5b66db922e8cd657d344531417de7e86cd5591fd7d5). This i.e. includes an internal refactoring which reduces redis memory usage and improves graphql performance. For details see https://github.com/entur/lamassu/blob/master/Changelog.md?plain=1#L9C64-L17
- [x2gbfs 2025-03-03T13-17:](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2024-03-03)
  - fix: update `deer` pricing plans
  - round vehicle and station coords to at most six decimal places
  - some x2gbfs deployment related changes, see x2gbfs [CHANGELOG]((https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2024-03-03)) for these

## 2025-02-25

### Changed

- ⚠️ `gtfs-importer`: upgraded [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v5-2025-02-19T00.49.01-20c1b09`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/20c1b09) – This is a breaking change because future GTFS imports won't work without a manual migration step. Please run `docker compose --env-file .env --env-file .env.local exec gtfs-db /bin/sh -c 'env PGUSER="$POSTGRES_USER" PGPASSWORD="$POSTGRES_PASSWORD" psql gtfs_importer -1 -c "CREATE TABLE IF NOT EXISTS latest_successful_imports (db_name TEXT PRIMARY KEY, imported_at INTEGER NOT NULL, feed_digest TEXT NOT NULL); INSERT INTO latest_successful_imports (db_name, imported_at, feed_digest) SELECT db_name, split_part(db_name, '\''_'\'', 2)::integer AS imported_at, split_part(db_name, '\''_'\'', 3) AS feed_digest FROM latest_import"'` to adapt the `gtfs_importer` database to the new way `postgis-gtfs-importer` keeps track of the imports (a table `latest_successful_imports`).
- GeoServer: add `naturenergie_sharing` to `mdbw_sharing_stations_default` with static data and other minor changes
- GeoServer: switch to [a custom Docker image](https://github.com/mobidata-bw/ipl-geoserver/pkgs/container/ipl-geoserver) that [already includes the vector tiles plugin and INSPIRE plugin](https://github.com/mobidata-bw/ipl-geoserver/blob/7c7d262f5a906798176a7306e51f46f679b12d84/Dockerfile#L14), so that the container doesn't have to download the plugin at runtime anymore.
- [ParkAPI 0.20.2](https://github.com/ParkenDD/park-api-v3/blob/002de448407ad2aaa2359f644990225f736e972a/CHANGELOG.md#0202)
  fixing an issue with client certificates being reused in follow-up-request, leading to a fail of `bahn_v2` converter
- ⚠️ [ParkAPI 0.20.0](https://github.com/ParkenDD/park-api-v3/blob/002de448407ad2aaa2359f644990225f736e972a/CHANGELOG.md#0200)
  with a new, abstract Datex II approach. This means that expected config values for `vrs_*` converters have to be
  converted to the new, abstract format. If you don't use VRS converters, no change is necessary.
- [ParkAPI 0.20.0](https://github.com/ParkenDD/park-api-v3/blob/002de448407ad2aaa2359f644990225f736e972a/CHANGELOG.md#0200)
  with [a new debug mode](https://github.com/ParkenDD/park-api-v3/blob/002de448407ad2aaa2359f644990225f736e972a/README.md#debugging-data-sources).

## 2025-02-12

### Changed

- `ingress`: adapt `gtfs-api` docs redirect rules to Traefik v3 syntax
- `gtfs-api`: upgrade [`postgrest/postgrest`](https://hub.docker.com/r/postgrest/postgrest) to [`v12.2.8`](https://hub.docker.com/layers/postgrest/postgrest/v12.2.8/images/sha256-914f1e934017ac8e27f66b4264d7ad2609aead8d84ae772832c7550477ac4d20)
- `ingesss`: upgrade [`traefik`](https://hub.docker.com/_/traefik) to [`v3.3`](https://hub.docker.com/layers/library/traefik/v3.3/images/sha256-ddd31b82ff1d4678974ef6dbc19796dee0185ae79fcb751f9cd9df40287e847f)
- `caddy`: upgrade [`caddy`](https://hub.docker.com/_/caddy) to [`2.9.1-alpine`](https://hub.docker.com/layers/library/caddy/2.9.1-alpine/images/sha256-c1b2ca303d5fe9c33f74c571066b35a087c3d2501463454cc02e252371222d8b)

## 2025-02-11

### Changed
- remove `INSPIRE` plugin from GeoServer
- GeoServer: several changes related to vector tiles
- [Duplicate query: Add source_id and source_uid: ParkAPI](https://github.com/ParkenDD/park-api-v3/blob/835db0601821daae82c16a7c2d72641dd574072e/CHANGELOG.md#0190)


## 2025-02-04 2nd

### Changed

- [ParkAPI: Hotfix ParkAPI OpeningTime output for ParkAPI v1](https://github.com/ParkenDD/park-api-v3/blob/dca14b8195cb015f8e5076bce79d46861445c604/CHANGELOG.md#0181)


## 2025-02-04

### Added

- [ipl-proxy: add converter for `gbfs.api.ridedott.com` feeds](https://github.com/mobidata-bw/ipl-proxy/blob/main/CHANGELOG.md#2025-01-29)

### Changed

- [ipl-proxy: replace converter for `gbfs.prod.sharedmobility.ch/v2/gbfs/mobility` feed](https://github.com/mobidata-bw/ipl-proxy/edit/main/CHANGELOG.md#2025-01-24)
- [dagster-pipeline/dagster-daemon/dagster-dagit: upgrade to `2025-01-28T15-57`](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/main/CHANGELOG.md#2025-01-28)
- [ParkAPI: Switch to Alpine base image and Python 3.12](https://github.com/ParkenDD/park-api-v3/blob/454c2418eca7e938e0c5f7af5fd3f372a049ea63/CHANGELOG.md#0180)
- [ParkAPI Sources: Add required attributes at several converters](https://github.com/ParkenDD/park-api-v3/blob/454c2418eca7e938e0c5f7af5fd3f372a049ea63/CHANGELOG.md#fixes)


## 2025-01-28

### Added

- [x2gbfs 2024-12-19: add Cantamen provider teilauto_schwaebisch_hall](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2024-12-19)
- GeoServer: add vector tile caching to all layers, edit sql statement of `MobiData-BW:charge_points`, change bounding boxes of `MobiData-BW:charge_points` and `MobiData-BW:transit_shapes_with_routes`
- [OCPDB 1.3: Mitigate OCPI compatibility issues](https://github.com/binary-butterfly/ocpdb/blob/cc53f403c32e8d9a645064b36f22b9b3992060f5/CHANGELOG.md#version-130)

⚠️ The OCPDB changes might have effects on clients, as it changes the type of `id` from integer (which was wrong) to
string in OCPDBs public JSON output, and creates a clear logic how to name upstream field identifiers. More details on
that can be found [at the issue](https://github.com/binary-butterfly/ocpdb/issues/81).

The OCPI changes also introduce a new `strict` mode: with `?strict=true`, you will get OCPI objects without
additional attributes.


### Changed

- `gtfs-api`: Upgrade PostgREST from 12.2.3 to [12.2.5](https://github.com/PostgREST/postgrest/releases/tag/v12.2.5)
- [ParkAPI 0.17.3: Better sources output and documentation](https://github.com/ParkenDD/park-api-v3/blob/c9822011c8808349d528ae7e2af2d86f7a66834f/CHANGELOG.md#0173)


## 2025-01-21

### Added

- [ParkAPI: Add plausibility check for realtime_free_capacity values](https://github.com/ParkenDD/park-api-v3/blob/c92c028b0f97bbfe3c40a0c708d7042a555ea225/CHANGELOG.md#features)
- [ParkAPI Sources: Add VRN Park and Ride Realtime Converter](https://github.com/ParkenDD/park-api-v3/blob/c92c028b0f97bbfe3c40a0c708d7042a555ea225/CHANGELOG.md#features)
- [ParkAPI Sources: Add bahnv2 bike parking locked and open](https://github.com/ParkenDD/park-api-v3/blob/c92c028b0f97bbfe3c40a0c708d7042a555ea225/CHANGELOG.md#features)
- add dott_heilbronn GBFS feed

### Changed

- [ParkAPI Sources: opendata_swiss: change to new source_url](https://github.com/ParkenDD/park-api-v3/blob/c92c028b0f97bbfe3c40a0c708d7042a555ea225/CHANGELOG.md#fixes-2)
- OCPDB: Fix issue [with missing field at sw_stuttgart](https://github.com/binary-butterfly/ocpdb/blob/86cdd0d46afc5970a92458b5a0b306013958b605/CHANGELOG.md#version-123)


## 2025-01-15

### Added
- add dott de and dott ch feeds


## 2025-01-07

### Added
- GeoServer: added ferry and funicular to `mdbw_transit_stations_default` and `mdbw_transit_routes_default` gtfs styles
- OCPDB 1.2 with Stadtwerke Stuttgart
- OCPDB 1.2 with cron mechanisms for permanent data pulling

### Changed

- Centralize rabbitmq for better performance
- Improve rabbitmq healthcheck for better performance
- upgrade OCPDB to 1.2.1 with BNetzA Import Fix
- `dagster-pipeline`/`dagster-daemon`/`dagster-dagit`: upgrade to [`2024-12-03t09-35`](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/7ceecb4f622dc3a6ac9e6a3179885b4d17b62301/CHANGELOG.md#2024-12-03)
- `lamassu`: upgraded [`lamassu`](https://github.com/entur/lamassu) to [2024-12-17T19-37](https://hub.docker.com/layers/entur/lamassu/2024-12-17T19-37/images/sha256-7fb67b8f7a7395a9ec726dda7ed411679ef900fe0c4f3ec2da636cd4da5f603a). This i.e. includes immediate update after successful feed subscription (https://github.com/entur/lamassu/pull/592). As consequence, `X2GBFS_HEALTHCHECK_START_INTERVAL` is not necessary any longer and has been removed.
- `gtfs-api`: fix `gtfs_data_imported_at` Prometheus metric:
  - fix the format
  - grant access to the PostgreSQL function to PostgREST
  - move `text/plain` PostgreSQL domain into the `api` schema
- [ParkAPI 0.16.4 with fixes in Loki at Celery and Celery Crontab](https://github.com/ParkenDD/park-api-v3/blob/1227d469f877bf7a9b257cee3be6ea9e1531454e/CHANGELOG.md#0164)
- [ParkAPI 0.16.5 with fixes in config loading](https://github.com/ParkenDD/park-api-v3/blob/2076f5863d655fae1090350903d7cabc54427a70/CHANGELOG.md#0165)
- [x2gbfs 2024-12-19: rename stadtmobil_suedbaden to naturenergie_sharing](https://github.com/mobidata-bw/x2gbfs/blob/main/CHANGELOG.md#2024-12-19)


## 2024-12-20
### Added
- add `agency_id`, `agency_name` and `agency_url` to materialized view `shapes_with_routes`
- add GBFS providers donkey_bamberg, donkey_kiel, donkey_regensburg, donkey_le_locle, nextbike_nn

### Added
- add `agency_id`, `agency_name` and `agency_url` to materialized view `shapes_with_routes`
- add GBFS providers donkey_bamberg, donkey_kiel, donkey_regensburg, donkey_le_locle, nextbike_nn

### Changed
- remove obsolete GBFS providers tier_basel, tier_bern, tier_stgallen, tier_winterthur, tier_zurich


## 2024-12-11

### Added
- add MOQO providers flinkster_carsharing, oberschwabenmobil, gmuend_bewegt

### Changed
- VRS parking providers obtain new Mobilithek subscription ids


## 2024-12-10

### Added

- `gtfs-api`: Expose GTFS import date+time (`SELECT gtfs_data_imported_at()`) as a Prometheus metric under `/gtfs/rpc/gtfs_data_imported_at_metric`.

### Changed

- new namespace for GBFS feed voi_de to avoid conflict with voi_ch


## 2024-12-04

### Changed

- [ParkAPI 0.16.1](https://github.com/ParkenDD/park-api-v3/blob/908d1c4fe912ad3c7076098e20899458eb0db0c4/CHANGELOG.md#0161) with
  - Better logging and exception handling at converters
  - Moving access to static data to the night
  - Extended data at Kienzler source (GeoJSON PATCH system)
  - Better validation and therefore more valid parking sites at OpenData Swiss
  - Fix datetime format of Karlsruhe because they changed it
  - Code cleanup and other smaller improvements
- [ParkAPI 0.16.2 with a fix for static data imports via celery heartbeat](https://github.com/ParkenDD/park-api-v3/blob/451b1f511f377efbfb4552123070be6aff754dae/CHANGELOG.md#0162)


## 2024-11-20

### Changed

- [ParkAPI 0.15.3 Hotfix with a required database migration](https://github.com/ParkenDD/park-api-v3/blob/3a8fb1dd526b0def3d96790045d90daa05940beb/CHANGELOG.md)


## 2024-11-19

### Added
- add Cantamen provider gruene-flotte_freiburg
- add GBFS feed voi_de

### Changed

- deactivate GBFS feed voi_karlsruhe
- `ingesss`: upgraded [`traefik`](https://hub.docker.com/_/traefik) to [`v3.2`](https://hub.docker.com/layers/library/traefik/v3.2/images/sha256-e8a75d3640365b5a9f2b5fbcd8c745becdceabf3b7dc4e202094fb2bf03c1d37?context=explore)
- fix `natural order without a primary key` exception for layer transit_stations_with_served_routes
- `lamassu` container now depends on `x2gbfs` container startup, so feeds read from file system can be created before lamassu starts. To make sure all feeds have been created, set `X2GBFS_HEALTHCHECK_START_INTERVAL` to e.g. `60s`. For production use
- [Several ParkAPI Fixes](https://github.com/ParkenDD/park-api-v3/blob/fe93f699b3d6764c23fa7da8b00c7040865eb80f/CHANGELOG.md#0152)
- updated `mdbw_sharing_stations_default` style as `feed_id`s of static carsharing feeds changed


## 2024-11-05

### Changed
- deactivate Cantamen provider `my-e-car`

## 2024-10-30

### Changed

- ⚠️ `gtfs-importer`: upgraded [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v4-2024-10-24T17.43.02-76b148e`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/76b148e) – This is a breaking change because it switches the GTFS import back (from keeping all of them) to retaining only 2 databases, similar to the old (2024-09-17) behaviour of keeping only the most recent ones.
- `gtfs-importer`: work around [possible GTFS download bug in `postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer/issues/10) by using plain `curl`
- GeoServer: rollback from version `2.26.0` to `2.25.3`
- ParkAPI 0.15.1 with [minor fixes and plugin maintenance](https://github.com/ParkenDD/park-api-v3/blob/bdd2c5a5596403220696fdb9e33b6ce5bc9ba842/CHANGELOG.md#0151)
- x2gbfs: updated to 2024-10-28T06-10


## 2024-10-17

### Added
- GeoServer: added descriptions to `parking_sites` attributes; updated `MobiData-BW:mdbw_sharing_stations_default` for current and upcoming static GBFS feeds

- ParkAPI 0.15.0 with new [Kienzler VVS Converter](https://github.com/ParkenDD/park-api-v3/blob/cf3b138151fd52b94cb2668ae34f9037a4d7be9c/CHANGELOG.md#0150)

### Changed
- GeoServer: updated GeoServer from 2.25.3 to 2.26.0; renamed `parking_sites` to `parking_sites_car`

- ParkAPI 0.15.0 with several [converter enhancements and fixes](https://github.com/ParkenDD/park-api-v3/blob/cf3b138151fd52b94cb2668ae34f9037a4d7be9c/CHANGELOG.md#0150)
- x2gbfs: updated to 2024-10-17T09-25

## 2024-10-08

### Added
- ParkAPI: added 26 units for provider kienzler_bike_and_ride

### Changed
- `lamassu`: upgraded [`lamassu`](https://github.com/entur/lamassu) to [2024-09-27T11-21](https://hub.docker.com/layers/entur/lamassu/2024-09-27T11-21/images/sha256-0f849baac422c1af11e2844e7dcd540a81a36414805e22c75243be2cea375a85?context=explore). This i.e. includes the `stationEntityCacheMinimumTtl` and `stationEntityCacheMaximumTtl`configuration options.
- [ParkAPI 0.14.3 with a fix at BFRK converter](https://github.com/ParkenDD/park-api-v3/blob/9061cdeaaa16a2336e2d7a874d7331f5c2c2d2bd/CHANGELOG.md#0143)
- `gtfs-importer`: upgraded [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v4-2024-10-03T22.54.08-d81cfdd`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/d81cfdd)

## 2024-10-01

### Added
- GeoServer: added `MobiData-BW:parking_sites_item` as a new layer
- GeoServer: `purpose` attribute added to `MobiData-BW:parking_sites_bicycle`

### Changed

- `gtfs-importer`: upgraded [`postgis-gtfs-importer`](https://github.com/mobidata-bw/postgis-gtfs-importer) to [`v4-2024-09-24T15.06.43-9a66d7d`](https://github.com/mobidata-bw/postgis-gtfs-importer/tree/9a66d7d)
- `gtfs-importer`: changed it not to remove redundant stops (i.e. with all fields being equal) before importing
- `gtfs-importer`: changed it to download GTFS datasets as `IPL (MobiData-BW)` (previously just `MobiData-BW`)
- GeoServer: updated style `mdbw_sharing_stations_default`
- GeoServer: updated `purpose` attribute in `MobiData-BW:parking_sites`
- `dagster-pipeline`/`dagster-daemon`/`dagster-dagit`: upgrade to [`2024-10-01T12-53`](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/f70996808fb4128cf6f5ceea4d7ac9be3646c614/CHANGELOG.md#2024-10-01)

## 2024-09-24

### Changed

- [ParkAPI 0.14.1 with multiple smaller fixes](https://github.com/ParkenDD/park-api-v3/blob/e9276c2d3f6c3c59f07088671223abe3ec2c28de/CHANGELOG.md#0141)
- [ParkAPI 0.14.2 with multiple smaller fixes](https://github.com/ParkenDD/park-api-v3/blob/e9276c2d3f6c3c59f07088671223abe3ec2c28de/CHANGELOG.md#0142)
- ipl-proxy: updated to 2024-09-17T05-58
- x2gbfs: updated to 2024-09-23T09-55

## 2024-09-17

### Added

- GBFS Feed nextbike_ae for Nextbike Strasbourg
- ParkAPI 0.14.0 with (Herrenberg Bike Converter)[https://github.com/ParkenDD/park-api-v3/blob/c196845d5de7419ce3753a498e9c5e943935427f/CHANGELOG.md#0140]

### Changes

- ParkAPI 0.14.0 with (Fixes at Documentation)[https://github.com/ParkenDD/park-api-v3/blob/c196845d5de7419ce3753a498e9c5e943935427f/CHANGELOG.md#0140]
- ParkAPI 0.14.0 with (Park and Ride at BFRK)[https://github.com/ParkenDD/park-api-v3/blob/c196845d5de7419ce3753a498e9c5e943935427f/CHANGELOG.md#0140]
- lamassu: updated to 2024-09-16T06-09. This i.e. includes the following changes:
  - https://github.com/entur/lamassu/pull/518: Add subscription update interceptor to add systemId to update logs
  - https://github.com/entur/lamassu/pull/530: Improve: allow configurable minimum max-age for cache-control directive
  - https://github.com/entur/lamassu/pull/527: Add bounding box search functionality to vehicles and stations queries
  - https://github.com/entur/lamassu/pull/516: Improve id validation (now conformant to GBFS spec)
  - https://github.com/entur/lamassu/pull/512: Map current_range_meters as provided instead of setting a missing value to 0.0


## 2024-09-10

### Added

- GBFS Feed for new carsharing provided flinkster added (via x2gbs version 2024-09-05T12-13)
- ParkAPI 0.13.0 with [new Hüfner Push Converter](https://github.com/ParkenDD/park-api-v3/blob/d59e1fe9dbc0e6203bf4b1d663c29c8dbe7c0156/CHANGELOG.md#features)
- GeoServer: Added `station_id` to `MobiData-BW:sharing_vehicles` and removed sharing stations where `station_id` is null
- GeoServer: Added the new category "Keine Echtzeitdaten" (no realtime data) to the `mdbw_sharing_stations_default` style
- GeoServer: Added an INSPIRE plugin


### Changes

- ParkApi 0.13.0 with [BFRK: Make URL configurable](https://github.com/ParkenDD/park-api-v3/blob/d59e1fe9dbc0e6203bf4b1d663c29c8dbe7c0156/CHANGELOG.md#fixes-1)
- ParkApi 0.13.0 with [Karlsruhe Bike: Ignore missing capacities](https://github.com/ParkenDD/park-api-v3/blob/d59e1fe9dbc0e6203bf4b1d663c29c8dbe7c0156/CHANGELOG.md#fixes-1)
- ParkApi 0.13.0 with [APCOA: Ignore missing coordinates](https://github.com/ParkenDD/park-api-v3/blob/d59e1fe9dbc0e6203bf4b1d663c29c8dbe7c0156/CHANGELOG.md#fixes-1)
- ParkApi 0.13.0 with [APCOA: Fix OSM Opening Times](https://github.com/ParkenDD/park-api-v3/blob/d59e1fe9dbc0e6203bf4b1d663c29c8dbe7c0156/CHANGELOG.md#fixes-1)
- ParkApi 0.13.1 with [has_fee True at all Heidelberg parking sites](https://github.com/ParkenDD/park-api-v3/blob/d59e1fe9dbc0e6203bf4b1d663c29c8dbe7c0156/CHANGELOG.md#fixes)
- ipl-proxy: updated to 2024-09-09T13-44
- x2gbfs: updated to 2024-09-10T05-57

## 2024-09-03

### Added

- ⚠️ ParkAPI 0.12.0 with [using BFRK API](https://github.com/ParkenDD/park-api-v3/blob/10fa3303ac21247a5ef1dc57cd9eb100bc18964f/CHANGELOG.md#featues).
  If you used the `bfrk` converters before, please make sure that you update your config.
- ParkAPI 0.12.0 with [max_with support](https://github.com/ParkenDD/park-api-v3/blob/10fa3303ac21247a5ef1dc57cd9eb100bc18964f/CHANGELOG.md#featues).


### Changes

- ParkAPI 0.12.0 with [dynamic Realtime Setting at Karlsruhe](https://github.com/ParkenDD/park-api-v3/blob/10fa3303ac21247a5ef1dc57cd9eb100bc18964f/CHANGELOG.md#fixes)
- ParkAPI 0.12.0 [fixing VRS UID mapping](https://github.com/ParkenDD/park-api-v3/blob/10fa3303ac21247a5ef1dc57cd9eb100bc18964f/CHANGELOG.md#fixes)
- ipl-proxy: updated to 2024-09-03T06-27
- x2gbfs: updated to :2024-09-03T06-22


## 2024-08-20

### Changes

- ParkAPI 0.10.0 with [Parking Site Groups](https://github.com/ParkenDD/park-api-v3/blob/9a02a9694bcda107bb5a8dd2100591b8ddc3b7d3/CHANGELOG.md#0100)
- ⚠️ ParkAPI 0.10.0 with [Kienzler SplitUp](https://github.com/ParkenDD/park-api-v3/blob/9a02a9694bcda107bb5a8dd2100591b8ddc3b7d3/CHANGELOG.md#0100).
  If you used the `kienzler` converter before, please make sure that you update your config.
- ParkAPI 0.11.0 with [new converters for Konstanz, Bondorf, Kirchheim, Neustadt and Vaihingen](https://github.com/ParkenDD/park-api-v3/blob/d7255dcb6d005202cbbca99817ab499db35469ef/CHANGELOG.md#0110)

### Fixes

- ParkAPI 0.10.0 with [Karlsruhe Converter Fix](https://github.com/ParkenDD/park-api-v3/blob/9a02a9694bcda107bb5a8dd2100591b8ddc3b7d3/CHANGELOG.md#0100)
- ParkAPI 0.10.0 with [SQL Query optimizations for faster responses](https://github.com/ParkenDD/park-api-v3/blob/9a02a9694bcda107bb5a8dd2100591b8ddc3b7d3/CHANGELOG.md#0100)
- ParkAPI 0.11.0 with [a fix for Kienzler split-up introduced in 0.10.0](https://github.com/ParkenDD/park-api-v3/blob/d7255dcb6d005202cbbca99817ab499db35469ef/CHANGELOG.md#0110)


## 2024-08-13

### Added

- ParkAPI 0.9.0 with [Swiss OpenData](https://github.com/ParkenDD/park-api-v3/blob/ff4d20ed47ebcdc1cc9bf5c9ea7fbf48218cba68/CHANGELOG.md#090)


### Changes

- `gtfs-api`: Upgrade PostgREST from 12.2.2 to [12.2.3](https://github.com/PostgREST/postgrest/releases/tag/v12.2.3)
- ParkAPI 0.9.0 with [Fixes for Ellwangen, Karlsruhe, Goldbeck, Ulm, Herrenberg, BFRK](https://github.com/ParkenDD/park-api-v3/blob/ff4d20ed47ebcdc1cc9bf5c9ea7fbf48218cba68/CHANGELOG.md#090):


## 2024-07-31

### Changes

- Geoserver: Upgrade from 2.25.2 to 2.25.3 (see [geoserver/releases](https://github.com/geoserver/geoserver/releases/))

## 2024-07-23

### Changes

- ParkAPI 0.8.0 with [better logging](https://github.com/ParkenDD/park-api-v3/pull/178) ,
  [Goldbeck converter](https://github.com/ParkenDD/parkapi-sources-v3/pull/68) and
  [fixes in Karlsruhe converter](https://github.com/ParkenDD/parkapi-sources-v3/pull/75)

### Added

 * Reactivation of GBFS feed: stadtmobil_rhein-neckar


## 2024-07-16

### Changes

- ipl-dagster-pipeline is updated to [v2024-07-05t15-39](https://github.com/mobidata-bw/ipl-dagster-pipeline/blob/b8c202575e2ee4596c541cf4a7812c4a8fb81118/CHANGELOG.md#2024-07-05), this includes the following changes:
  - reduce CPU shares of GTFS import to 512 (https://github.com/mobidata-bw/ipl-dagster-pipeline/pull/140)
  - bump dagster to v1.7.12 and dagster-docker to v0.23.12 (https://github.com/mobidata-bw/ipl-dagster-pipeline/pull/155)
 * [ParkAPI 0.7.1 with new converters](https://github.com/ParkenDD/park-api-v3/blob/13c04ce93c0294bf162bc7d00130ba8f4b97c9d3/CHANGELOG.md#version-070)

### Added
* Add vector tiles support for layer `MobiData-BW:roadworks`.

### Fixes
- WFS: `sharing_station.capacity` is changed to an integer field, `vehicle.max_range_meters` and `vehicle.current_range_meters`, according to the [GBFS spec](https://github.com/MobilityData/gbfs/blob/cd75662c25180f68f76237f88a861d82e940cf3b/gbfs.md?plain=1#L1044), to float.
- WFS: `sharing_station_status` now reports vehicle availability for the feed's predominant `form_factor`, even for station, which don't have `vehicle_types_available` explicitly stated.

### Tasks

* Following docker image updates:
  * Lamassu: Upgrade from v2024-06-19T21-49 to v2024-07-08T06-22
  * `ipl-db`: Upgrade PostGIS from `15-3.3-alpine` to `15-3.4-alpine`


## 2024-07-09

### Changes
- GBFS Feed changes:
  - With Lamassu [v2024-06-17T13-28](https://github.com/entur/lamassu/blob/94db9e69fe841621617b91bc2948cb902475d5ca/Changelog.md), we now support GBFS 3.0. To request feeds in the new GBFS 3.0 version, instead of `sharing/gbfs` use `sharing/gbfs/v3/manifest.json`.
  - ⚠️ With Lamassu [v2024-06-17T13-28](https://github.com/entur/lamassu/blob/94db9e69fe841621617b91bc2948cb902475d5ca/Changelog.md), accessing feeds which are not yet retreived from upstream will return an http status 502 (BAD GATEWAY) instead of 404 (NOT FOUND).
  - my-e-car : added pricing plans for my-e-car (see [x2gbfs v2024-07-03](https://github.com/mobidata-bw/x2gbfs/blob/3c9f6c51aed7648c7f4a7f40858d08b63b739755/CHANGELOG.md#2024-07-03))
- ⚠️ In the GTFS API (`/gtfs`), all [`geography`](https://postgis.net/docs/manual-3.4/using_postgis_dbmanagement.html#PostGIS_Geography)-based columns have been changed from a hex encoding of the PostGIS-specific binary representation to [GeoJSON](https://geojson.org). If you depend on the current format of `shape_pt_loc` in `/gtfs/shapes` or `stop_loc` in `/gtfs/stops`, you will have to adapt your code. For example, the `stop_loc` format of stop `de:08231:50_Parent` (*Pforzheim Hauptbahnhof*) changes from `"0101000020E6100000D28BDAFD2A68214003098A1F63724840"` to `{"type":"Point","coordinates":[8.703453,48.89365]}`.
* ParkAPI: Disable the Loki integration.
	* Set `LOKI_ENABLED` to `false`. This can be overridden with a `$LOKI_ENABLED` environment variable.
	* Remove the default value for the `LOKI_URL` config, as it is only required if the Loki integration is enabled. The value was specific to MobiData BW's IPL deployment anyways, so we moved its definition into another (private) repo.
 * ipl-proxy: updated to 2024-07-10T14-11
 * x2gbfs: updated to 2024-07-15T12-14
 * Map URLs in `etc/index-page/index.html` updated


### Fixes

- GBFS Feeds:
  - Lime: for feeds of provider `Lime`, `station_status` and `station_information` feeds are from gbfs.json, as `Lime` associates all free floating bikes to a single station, which is semantically wrong (see [ipl-proxy v2024-06-19](https://github.com/mobidata-bw/ipl-proxy/blob/ab0f957b57fcf39335e7d4dff496272cba5bf1c4/CHANGELOG.md).
  - my-e-car, stadtmobil, lastenvelo_fr, voi_raumobil, deer: the vehicle_type.return_constraint was mis-spelled and is now fixed. (https://github.com/mobidata-bw/x2gbfs/pull/129)
  - nextbike: missing `max_range_meters` and `current_range_meters` are provided for `propulsion_type` != `human`.
  - bird: empty feeds `station_information`, `station_status` and `free_bike_status`, some of which have invalid lastUpdated values, have been removed.
* ParkAPI: Fixes an issue with missing ParkAPI realtime data (see [ParkAPI's v0.6.3 changelog](https://github.com/ParkenDD/park-api-v3/blob/0.6.3/CHANGELOG.md#version-063)).

### Added

 * Addition of GBFS feed: stadtmobil_rhein-neckar
 * Addition of `capacity` attribute to sharing stations layers as `java.lang.Integer` in Geoserver
 * Addition of `photo_url` attribute to `parking_sites` and `parking_sites_bicycle`

### Removed

* Removed GBFS feeds: bird-bulle, bird-uster, bird-winterthur, tier_rotkreuz

### Tasks

* Several docker image updates:
  * Lamassu: Upgrade from v2024-04-29T06-37 to v2024-06-19T21-49
  * Geoserver: Upgrade from 2.24.3 to 2.25.2 (see [geoserver/releases](https://github.com/geoserver/geoserver/releases/))
  * ParkAPI: Upgrade from 0.6.2 to 0.6.3 (see the [v0.6.3 changelog](https://github.com/ParkenDD/park-api-v3/blob/0.6.3/CHANGELOG.md#version-063))
  * Caddy: Upgrade from `2.8.1-alpine` to `2.8.4-alpine`
  * RabbitMQ: Upgrade from v3.12 to v3.13
  * Redis: Upgrade from `6-alpine` to `7-alpine`
  * Traefik: Upgrade from v2.11 to v3.1
  * Pipeline: Pin images versions to current version v2024-05-17t14-01


## [2024-06-18]

### Added

* ParkAPI: [Multiple new converters at ParkAPI Sources 0.5.0](https://github.com/ParkenDD/parkapi-sources-v3/blob/main/CHANGELOG.md#050)


### Fixes

* ⚠️ The `ipl-db` PostgreSQL database (server) doesn't bind on the host port `$IPL_POSTGRES_PORT` (default `5432`) anymore. – This change is intended to make it harder for adversaries to access the DB, particularly if IPL is deployed on a NAT-/firewall-less machine. You can still access the DB using the container port, whose IP address can be obtained using `docker inspect --format json "$(docker compose --env-file .env --env-file .env.local ps ipl-db --format '{{print .ID}}')" | jq -r '.[0].NetworkSettings.Networks | .[keys_unsorted[0]].IPAddress'`.
* ⚠️ The `pgbouncer` service doesn't bind on the host port `$PGBOUNCER_POSTGRES_PORT` (default `6432`) anymore. – Refer to the `ipl-db` change above for more details.
* Upgrade [x2gbfs](https://github.com/mobidata-bw/x2gbfs) to version `2024-06-10T16-07`. [Its changelog](https://github.com/mobidata-bw/x2gbfs/blob/ca00440f6c7ce26542cdd8c6b858755c2de51b75/CHANGELOG.md) documents the following changes:
  * add discovery uris for `stadtwerk_tauberfranken` (https://github.com/mobidata-bw/x2gbfs/commit/8f1f026e7f2132fae30de2c450965df0746bbbdd)
  * add additional pricing plans for cantamen-based providers ([#117](https://github.com/mobidata-bw/x2gbfs/pull/117))
  * fix: deer vehicles with missing extended properties are supported now, vehicles that can't be parsed from source will be ignored and a warning reported ([#116](https://github.com/mobidata-bw/x2gbfs/pull/116))
  * add deeplinks for MOQO-based providers, i.e. `stadtwerk_tauberfranken`
  * fix: remove plus and minus (`-`/`+`) chars from cantamen vehicle type ids to workaround lamassu id restriction
* ParkAPI: [Fixes calculating geo-distance at matching service](https://github.com/ParkenDD/park-api-v3/pull/162)
* ParkAPI: [Multiple fixes at ParkAPI Sources 0.5.0](https://github.com/ParkenDD/parkapi-sources-v3/blob/d606d8e9532ccb39bf855cfebe98e31f8486b26c/CHANGELOG.md#050)


## [2024-06-04]

### Features

* ParkAPI: Deletes ParkingSites if they don't exist in the latest pull / push
* ParkAPI: Several Improvements for Duplicate Matching Service:
  * Don't offer ParkingSites with different purposes as duplicates
  * Don't offer ParkingSites from the same source as duplicates as this is an data source issue
  * Add several fields at the duplicate JSON / CSV output
  * Add header line to duplicate CSVs
  * Give the ability to set the radius from client side
  * Improved output mechanisms
* New GBFS feed zeo_bruchsal (https://github.com/mobidata-bw/ipl-orchestration/pull/162)
* ParkAPI: Fixes at Bahn and Karlsruhe Converter


### Fixes

* ParkAPI: Add missing fields to OpenAPI documentation


## [2024-05-29]

### Fixes

* [Fixes ParkAPI issues at duplicate generation and downgrade migration](https://github.com/ParkenDD/park-api-v3/releases/tag/0.4.2)
* [Fixes ParkAPI lat/lon issue at XLSX uploads](https://github.com/ParkenDD/park-api-v3/releases/tag/0.4.3)


## [2024-05-21]

### Added

* [New ParkAPI sources](https://github.com/ParkenDD/parkapi-sources-v3/blob/0.4.0/CHANGELOG.md#040)
* [New experimental ParkAPI source RadVIS](https://github.com/ParkenDD/parkapi-sources-v3/blob/0.4.0/CHANGELOG.md#040)
* [Experimental ParkAPI duplicate matching](https://github.com/ParkenDD/park-api-v3/pull/144),
  additional information [at README](https://github.com/ParkenDD/park-api-v3?tab=readme-ov-file#flag-duplicates-via-command-line-interface)
* ParkAPI data model extension at `ParkingSite.type` (new enum values), `ParkingSite.tags` (generic tag system) and `ParkingSite.photo_url`
  (photos
* Addition of new bicycle parking style `mdbw_parking_sites_bicycle_types` in GeoServer based on `type` attribute after new bicycle parking layer `MobiData-BW:parking_sites_bicycle` was added
* Addition of `max_height` attribute to parking_sites layer

### Changed

* [Some converter fixes from ParkAPI sources project](https://github.com/ParkenDD/parkapi-sources-v3/blob/0.4.0/CHANGELOG.md#040)

### Removed

* bolt_winterthur GBFS feed


## [2024-05-08]

### Added

- Optional [cursor pagination at ParkAPI](https://github.com/ParkenDD/park-api-v3/pull/140)


## [2024-05-07]

### Added

- Added bike parking support in ParkAPI: https://github.com/ParkenDD/park-api-v3/pull/106 . Includes database migration
  and more fields in public API: https://api.mobidata-bw.de/park-api/documentation/public.html#/paths/v3-parking-sites/get
- [Normalizes radius search at ParkAPI](https://github.com/ParkenDD/park-api-v3/pull/133)
- Added new ParkAPI sources:
  - Barrierefreie Reisekette Baden-Württemberg: PKW-Parkplätze an Bahnhöfen
  - Barrierefreie Reisekette Baden-Württemberg: PKW-Parkplätze an Bushaltestellen
  - Barrierefreie Reisekette Baden-Württemberg: Fahrrad-Parkplätze an Bahnhöfen
  - Barrierefreie Reisekette Baden-Württemberg: Fahrrad-Parkplätze an Bushaltestellen
  - Stadt Neckarsulm: Fahrrad-Abstellanlagen
  - Kienzler
  - Stadt Mannheim
  - Stadt Buchen
  - Stadt Reutlingen: Fahrrad-Abstellanlagen
  - Baden-Württemberg: Parken und Mitfahren
- Geoserver: Added `parking_sites_bicycle` WMS/WFS layer

### Changed

- Fixed ParkAPI v1 endpoint to match old API specs: https://github.com/ParkenDD/park-api-v3/pull/127
- Changed to ParkAPI module approach: https://github.com/ParkenDD/park-api-v3/pull/106 . Published at
  https://pypi.org/project/parkapi-sources/
- Changed config file layout at ParkAPI, now all sources are defined in the same place. Example config:
  https://github.com/ParkenDD/park-api-v3/blob/75a87ffe6edd3eece57a4b73692f01b6695c74e0/config_dist_dev.yaml
- Fixes OpenAPI response schema at generic parking site endpoints
- Upgrade [Lamassu](https://github.com/entur/lamassu) to version 2024-04-29T06-37. This i.e. solves feed subscription issues on startup  (https://github.com/entur/lamassu/issues/442) and a metrics issue (see https://github.com/entur/lamassu/pull/439). ⚠️ Note: some metrics changed with this release, so monitoring/alerting configs might need to be updated.
- Upgrade [x2gbfs](https://github.com/mobidata-bw/x2gbfs) to version 2024-05-02t15-46. This i.e. solves lamassu's feed ingestion issues for `stadtmobil_karlsruhe` by removing currently unsupported characters from cantamen's vehicle type ids (see https://github.com/mobidata-bw/x2gbfs/pull/99 and https://github.com/mobidata-bw/x2gbfs/pull/103).
- Upgrade Geoserver to [version 2.24.3](https://geoserver.org/announcements/2024/04/18/geoserver-2-24-3-released.html) (includes [2.24.2 changes](https://geoserver.org/announcements/vulnerability/2024/01/24/geoserver-2-24-2-released.html)).
- Geoserver layer and style changes (https://github.com/mobidata-bw/ipl-orchestration/pull/146):
  - set defaultLocale to `de`
  - mapped SQL View bases feature's fid to primary key and made some geom types more specific

### Removed

-

## [2024-04-30]

### Added

- Add a CHANGELOG to document changes
- Add new GBFS feeds stadtmobil_karlsruhe (https://github.com/mobidata-bw/ipl-orchestration/pull/139) and nextbike_kk (https://github.com/mobidata-bw/ipl-orchestration/pull/140) (includes x2gbfs upgrade to 2024-04-30t05-08)

### Changed

- Changed gbfs feed update interval from 30s to 60s (60000ms) for prod, 6h for other machines. This can be configured via the new LAMASSU_FEED_UPATE_INTERVAL_IN_MS parameter, which defaults to 6h.
- Fix: For provider deer, inactive bookings are now ignored when calculating `is_reserved` status (https://github.com/mobidata-bw/x2gbfs/pull/95)
- Minor WMS styling changes (https://github.com/mobidata-bw/ipl-orchestration/pull/135)
