# nyc-taxi-postgres

Loads the NYC yellow taxi trips for January 2021 (1,369,765 rows) into Postgres
running in Docker, using Python and pandas.

## How it works

- Postgres runs in a Docker container, with a named volume so the data survives
  after the container is removed.
- `ingest.py` reads the CSV in chunks of 100,000 rows (so memory stays small),
  fixes the column types, and writes the chunks to the table `yellow_taxi_data`.
- The first write uses `replace`, so running the script again gives the same
  result and never doubles the rows (idempotent).

## How to run it

```
docker run -d --name pg-test \
  -e POSTGRES_USER=root -e POSTGRES_PASSWORD=root -e POSTGRES_DB=ny_taxi \
  -v ny_taxi_postgres_data:/var/lib/postgresql/data \
  -p 5432:5432 postgres:17

python3 -m venv .venv && source .venv/bin/activate
pip install pandas sqlalchemy "psycopg[binary]"
python ingest.py
```

## Queries and data quality

- `queries.sql`: three questions answered in SQL.
- `data_quality_notes.md`: problems found in the data (impossible distances,
  dates outside January, missing passenger counts) and the rules used to clean.