-- PostGIS Examples
-- This file demonstrates PostGIS extension (requires installation)

-- Enable extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Example 1: Create table with geometry
CREATE TABLE locations (
    location_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    coordinates GEOMETRY(POINT, 4326)
);

-- Example 2: Insert point
INSERT INTO locations (name, coordinates)
VALUES ('New York', ST_GeomFromText('POINT(-74.0060 40.7128)', 4326));

-- Example 3: Query distance
SELECT 
    name,
    ST_Distance(
        coordinates,
        ST_GeomFromText('POINT(-74.0060 40.7128)', 4326)
    ) AS distance
FROM locations;

-- Example 4: Spatial query
SELECT * FROM locations
WHERE ST_DWithin(
    coordinates,
    ST_GeomFromText('POINT(-74.0060 40.7128)', 4326),
    10000  -- 10km
);

-- Note: PostGIS requires separate installation
-- Install with: apt-get install postgresql-postgis (Ubuntu/Debian)

