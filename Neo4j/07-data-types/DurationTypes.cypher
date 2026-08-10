// Duration
// A period of time, stored as three independent components: months, days, and
// seconds. The separation is what makes calendar arithmetic correct.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Why three components
// ---------------------------------------------------------------------------
// A duration is NOT a single number of seconds. It holds:
//   months   - because months have different lengths
//   days     - because days have different lengths across DST boundaries
//   seconds  - exact, with nanosecond precision
//
// This is why `date + duration({months: 1})` lands on the right calendar day
// rather than adding a fixed 30 days.

// Example 1: Construction from components
RETURN duration({days: 30})                              AS thirty_days,
       duration({years: 1, months: 6})                   AS eighteen_months,
       duration({hours: 2, minutes: 30})                 AS two_and_a_half_hours,
       duration({weeks: 2})                              AS fortnight,
       duration({seconds: 90, milliseconds: 500})        AS ninety_and_a_half_seconds,
       duration({years: 1, months: 2, days: 3, hours: 4, minutes: 5, seconds: 6}) AS compound;

// Example 2: Construction from an ISO-8601 duration string.
// P = period, T separates the time part.
RETURN duration('P30D')          AS thirty_days,
       duration('P1Y6M')         AS eighteen_months,
       duration('PT2H30M')       AS two_and_a_half_hours,
       duration('P1Y2M3DT4H5M6S') AS compound,
       duration('PT0.5S')        AS half_a_second;

// Example 3: Components of a duration
WITH duration('P1Y2M3DT4H5M6.789S') AS d
RETURN d,
       d.years, d.months, d.monthsOfYear,
       d.days,
       d.hours, d.minutesOfHour, d.secondsOfMinute,
       d.milliseconds, d.nanosecondsOfSecond;

// Example 4: The normalized totals. Note months are never converted to days
// and days are never converted to seconds - the components stay separate.
WITH duration('P1Y2M3DT4H5M6S') AS d
RETURN d.months  AS total_months,   // 14
       d.days    AS total_days,     //  3 - NOT 14 months' worth of days
       d.seconds AS total_seconds;  // the time part only

// ---------------------------------------------------------------------------
// duration.between and friends
// ---------------------------------------------------------------------------

// Example 5: duration.between gives a mixed-unit result
WITH date('2023-01-15') AS start, date('2024-06-17') AS finish
RETURN duration.between(start, finish) AS mixed;

// Example 6: The single-unit variants truncate to whole units
WITH date('2023-01-15') AS start, date('2024-06-17') AS finish
RETURN duration.inMonths(start, finish) AS whole_months,
       duration.inDays(start, finish)   AS whole_days,
       duration.inSeconds(datetime('2023-01-15T00:00:00Z'),
                          datetime('2024-06-17T12:30:00Z')) AS exact_seconds;

// Example 7: Extract a plain number rather than a duration
WITH date('2023-01-15') AS start, date('2024-06-17') AS finish
RETURN duration.inDays(start, finish).days     AS days_as_integer,
       duration.inMonths(start, finish).months AS months_as_integer;

// Example 8: Negative durations when the arguments are the other way round
RETURN duration.inDays(date('2024-06-17'), date('2024-01-15')).days AS negative_days;

// ---------------------------------------------------------------------------
// Arithmetic with durations
// ---------------------------------------------------------------------------

// Example 9: Add and subtract from a temporal
WITH datetime('2024-06-01T12:00:00Z') AS dt
RETURN dt + duration({days: 45})     AS plus_45_days,
       dt - duration({months: 3})    AS minus_3_months,
       dt + duration({hours: 36})    AS plus_36_hours;

// Example 10: Durations add and subtract with each other
RETURN duration({days: 10}) + duration({days: 5})  AS sum,
       duration({days: 10}) - duration({days: 3})  AS difference,
       duration({months: 1}) + duration({days: 15}) AS mixed_components;

// Example 11: Multiply and divide by a number
RETURN duration({days: 7}) * 4      AS four_weeks,
       duration({hours: 24}) / 3    AS eight_hours,
       duration({months: 12}) * 2   AS two_years;

// Example 12: Calendar-correct addition. Adding one month to 31 January lands
// on the last day of February, not on 3 March.
UNWIND [date('2024-01-31'), date('2024-03-31'), date('2024-05-31')] AS d
RETURN d, d + duration({months: 1}) AS plus_one_month;

// Example 13: Contrast with a fixed 30-day addition
UNWIND [date('2024-01-31'), date('2024-03-31')] AS d
RETURN d,
       d + duration({months: 1}) AS calendar_month,
       d + duration({days: 30})  AS fixed_thirty_days;

// Example 14: DST. Adding 1 day crosses the boundary as a calendar day;
// adding 24 hours adds exactly 24 hours of elapsed time. In a DST-observing
// zone those differ by an hour.
WITH datetime('2024-03-30T12:00:00[Europe/London]') AS beforeDst
RETURN beforeDst,
       beforeDst + duration({days: 1})  AS plus_one_day,
       beforeDst + duration({hours: 24}) AS plus_24_hours;

