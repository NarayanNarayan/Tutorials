// Spatial Types
// POINT values, coordinate reference systems, distance queries, and point
// indexes.
//
// Writes: creates and removes :Demo nodes.

// ---------------------------------------------------------------------------
// Coordinate reference systems
// ---------------------------------------------------------------------------
// Four CRSs, chosen implicitly by which keys you pass to point():
//
//   SRID 7203  cartesian      {x, y}                       flat plane, 2D
//   SRID 9157  cartesian-3d   {x, y, z}                    flat space, 3D
//   SRID 4326  wgs-84         {longitude, latitude}        Earth, 2D
//   SRID 4979  wgs-84-3d      {longitude, latitude, height} Earth, 3D
//
// Points of different CRSs are never comparable - distance between them is
// null, not an error.

// Example 1: One of each
RETURN point({x: 3, y: 4})                                  AS cartesian,
       point({x: 3, y: 4, z: 5})                            AS cartesian_3d,
       point({longitude: -0.1278, latitude: 51.5074})       AS wgs84,
       point({longitude: -0.1278, latitude: 51.5074, height: 35}) AS wgs84_3d;

// Example 2: Inspect the CRS
WITH point({longitude: -0.1278, latitude: 51.5074}) AS london
RETURN london,
       london.srid      AS srid,
       london.crs       AS crs,
       london.x         AS x_is_longitude,
       london.y         AS y_is_latitude,
       london.longitude AS longitude,
       london.latitude  AS latitude;

// Example 3: x/y and longitude/latitude are aliases on a WGS-84 point, but a
// cartesian point has only x/y. Asking a cartesian point for .longitude is an
// *error*, not null - unlike a missing property on a node:
//   RETURN point({x: 3, y: 4}).longitude;
//   -> Field: longitude is not available on cartesian point
WITH point({x: 3, y: 4}) AS flat
RETURN flat.x, flat.y, flat.srid;

// Example 4: Force a CRS explicitly
RETURN point({x: -0.1278, y: 51.5074, crs: 'wgs-84'}) AS explicit_wgs84,
       point({x: 3, y: 4, crs: 'cartesian'})          AS explicit_cartesian;

// ---------------------------------------------------------------------------
// Distance
// ---------------------------------------------------------------------------

// Example 5: point.distance returns metres for WGS-84 and plain units for
// cartesian
WITH point({longitude: -0.1278, latitude: 51.5074}) AS london,
     point({longitude: -74.0060, latitude: 40.7128}) AS newYork
RETURN round(point.distance(london, newYork)) AS metres,
       round(point.distance(london, newYork) / 1000) AS kilometres;

// Example 6: Cartesian distance is plain Euclidean
RETURN point.distance(point({x: 0, y: 0}), point({x: 3, y: 4})) AS pythagoras;

// Example 7: Mixing CRSs gives null rather than a wrong answer
RETURN point.distance(point({x: 0, y: 0}),
                      point({longitude: 0, latitude: 0})) AS incomparable;

// Example 8: 3D distance accounts for height
RETURN point.distance(point({x: 0, y: 0, z: 0}), point({x: 3, y: 4, z: 12})) AS distance_3d;

// ---------------------------------------------------------------------------
// A worked example
// ---------------------------------------------------------------------------

// Example 9: Set up some located nodes
CREATE (:Demo:Cinema {name: 'Prince Charles',  location: point({longitude: -0.1300, latitude: 51.5119}), screens: 2}),
       (:Demo:Cinema {name: 'BFI Southbank',   location: point({longitude: -0.1146, latitude: 51.5069}), screens: 4}),
       (:Demo:Cinema {name: 'Everyman Baker St', location: point({longitude: -0.1573, latitude: 51.5205}), screens: 3}),
       (:Demo:Cinema {name: 'Rio Dalston',     location: point({longitude: -0.0757, latitude: 51.5480}), screens: 1}),
       (:Demo:Cinema {name: 'Watershed',       location: point({longitude: -2.5975, latitude: 51.4500}), screens: 3}),
       (:Demo:Cinema {name: 'Cornerhouse',     location: point({longitude: -2.2340, latitude: 53.4750}), screens: 3});

// Example 10: Nearest first
WITH point({longitude: -0.1278, latitude: 51.5074}) AS me
MATCH (c:Demo:Cinema)
RETURN c.name,
       round(point.distance(c.location, me)) AS metres_away
ORDER BY metres_away;

