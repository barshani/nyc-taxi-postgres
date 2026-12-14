# NYC taxi data: quality notes (January 2021 file)

Loaded with `ingest.py` into Postgres (Docker): 1,369,765 rows, in chunks of
100,000. The load is idempotent: the first write uses `replace`.

## Problems found

- **Impossible distances.** The largest `trip_distance` is 263,163 miles, in a
  29-minute trip with a $38.78 fare. Distance disagreed with duration and fare,
  so I treated distance as the wrong column. 55 trips are over 100 miles.
- **Dates outside the month.** Pickup times run from 2008-12-31 to 2021-02-22,
  although the file is January 2021.
- **Zero distances.** 19,952 trips have `trip_distance = 0`.
- **Missing passenger counts.** 26,726 trips have 0 passengers with normal
  fares (not entered), and 98,352 trips (7%) have no value, with an average
  fare of $31.03, almost double the rest.

## Rules used to clean (Q2)

pickup in January 2021, distance > 0, duration > 0, speed < 80 mph,
fare > $1 per mile.

## Result

Longest plausible trip: 20 January 2021, 427.7 miles in about 8.4 hours
(about 51 mph), fare $2,292.40. Without the rules the answer would be
263,163 miles, which is impossible. A reported number needs its rules.
