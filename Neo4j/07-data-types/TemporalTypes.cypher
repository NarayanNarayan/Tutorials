// Temporal Types
// DATE, TIME, LOCAL TIME, DATETIME, LOCAL DATETIME - construction, components,
// arithmetic, formatting, and time zones.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only except where noted.

// ---------------------------------------------------------------------------
// The five temporal types
// ---------------------------------------------------------------------------
//   DATE            2024-06-01                    a calendar day
//   TIME            14:30:00+01:00                time of day WITH a zone offset
//   LOCAL TIME      14:30:00                      time of day, no zone
//   DATETIME        2024-06-01T14:30:00+01:00     an instant, with a zone
//   LOCAL DATETIME  2024-06-01T14:30:00           wall-clock, no zone
//
// Pick DATETIME when the exact instant matters across zones; LOCAL DATETIME
// when "9am local, wherever that is" is the intent (an alarm, an opening time).

// Example 1: Current values
RETURN date()          AS today,
       time()          AS now_with_zone,
       localtime()     AS now_local,
       datetime()      AS instant,
       localdatetime() AS wall_clock,
       timestamp()     AS epoch_millis;

// Example 2: All the temporal functions agree within a transaction. Use the
// .transaction / .statement / .realtime variants to control that.
RETURN datetime.transaction() AS fixed_for_the_transaction,
       datetime.statement()   AS fixed_for_the_statement,
       datetime.realtime()    AS reread_from_the_clock;

// ---------------------------------------------------------------------------
// Construction
// ---------------------------------------------------------------------------

// Example 3: From an ISO-8601 string
RETURN date('2024-06-01')                       AS from_iso_date,
       datetime('2024-06-01T14:30:00Z')         AS utc,
       datetime('2024-06-01T14:30:00+02:00')    AS with_offset,
       datetime('2024-06-01T14:30:00[Europe/London]') AS with_named_zone,
       localdatetime('2024-06-01T14:30:00')     AS local,
       time('14:30:00Z')                        AS zoned_time,
       localtime('14:30:00')                    AS local_time;

// Example 4: From components
RETURN date({year: 2024, month: 6, day: 1}) AS from_map,
       datetime({year: 2024, month: 6, day: 1, hour: 14, minute: 30, second: 0,
                 timezone: 'Europe/London'}) AS full,
       datetime({year: 2024, month: 6, day: 1, timezone: '+05:30'}) AS offset_zone,
       localdatetime({year: 2024, month: 6, day: 1, hour: 9}) AS partial;

// Example 5: Week, quarter, and ordinal date forms
RETURN date({year: 2024, week: 23, dayOfWeek: 3}) AS iso_week_date,
       date({year: 2024, quarter: 2, dayOfQuarter: 45}) AS quarter_date,
       date({year: 2024, ordinalDay: 153}) AS ordinal_date;

// Example 6: From epoch values
RETURN datetime({epochSeconds: 1717252200}) AS from_seconds,
       datetime({epochMillis: 1717252200000}) AS from_millis;

// Example 7: Conversion between types - truncation and widening
WITH datetime('2024-06-01T14:30:45.123Z') AS dt
RETURN dt,
       date(dt)          AS just_the_date,
       time(dt)          AS just_the_time,
       localdatetime(dt) AS zone_dropped,
       localtime(dt)     AS local_time_only;

// Example 8: Truncation to a unit - the standard way to bucket by period
WITH datetime('2024-06-17T14:37:45.123Z') AS dt
RETURN datetime.truncate('year', dt)    AS year_start,
       datetime.truncate('quarter', dt) AS quarter_start,
       datetime.truncate('month', dt)   AS month_start,
       datetime.truncate('week', dt)    AS week_start,
       datetime.truncate('day', dt)     AS day_start,
       datetime.truncate('hour', dt)    AS hour_start,
       date.truncate('month', date(dt)) AS month_as_date;

// Example 9: Truncate with an override - "start of month, but at 09:00"
RETURN datetime.truncate('month', datetime('2024-06-17T14:37:45Z'), {hour: 9}) AS nine_am_on_the_first;

// ---------------------------------------------------------------------------
// Components
// ---------------------------------------------------------------------------

