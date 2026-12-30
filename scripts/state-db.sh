set -e
if docker inspect tf-state-db >/dev/null 2>&1; then
  docker start tf-state-db >/dev/null
else
  docker run -d --name tf-state-db --restart unless-stopped \
    -p 127.0.0.1:5433:5432 \
    -e POSTGRES_USER=terraform \
    -e POSTGRES_PASSWORD="$TF_STATE_PASSWORD" \
    -e POSTGRES_DB=terraform_state \
    -v tf-state-data:/var/lib/postgresql/data \
    postgres:17-alpine
fi
until docker exec tf-state-db pg_isready -h 127.0.0.1 -U terraform; do sleep 2; done