// ---------------------------------------------------------------------------
// Comparison
// ---------------------------------------------------------------------------

// Example 15: Durations with different components cannot always be compared
// meaningfully - is one month longer than 30 days? Cypher compares using an
// average month length, so treat such comparisons with suspicion.
RETURN duration({days: 30}) < duration({months: 1})  AS thirty_days_vs_month,
       duration({days: 1})  < duration({hours: 25})  AS day_vs_25_hours,
       duration({days: 7})  = duration({weeks: 1})   AS week_equivalence;

// Example 16: Compare unambiguously by converting to a single unit first
WITH date('2024-01-01') AS anchor
RETURN duration.inDays(anchor, anchor + duration({months: 1})).days AS month_in_days,
       duration.inDays(anchor, anchor + duration({days: 30})).days  AS thirty_in_days;

// ---------------------------------------------------------------------------
// Durations as properties
// ---------------------------------------------------------------------------

// Example 17: A duration is a storable property type
MATCH (m:Movie)
RETURN m.title,
       duration({minutes: m.runtime}) AS runtime_duration,
       duration({minutes: m.runtime}).hours AS hours,
       duration({minutes: m.runtime}).minutesOfHour AS minutes
ORDER BY m.runtime DESC
LIMIT 8;

// Example 18: Sum durations - do it via a numeric column, because sum() does
// not accept a duration
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g, sum(m.runtime) AS totalMinutes
RETURN g.name AS genre,
       totalMinutes,
       duration({minutes: totalMinutes}) AS total_watch_time
ORDER BY totalMinutes DESC;

// Example 19: Durations sort by their normalized length
UNWIND [duration({days: 1}), duration({hours: 5}), duration({months: 1}),
        duration({minutes: 90})] AS d
RETURN d ORDER BY d;

// ---------------------------------------------------------------------------
// Formatting
// ---------------------------------------------------------------------------

// Example 20: toString gives the ISO-8601 form
RETURN toString(duration({days: 45, hours: 6})) AS iso,
       toString(duration({months: 14}))         AS months_iso;

// Example 21: Human-readable output with APOC
WITH duration({days: 400, hours: 5, minutes: 30}) AS d
RETURN apoc.temporal.formatDuration(d, "d'd' H'h' m'm'") AS custom,
       apoc.temporal.formatDuration(d, "HH:mm:ss")       AS clock_style,
       d.days AS days_component;

// Example 22: A hand-rolled "time ago" formatter
MATCH (u:User)-[r:RATED]->(m:Movie)
WITH u, m, duration.inDays(r.at, datetime()).days AS days
RETURN u.name, m.title,
       CASE
         WHEN days < 1   THEN 'today'
         WHEN days < 7   THEN toString(days) + ' days ago'
         WHEN days < 31  THEN toString(days / 7) + ' weeks ago'
         WHEN days < 365 THEN toString(days / 31) + ' months ago'
         ELSE toString(days / 365) + ' years ago'
       END AS time_ago
ORDER BY days
LIMIT 8;

// ---------------------------------------------------------------------------
// Practical patterns
// ---------------------------------------------------------------------------

// Example 23: Bucket events into time windows
MATCH (u:User)-[r:RATED]->(:Movie)
WITH r, duration.inDays(datetime('2024-01-01T00:00:00Z'), r.at).days AS dayOffset
RETURN dayOffset / 30 AS month_bucket, count(*) AS ratings
ORDER BY month_bucket;

// Example 24: Expiry / TTL logic
MATCH (u:User)
WITH u, u.joined + duration({years: 2}) AS expiresOn
RETURN u.name, u.joined, expiresOn,
       expiresOn < date() AS expired
ORDER BY expiresOn;

// Example 25: Generate a series of periods
UNWIND range(0, 11) AS i
WITH date('2024-01-01') + duration({months: i}) AS monthStart
RETURN monthStart,
       monthStart + duration({months: 1}) - duration({days: 1}) AS monthEnd;

// Example 26: Overlap between two intervals
WITH date('2024-03-01') AS aStart, date('2024-06-30') AS aEnd,
     date('2024-05-15') AS bStart, date('2024-08-31') AS bEnd
RETURN aStart < bEnd AND bStart < aEnd AS overlaps,
       CASE WHEN aStart < bEnd AND bStart < aEnd
            THEN duration.inDays(
                   CASE WHEN aStart > bStart THEN aStart ELSE bStart END,
                   CASE WHEN aEnd   < bEnd   THEN aEnd   ELSE bEnd   END).days
       END AS overlap_days;

// ---------------------------------------------------------------------------
// Quick reference
// ---------------------------------------------------------------------------
//   duration({years, quarters, months, weeks, days,
//             hours, minutes, seconds, milliseconds, microseconds, nanoseconds})
//   duration('P1Y2M3DT4H5M6S')
//   duration.between(a, b)      mixed units
//   duration.inMonths(a, b)     whole months
//   duration.inDays(a, b)       whole days
//   duration.inSeconds(a, b)    exact seconds
//   d.years .months .days .hours .minutes .seconds  and the ...OfX variants
//   temporal + duration, temporal - duration
//   duration + duration, duration * number, duration / number