// Example 10: Every accessor on a datetime
WITH datetime('2024-06-17T14:37:45.123456789+02:00') AS dt
RETURN dt.year, dt.quarter, dt.month, dt.week, dt.day,
       dt.dayOfWeek, dt.dayOfQuarter, dt.ordinalDay,
       dt.hour, dt.minute, dt.second,
       dt.millisecond, dt.microsecond, dt.nanosecond,
       dt.timezone, dt.offset, dt.offsetSeconds,
       dt.epochSeconds, dt.epochMillis;

// Example 11: Components on the sample data
MATCH (u:User)
RETURN u.name,
       u.joined AS joined,
       u.joined.year    AS year,
       u.joined.month   AS month,
       u.joined.quarter AS quarter,
       u.joined.dayOfWeek AS day_of_week
ORDER BY u.joined;

// Example 12: Grouping by a truncated period
MATCH (u:User)-[r:RATED]->(:Movie)
RETURN datetime.truncate('month', r.at) AS month, count(*) AS ratings
ORDER BY month;

// ---------------------------------------------------------------------------
// Arithmetic
// ---------------------------------------------------------------------------

// Example 13: Add and subtract a duration
WITH date('2024-06-01') AS d
RETURN d,
       d + duration({days: 30})   AS plus_30_days,
       d - duration({months: 1})  AS minus_1_month,
       d + duration({years: 1, months: 2, days: 3}) AS compound;

// Example 14: The difference between two temporals is a DURATION
WITH date('2024-01-01') AS start, date('2024-06-17') AS finish
RETURN duration.between(start, finish)   AS mixed_units,
       duration.inDays(start, finish)    AS whole_days,
       duration.inMonths(start, finish)  AS whole_months,
       duration.inSeconds(datetime('2024-01-01T00:00:00Z'),
                          datetime('2024-06-17T12:00:00Z')) AS seconds;

// Example 15: Age in years
MATCH (p:Person)
WHERE p.born IS NOT NULL
RETURN p.name, p.born,
       date().year - p.born AS approximate_age
ORDER BY approximate_age DESC
LIMIT 8;

// Example 16: Elapsed time on the sample ratings
MATCH (u:User)-[r:RATED]->(m:Movie)
RETURN u.name, m.title, r.at,
       duration.inDays(r.at, datetime()).days AS days_ago
ORDER BY days_ago
LIMIT 8;

// Example 17: Month-end arithmetic clamps rather than overflowing
RETURN date('2024-01-31') + duration({months: 1}) AS jan31_plus_month,   // 2024-02-29
       date('2024-03-31') - duration({months: 1}) AS mar31_minus_month;  // 2024-02-29

// Example 18: Leap years handled correctly
RETURN date('2024-02-29') AS valid_leap_day,
       date('2024-02-29') + duration({years: 1}) AS next_year;   // 2025-02-28

// ---------------------------------------------------------------------------
// Comparison and ranges
// ---------------------------------------------------------------------------

// Example 19: Temporals compare naturally and sort correctly
MATCH (u:User)
WHERE u.joined >= date('2022-01-01') AND u.joined < date('2023-01-01')
RETURN u.name, u.joined
ORDER BY u.joined;

// Example 20: A rolling window relative to today
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.at >= datetime() - duration({days: 900})
RETURN u.name, m.title, r.at
ORDER BY r.at DESC
LIMIT 8;

// Example 21: A range query that an index can serve. Note the half-open form -
// `>= start AND < end` avoids boundary bugs at midnight.
MATCH (u:User)
WHERE date('2022-01-01') <= u.joined < date('2023-01-01')
RETURN u.name, u.joined ORDER BY u.joined;

// ---------------------------------------------------------------------------
// Time zones
// ---------------------------------------------------------------------------

// Example 22: The same instant in different zones
WITH datetime('2024-06-01T12:00:00Z') AS utc
RETURN utc,
       datetime({datetime: utc, timezone: 'America/New_York'}) AS new_york,
       datetime({datetime: utc, timezone: 'Asia/Tokyo'})       AS tokyo,
       datetime({datetime: utc, timezone: 'Europe/London'})    AS london;

