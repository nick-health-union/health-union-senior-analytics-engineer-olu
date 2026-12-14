FROM python:3.10-slim

RUN mkdir /app
COPY . /app
WORKDIR /app
EXPOSE 8080
ENV DBT_PROFILES_DIR=/app
RUN mkdir -p /.dbt && cp ./profiles.yml /.dbt/ && \
apt-get update && \
apt-get install -y --no-install-recommends git nano vim && \
rm -rf /var/lib/apt/lists/* && \
pip3 install --no-cache-dir -r requirements.txt && \
echo 'alias docs="dbt docs generate && dbt docs serve"' | tee -a /root/.bashrc && \
echo 'redgreen() { dbt run --select "$1" $2 && dbt test --select "$1"; }' | tee -a /root/.bashrc
