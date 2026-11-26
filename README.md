# dbt with Docker and Snowflake

This repository contains a dbt project that connects to Snowflake using the `dbt-snowflake` adapter. Docker Compose builds the project, runs dbt, generates dbt documentation, and serves the docs locally.

## Architecture

```text
Upstream ingestion (outside this repo)
                |
                v
       Snowflake RAW database
  COMMERCE / BILLING / CRM / CATALOG / FULFILLMENT
                |
                v
      TRANSFORMATION database
       staging views and
       intermediate tables
                |
                v
          MART database
      finance / marketing / operation
```

The upstream loading of source data into `RAW` is not implemented here. dbt reads those existing tables, transforms them, and builds models in `TRANSFORMATION` and `MART`. The current `models/sources.yml` contains the RAW layer.


## 1. Create Snowflake Account

The dbt profile in this repository expects a service user named `DBT_SERVICE`, role `DBT_DEV`, warehouse `DEV_WH`, and databases `RAW`, `TRANSFORMATION`, and `MART`. Run the administrative SQL as an appropriately privileged Snowflake user. Adapt names to your organization's naming standards.

```sql
USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS DBT_DEV;

CREATE WAREHOUSE IF NOT EXISTS DEV_WH
  WAREHOUSE_SIZE = 'X-SMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;

CREATE DATABASE IF NOT EXISTS RAW;
CREATE DATABASE IF NOT EXISTS TRANSFORMATION;
CREATE DATABASE IF NOT EXISTS MART;

CREATE SCHEMA IF NOT EXISTS RAW.COMMERCE;
CREATE SCHEMA IF NOT EXISTS RAW.BILLING;
CREATE SCHEMA IF NOT EXISTS RAW.CRM;
CREATE SCHEMA IF NOT EXISTS RAW.CATALOG;
CREATE SCHEMA IF NOT EXISTS RAW.FULFILLMENT;

CREATE SCHEMA IF NOT EXISTS TRANSFORMATION.STAGING;
CREATE SCHEMA IF NOT EXISTS TRANSFORMATION.INTERMEDIATE;
CREATE SCHEMA IF NOT EXISTS MART.FINANCE;
CREATE SCHEMA IF NOT EXISTS MART.MARKETING;
CREATE SCHEMA IF NOT EXISTS MART.OPERATION;

GRANT USAGE ON WAREHOUSE DEV_WH TO ROLE DBT_DEV;
GRANT USAGE ON DATABASE RAW TO ROLE DBT_DEV;
GRANT USAGE ON DATABASE TRANSFORMATION TO ROLE DBT_DEV;
GRANT USAGE ON DATABASE MART TO ROLE DBT_DEV;
```

Grant the role read access to the raw source schemas and write access to the model output schemas. Apply the raw grants to each of `COMMERCE`, `BILLING`, `CRM`, `CATALOG`, and `FULFILLMENT`:

```sql
GRANT USAGE ON SCHEMA RAW.COMMERCE TO ROLE DBT_DEV;
GRANT SELECT ON ALL TABLES IN SCHEMA RAW.COMMERCE TO ROLE DBT_DEV;
GRANT SELECT ON FUTURE TABLES IN SCHEMA RAW.COMMERCE TO ROLE DBT_DEV;

GRANT USAGE, CREATE TABLE, CREATE VIEW
  ON SCHEMA TRANSFORMATION.STAGING TO ROLE DBT_DEV;
GRANT USAGE, CREATE TABLE, CREATE VIEW
  ON SCHEMA TRANSFORMATION.INTERMEDIATE TO ROLE DBT_DEV;
GRANT USAGE, CREATE TABLE, CREATE VIEW
  ON SCHEMA MART.FINANCE TO ROLE DBT_DEV;
GRANT USAGE, CREATE TABLE, CREATE VIEW
  ON SCHEMA MART.MARKETING TO ROLE DBT_DEV;
GRANT USAGE, CREATE TABLE, CREATE VIEW
  ON SCHEMA MART.OPERATION TO ROLE DBT_DEV;
```

Create the service user and grant it the dbt role:

```sql
CREATE USER IF NOT EXISTS DBT_SERVICE
  TYPE = SERVICE
  DEFAULT_ROLE = DBT_DEV
  DEFAULT_WAREHOUSE = DEV_WH;

GRANT ROLE DBT_DEV TO USER DBT_SERVICE;
```

## 2. Configure Snowflake authentication and account

For Snowflake key-pair authentication, [watch this video](https://www.youtube.com/watch?v=FAOZslriRPs). Then create a `.env` file in the repository root and add your Snowflake account identifier:

```dotenv
SNOWFLAKE_ACCOUNT=your_snowflake_account_identifier
```

## 3. Build and run the container

Build the image:

```sh
docker compose build dbt
```

Check the Snowflake connection. All checks should pass:

```sh
docker compose run --rm --no-deps --entrypoint dbt dbt \
  debug --profiles-dir /workspace --target dev
```

Start the service:

```sh
docker compose up -d dbt
```

Open a shell inside the running container (`dbt` is the Compose service name):

```sh
docker compose exec dbt sh
```

Inside the container, check the connection:

```sh
dbt debug --target dev
```

Stop the service:

```sh
docker compose down
```

## Next step: GitHub Actions and CI/CD

- Create separate `dev` and `prod` environments with different Snowflake roles and service users.
- Add a GitHub Actions CI/CD pipeline to check pull requests and build production after approved changes are merged.
