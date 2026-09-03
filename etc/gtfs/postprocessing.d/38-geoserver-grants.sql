-- We import into a temporary schema, which we later rename to its intended naming, analogous to postgis-gtfs-importer#v8.
\set geoserver_schema '"geoserver_tmp"'

GRANT USAGE ON SCHEMA :geoserver_schema TO postgrest;
GRANT SELECT ON ALL TABLES IN SCHEMA :geoserver_schema TO postgrest;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA :geoserver_schema TO postgrest;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA :geoserver_schema TO postgrest;
