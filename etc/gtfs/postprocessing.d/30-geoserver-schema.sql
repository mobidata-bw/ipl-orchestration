\getenv gtfs_final_schema_raw GTFS_IMPORTER_FINAL_SCHEMA
-- We import into a temporary schema, which we later rename to its intended naming, analogous to postgis-gtfs-importer#v8.
\set geoserver_schema '"' :gtfs_final_schema_raw '_geoserver_tmp"'

-- todo: also set `search_path`? see https://github.com/mobidata-bw/postgis-gtfs-importer/blob/199ae1cecd8ac69c854edc28519b08cd3fb2d387/import-sql.sh#L38-L39

CREATE SCHEMA :geoserver_schema;
