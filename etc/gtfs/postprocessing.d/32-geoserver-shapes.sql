\getenv gtfs_schema_raw GTFS_IMPORTER_SCHEMA
\set gtfs_schema '"' :gtfs_schema_raw '"'
\getenv gtfs_final_schema_raw GTFS_IMPORTER_FINAL_SCHEMA
-- We import into a temporary schema, which we later rename to its intended naming, analogous to postgis-gtfs-importer#v8.
\set geoserver_schema '"' :gtfs_final_schema_raw '_geoserver_tmp"'

CREATE MATERIALIZED VIEW :geoserver_schema.shapes_with_routes AS
	SELECT
		shape_id,
		st_setsrid(any_value(shape), 4326) AS shape,
		route_type,
		array_to_string(array_agg(DISTINCT route_id), ', ') AS route_ids,
		array_to_string(array_agg(DISTINCT route_name), ', ') AS route_names,
		agency_id,
		agency_name,
		agency_url
	FROM (
		SELECT DISTINCT ON (shape_id, route_id)
			shapes.shape_id,
			shape,
			routes.route_id,
			route_type, -- todo: normalize into basic route type?
			coalesce(route_short_name, route_long_name) AS route_name,
			agency.agency_id,
			agency.agency_name,
			agency.agency_url
		FROM :gtfs_schema.shapes_aggregated shapes
		JOIN :gtfs_schema.trips ON shapes.shape_id = trips.shape_id
		JOIN :gtfs_schema.routes ON trips.route_id = routes.route_id
		JOIN :gtfs_schema.agency ON routes.agency_id = agency.agency_id
		WHERE route_short_name NOT LIKE '%SEV%'
	) t
	GROUP BY shape_id, route_type, agency_id, agency_name, agency_url;

-- allow filtering via Geoserver's CQL
-- todo: solve properly in gtfs-via-postgres, for all enums
DROP CAST IF EXISTS (:gtfs_schema.route_type_val AS text);
CREATE CAST (:gtfs_schema.route_type_val AS text) WITH INOUT AS ASSIGNMENT;

-- todo: primary/unique key?
CREATE INDEX shapes_with_routes_shape_idx
  ON :geoserver_schema.shapes_with_routes
  USING GIST (shape);
