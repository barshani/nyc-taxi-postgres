# nyc-taxi-postgres

Loads the NYC yellow taxi trips for January 2021 (1,369,765 rows) into Postgres
running in Docker, using Python and pandas.

## How it works

- Postgres and pgAdmin run in Docker containers, defined in `docker-compose.yaml`
  and started with `docker compose up -d`. A named volume keeps the data after the
  containers are removed.
- `ingest.py` reads the CSV in chunks of 100,000 rows (so memory stays small),
  fixes the column types, and writes the chunks to the table `yellow_taxi_data`.
- The first write uses `replace`, so running the script again gives the same
  result and never doubles the rows (idempotent).

## How to run it

```
docker compose up -d

python3 -m venv .venv && source .venv/bin/activate
pip install pandas sqlalchemy "psycopg[binary]"
python ingest.py
```

`docker compose up -d` starts two services from `docker-compose.yaml`:

- `pgdatabase`: Postgres 17 on port 5432, with a named volume so the data survives restarts.
- `pgadmin`: a web interface at http://localhost:8085 (login `admin@admin.com` / `root`).
  To connect it to the database, register a server with host `pgdatabase`
  (the service name), port `5432`, user `root`, password `root`, database `ny_taxi`.

To stop everything: `docker compose down` (the data stays in the volume).

## Queries and data quality

- `queries.sql`: three questions answered in SQL.
- `data_quality_notes.md`: problems found in the data (impossible distances,
  dates outside January, missing passenger counts) and the rules used to clean.