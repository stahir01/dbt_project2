FROM python:3.12-slim

WORKDIR /usr/src/dbt/dbt_project

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

RUN apt-get update \
    && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

COPY . .

CMD ["sh", "-c", "dbt deps && exec dbt build --profiles-dir ."]