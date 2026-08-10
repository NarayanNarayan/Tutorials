// Mathematical Functions
// Numeric, logarithmic, and trigonometric functions, plus the integer/float
// distinctions that cause wrong answers.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Numeric types
// ---------------------------------------------------------------------------
// Cypher has two numeric types: INTEGER (64-bit signed) and FLOAT (64-bit
// IEEE-754). There is no decimal type, so money should be stored as an
// integer number of minor units (cents) rather than a float.

// Example 1: Which is which
RETURN valueType(42)      AS int_literal,
       valueType(42.0)    AS float_literal,
       valueType(42 / 2)  AS int_division,
       valueType(42 / 4.0) AS float_division,
       valueType(2 ^ 3)   AS power_is_always_float;

// Example 2: Integer division truncates toward zero
RETURN 7 / 2      AS int_div,        // 3
       -7 / 2     AS negative_int_div, // -3, not -4
       7 / 2.0    AS float_div,       // 3.5
       7 % 2      AS modulo,
       -7 % 2     AS negative_modulo; // -1

// Example 3: The classic percentage bug
MATCH (m:Movie)
RETURN m.title,
       100 * m.budget / m.revenue        AS integer_math,
       100.0 * m.budget / m.revenue      AS float_math,
       round(100.0 * m.budget / m.revenue, 2) AS rounded
ORDER BY m.title
LIMIT 5;

// Example 4: Float precision. Never compare floats with =.
RETURN 0.1 + 0.2 AS not_quite,
       0.1 + 0.2 = 0.3 AS equality_fails,
       abs((0.1 + 0.2) - 0.3) < 0.0000001 AS epsilon_comparison;

// ---------------------------------------------------------------------------
// Rounding
// ---------------------------------------------------------------------------

// Example 5: The four rounding functions
RETURN round(3.5)     AS round_half_up,
       round(-3.5)    AS round_negative,
       round(3.14159, 2) AS round_to_places,
       floor(3.9)     AS floor,
       ceil(3.1)      AS ceil,
       sign(-5)       AS sign_negative,
       sign(0)        AS sign_zero,
       sign(5)        AS sign_positive;

// Example 6: round with an explicit rounding mode (Neo4j 5.x)
RETURN round(2.5, 0, 'HALF_UP')    AS half_up,
       round(2.5, 0, 'HALF_DOWN')  AS half_down,
       round(2.5, 0, 'HALF_EVEN')  AS bankers_rounding,
       round(2.5, 0, 'CEILING')    AS ceiling,
       round(2.5, 0, 'FLOOR')      AS floor_mode;

// Example 7: Rounding results for a report
MATCH (m:Movie)
RETURN m.title,
       round(m.runtime / 60.0, 1)  AS hours,
       floor(m.runtime / 60)       AS whole_hours,
       m.runtime % 60              AS minutes
ORDER BY m.runtime DESC
LIMIT 8;

// Example 8: Bucketing with integer division - the idiom for histograms
MATCH (m:Movie)
RETURN (m.released / 10) * 10 AS decade, count(*) AS films, collect(m.title)[0..2] AS sample
ORDER BY decade;

// ---------------------------------------------------------------------------
// Absolute value, exponentials, logarithms
// ---------------------------------------------------------------------------

// Example 9: abs, sqrt, exp, log, log10
RETURN abs(-42)      AS absolute,
       sqrt(16)      AS square_root,
       exp(1)        AS e,
       log(exp(1))   AS natural_log,
       log10(1000)   AS log_base_10,
       e()           AS euler,
       pi()          AS pi;

// Example 10: Log scaling for skewed distributions - revenue spans orders of
// magnitude, so a log axis compresses it into something comparable
MATCH (m:Movie)
RETURN m.title,
       m.revenue,
       round(log10(m.revenue), 2) AS log_revenue
ORDER BY m.revenue DESC
LIMIT 10;

// Example 11: Geometric mean via logs (arithmetic mean of logs, exponentiated)
MATCH (m:Movie)
RETURN round(avg(m.revenue)) AS arithmetic_mean,
       round(exp(avg(log(m.revenue)))) AS geometric_mean;

// Example 12: Powers
RETURN 2 ^ 10        AS power_operator,
       sqrt(2) ^ 2   AS roundtrip,
       10 ^ -2       AS negative_exponent;

// ---------------------------------------------------------------------------
// Trigonometry
// ---------------------------------------------------------------------------

// Example 13: All angles are in radians
RETURN sin(pi() / 2)   AS sine,
       cos(0)          AS cosine,
       tan(pi() / 4)   AS tangent,
       asin(1)         AS arcsine,
       acos(1)         AS arccosine,
       atan(1)         AS arctangent,
       atan2(1, 1)     AS two_arg_arctangent;

// Example 14: Degree conversion
RETURN degrees(pi())    AS pi_in_degrees,
       radians(180)     AS one_eighty_in_radians,
       round(degrees(atan2(1, 1)), 1) AS forty_five;

// Example 15: Cypher has cot(), but no hyperbolic functions - no sinh, cosh,
// or tanh. Build them from exp() when you need them.
RETURN round((exp(1) - exp(-1)) / 2, 6)                     AS hyperbolic_sine,
       round((exp(1) + exp(-1)) / 2, 6)                     AS hyperbolic_cosine,
       round((exp(2) - 1) / (exp(2) + 1), 6)                AS hyperbolic_tangent,
       round(cot(1), 6)                                     AS cotangent;

// Example 16: Haversine distance in kilometres between two lat/lon points.
// For real spatial work use point() and point.distance() - see
// 07-data-types/SpatialTypes.cypher - but this shows the trig functions.
WITH 51.5074 AS lat1, -0.1278 AS lon1,   // London
     40.7128 AS lat2, -74.0060 AS lon2,  // New York
     6371.0 AS earthRadiusKm