// Example 11: Within a radius - the "find near me" query
WITH point({longitude: -0.1278, latitude: 51.5074}) AS me
MATCH (c:Demo:Cinema)
WHERE point.distance(c.location, me) < 5000
RETURN c.name, round(point.distance(c.location, me)) AS metres_away
ORDER BY metres_away;

// Example 12: A bounding box with point.withinBBox
WITH point({longitude: -0.20, latitude: 51.45}) AS southWest,
     point({longitude: -0.05, latitude: 51.56}) AS northEast
MATCH (c:Demo:Cinema)
WHERE point.withinBBox(c.location, southWest, northEast)
RETURN c.name, c.location
ORDER BY c.name;

// Example 13: Combine a spatial filter with a graph traversal - the thing a
// pure geospatial store cannot do
WITH point({longitude: -0.1278, latitude: 51.5074}) AS me
MATCH (c:Demo:Cinema)
WHERE point.distance(c.location, me) < 5000
RETURN c.name,
       c.screens,
       round(point.distance(c.location, me)) AS metres_away
ORDER BY metres_away;

// Example 14: Distances between every pair
MATCH (a:Demo:Cinema), (b:Demo:Cinema)
WHERE a.name < b.name
RETURN a.name, b.name, round(point.distance(a.location, b.location) / 1000, 1) AS km
ORDER BY km
LIMIT 10;

// Example 15: The centroid of a set of points
MATCH (c:Demo:Cinema)
WITH avg(c.location.longitude) AS lon, avg(c.location.latitude) AS lat
RETURN point({longitude: lon, latitude: lat}) AS centroid;

// ---------------------------------------------------------------------------
// Point indexes
// ---------------------------------------------------------------------------
// A point index makes distance and bounding-box predicates seekable. Without
// one, every node with the property is examined.

// Example 16: Create one
CREATE POINT INDEX cinema_location_idx IF NOT EXISTS
FOR (c:Demo) ON (c.location);

CALL db.awaitIndexes(30);

// Example 17: Confirm the plan uses it
EXPLAIN
WITH point({longitude: -0.1278, latitude: 51.5074}) AS me
MATCH (c:Demo:Cinema)
WHERE point.distance(c.location, me) < 5000
RETURN c.name;

EXPLAIN
WITH point({longitude: -0.20, latitude: 51.45}) AS sw,
     point({longitude: -0.05, latitude: 51.56}) AS ne
MATCH (c:Demo:Cinema)
WHERE point.withinBBox(c.location, sw, ne)
RETURN c.name;

// Example 18: Index configuration - the space-filling curve settings. The
// defaults are fine unless your data is very unevenly distributed.
SHOW INDEXES YIELD name, type, options
WHERE name = 'cinema_location_idx'
RETURN name, type, options;

// A tuned index looks like:
//   CREATE POINT INDEX geo_idx FOR (n:Place) ON (n.location)
//   OPTIONS {indexConfig: {
//     `spatial.wgs-84.min`: [-180.0, -90.0],
//     `spatial.wgs-84.max`: [180.0, 90.0]
//   }};

// ---------------------------------------------------------------------------
// Things point indexes do NOT help with
// ---------------------------------------------------------------------------
// - Ordering by distance still sorts; the index bounds the candidate set but
//   cannot return results in distance order
// - Polygon containment, routing, and projections are out of scope; use PostGIS
//   or a dedicated geospatial engine, or the neo4j-spatial plugin
// - point.distance is great-circle, not driving distance

// Example 19: The pragmatic pattern - bound with an index-friendly predicate
// first, then refine
WITH point({longitude: -0.1278, latitude: 51.5074}) AS me
MATCH (c:Demo:Cinema)
WHERE point.distance(c.location, me) < 10000       // index-assisted
WITH c, me, point.distance(c.location, me) AS d
WHERE d < 5000                                     // exact refinement
RETURN c.name, round(d) AS metres
ORDER BY d;

// ---------------------------------------------------------------------------
// Storing coordinates as separate properties
// ---------------------------------------------------------------------------

// Example 20: If you receive lat/lon separately, build the point on write -
// storing them apart means no point index and manual haversine everywhere
MATCH (c:Demo:Cinema {name: 'Rio Dalston'})
SET c.lat = c.location.latitude, c.lon = c.location.longitude
RETURN c.name, c.lat, c.lon;

MATCH (c:Demo:Cinema {name: 'Rio Dalston'})
SET c.location = point({longitude: c.lon, latitude: c.lat})
REMOVE c.lat, c.lon
RETURN c.name, c.location;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX cinema_location_idx IF EXISTS;

MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
