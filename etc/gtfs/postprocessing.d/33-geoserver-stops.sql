\getenv gtfs_schema_raw GTFS_IMPORTER_SCHEMA
\set gtfs_schema '"' :gtfs_schema_raw '"'
-- We import into a temporary schema, which we later rename to its intended naming, analogous to postgis-gtfs-importer#v8.
\set geoserver_schema '"geoserver_tmp"'

CREATE VIEW :geoserver_schema.stops AS
	SELECT *
	FROM :gtfs_schema.stops;