WITH earthRadiusKm,
     radians(lat2 - lat1) AS dLat,
     radians(lon2 - lon1) AS dLon,
     radians(lat1) AS rLat1,
     radians(lat2) AS rLat2
WITH earthRadiusKm,
     sin(dLat / 2) ^ 2 + cos(rLat1) * cos(rLat2) * sin(dLon / 2) ^ 2 AS a
RETURN round(earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a))) AS km_apart;

// ---------------------------------------------------------------------------
// Randomness
// ---------------------------------------------------------------------------

// Example 17: rand() returns a float in [0, 1)
RETURN rand() AS r1, rand() AS r2, toInteger(rand() * 100) AS random_0_to_99;

// Example 18: Random sampling. Note rand() is re-evaluated per row, so this
// is not stable across executions.
MATCH (m:Movie)
WITH m, rand() AS r
ORDER BY r
LIMIT 5
RETURN m.title AS sample;

// Example 19: Approximate sampling without a sort - cheaper on large graphs
MATCH (m:Movie)
WHERE rand() < 0.3
RETURN m.title AS roughly_thirty_percent;

// ---------------------------------------------------------------------------
// Aggregate statistics
// ---------------------------------------------------------------------------

// Example 20: The numeric aggregates, with both standard deviations
MATCH (m:Movie)
RETURN count(m)                    AS n,
       round(avg(m.runtime), 2)    AS mean,
       min(m.runtime)              AS minimum,
       max(m.runtime)              AS maximum,
       round(stDev(m.runtime), 2)  AS sample_stddev,
       round(stDevP(m.runtime), 2) AS population_stddev,
       percentileDisc(m.runtime, 0.5) AS median;

// Example 21: Z-scores - how many standard deviations from the mean
MATCH (m:Movie)
WITH avg(m.runtime) AS mean, stDevP(m.runtime) AS sd
MATCH (m:Movie)
RETURN m.title, m.runtime,
       round((m.runtime - mean) / sd, 2) AS z_score
ORDER BY abs((m.runtime - mean) / sd) DESC
LIMIT 8;

// Example 22: Outlier detection with the interquartile range
MATCH (m:Movie)
WITH percentileCont(m.revenue, 0.25) AS q1,
     percentileCont(m.revenue, 0.75) AS q3
WITH q1, q3, q3 - q1 AS iqr
MATCH (m:Movie)
WHERE m.revenue < q1 - 1.5 * iqr OR m.revenue > q3 + 1.5 * iqr
RETURN m.title, m.revenue, round(q1) AS q1, round(q3) AS q3
ORDER BY m.revenue DESC;

// Example 23: Correlation between two properties, computed by hand
MATCH (m:Movie)
WITH collect({x: 1.0 * m.budget, y: 1.0 * m.revenue}) AS pairs
WITH pairs, size(pairs) AS n,
     reduce(s = 0.0, p IN pairs | s + p.x) AS sumX,
     reduce(s = 0.0, p IN pairs | s + p.y) AS sumY,
     reduce(s = 0.0, p IN pairs | s + p.x * p.y) AS sumXY,
     reduce(s = 0.0, p IN pairs | s + p.x * p.x) AS sumX2,
     reduce(s = 0.0, p IN pairs | s + p.y * p.y) AS sumY2
RETURN round(
  (n * sumXY - sumX * sumY) /
  (sqrt(n * sumX2 - sumX * sumX) * sqrt(n * sumY2 - sumY * sumY)), 4
) AS budget_revenue_correlation;

// ---------------------------------------------------------------------------
// Practical numeric patterns
// ---------------------------------------------------------------------------

// Example 24: Safe division - guard the denominator
MATCH (m:Movie)
RETURN m.title,
       CASE WHEN coalesce(m.budget, 0) = 0
            THEN null
            ELSE round(1.0 * m.revenue / m.budget, 2)
       END AS revenue_multiple
ORDER BY revenue_multiple DESC
LIMIT 8;

// Example 25: Clamping to a range
UNWIND [-5, 3, 42, 150] AS value
RETURN value,
       CASE WHEN value < 0 THEN 0
            WHEN value > 100 THEN 100
            ELSE value
       END AS clamped_0_to_100;

// Example 26: Min-max normalization to [0, 1]
MATCH (m:Movie)
WITH min(m.revenue) AS lo, max(m.revenue) AS hi
MATCH (m:Movie)
RETURN m.title, m.revenue,
       round(1.0 * (m.revenue - lo) / (hi - lo), 4) AS normalized
ORDER BY normalized DESC
LIMIT 8;

// Example 27: Money as integer cents, formatted only at the edge
WITH 1999 AS priceInCents
RETURN priceInCents,
       priceInCents / 100 AS dollars,
       priceInCents % 100 AS cents,
       '$' + toString(priceInCents / 100) + '.' +
         apoc.text.lpad(toString(priceInCents % 100), 2, '0') AS formatted;

// ---------------------------------------------------------------------------
// Quick reference
// ---------------------------------------------------------------------------
//   abs, sign, round(x[, places[, mode]]), floor, ceil
//   sqrt, exp, log, log10, e(), pi()
//   sin, cos, tan, asin, acos, atan, atan2, cot
//   (no sinh/cosh/tanh - derive them from exp(), see Example 15)
//   degrees, radians
//   rand()
//   isNaN(x)
//   Operators: + - * / % ^
//   Aggregates: count, sum, avg, min, max, stDev, stDevP,
//               percentileDisc, percentileCont
