#!/bin/sh

echo "⏳ Waiting for MinIO to be ready..."

# Wait for MinIO to be ready (it will return HTTP code 403 or 200)
until wget -q --spider --no-check-certificates https://minio.local:9000/minio/health/ready; do
  sleep 1
done

echo "MinIO is ready. Configuring..."

# Configure mc
mc alias set gp_minio https://minio.local:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"

# Create MinIO user for application (if not exists)
mc admin user info gp_minio "$MINIO_ACCESS_KEY" > /dev/null 2>&1
if [ $? -ne 0 ]; then
  echo "➕ Creating MinIO user..."
  mc admin user add gp_minio "$MINIO_ACCESS_KEY" "$MINIO_SECRET_KEY"
  mc admin policy attach gp_minio readwrite --user "$MINIO_ACCESS_KEY"
else
  echo "ℹ️ MinIO user already exists."
fi