// All four are the SAME instant - only the presentation differs. Compare
// epochMillis to confirm:
WITH datetime('2024-06-01T12:00:00Z') AS utc
RETURN utc.epochMillis AS utc_millis,
       datetime({datetime: utc, timezone: 'Asia/Tokyo'}).epochMillis AS tokyo_millis;

// Example 23: Daylight saving. Named zones handle it; fixed offsets do not.
RETURN datetime('2024-01-15T12:00:00[Europe/London]').offset AS winter_offset,
       datetime('2024-07-15T12:00:00[Europe/London]').offset AS summer_offset;

// Example 24: LOCAL DATETIME has no zone, so it is the same wall clock
// everywhere - which is exactly right for "the shop opens at 09:00" and
// exactly wrong for "the deploy started at 09:00".
RETURN localdatetime('2024-06-01T09:00:00') AS wall_clock,
       datetime('2024-06-01T09:00:00Z')     AS actual_instant;

// Example 25: Zone identifiers are the IANA names from java.time.ZoneId
// ('Europe/London', 'America/New_York', 'UTC', ...). A bad name is an error,
// so validate zone input before storing it.
UNWIND ['UTC', 'Europe/London', 'Asia/Tokyo', 'America/Sao_Paulo'] AS zone
RETURN zone, datetime({year: 2024, month: 6, day: 1, timezone: zone}) AS midnight_there;

// ---------------------------------------------------------------------------
// Formatting and parsing
// ---------------------------------------------------------------------------

// Example 26: toString gives ISO-8601
MATCH (u:User)
RETURN u.name, toString(u.joined) AS iso_string
ORDER BY u.name
LIMIT 5;

// Example 27: Custom formats with APOC
WITH datetime('2024-06-17T14:37:45Z') AS dt
RETURN apoc.temporal.format(dt, 'yyyy-MM-dd')            AS date_only,
       apoc.temporal.format(dt, 'dd/MM/yyyy HH:mm')      AS european,
       apoc.temporal.format(dt, 'EEEE, d MMMM yyyy')     AS long_form,
       apoc.temporal.format(dt, 'iso_date_time')         AS named_format;

// Example 28: Parse a non-ISO string
RETURN apoc.date.parse('17/06/2024', 'ms', 'dd/MM/yyyy') AS epoch_millis,
       datetime({epochMillis: apoc.date.parse('17/06/2024', 'ms', 'dd/MM/yyyy')}) AS parsed;

// Example 29: Build a datetime from separate string fields - the shape most
// CSV imports need
WITH '2024-06-17' AS dateStr, '14:37' AS timeStr
RETURN datetime(dateStr + 'T' + timeStr + ':00Z') AS combined;

// ---------------------------------------------------------------------------
// Indexing temporal properties
// ---------------------------------------------------------------------------
// Temporal values are ordered, so a range index serves both equality and
// range predicates on them.

// Example 30: Index a date property and confirm the seek
CREATE INDEX user_joined_idx IF NOT EXISTS FOR (u:User) ON (u.joined);
CALL db.awaitIndexes(30);

EXPLAIN MATCH (u:User) WHERE u.joined > date('2022-06-01') RETURN u.name;

DROP INDEX user_joined_idx IF EXISTS;

// Example 31: A function call on the indexed property defeats the index.
// Compare - the second must scan.
EXPLAIN MATCH (u:User) WHERE u.joined >= date('2023-01-01') RETURN u.name;
EXPLAIN MATCH (u:User) WHERE u.joined.year = 2023 RETURN u.name;

// If you filter by year often, store the year as its own indexed property, or
// rewrite as a half-open range - which is both correct and index-friendly.

// ---------------------------------------------------------------------------
// Choosing a temporal type
// ---------------------------------------------------------------------------
//   A birthday, a due date              DATE
//   An audit timestamp, an event        DATETIME (store UTC)
//   Opening hours, an alarm             LOCAL TIME / LOCAL DATETIME
//   A recurring wall-clock time         LOCAL DATETIME
//   An elapsed period                   DURATION
//
// Store DATETIME in UTC and convert for display. Storing local times and
// hoping to reconstruct the zone later never works.
