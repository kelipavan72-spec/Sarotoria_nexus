#!/usr/bin/env bash

# Exit on error
set -o errexit

echo "==> Preparing persistent directories on Render disk..."
mkdir -p /opt/render/project/src/data/uploads
mkdir -p /opt/render/project/src/data/uploads/logos
mkdir -p /opt/render/project/src/data/uploads/temp
mkdir -p /opt/render/project/src/data/qr

STATIC_DIR="app/static"

echo "==> Creating symbolic links to persistent storage..."
# Clean old static directory instances if they exist as physical directories
if [ -d "${STATIC_DIR}/uploads" ] && [ ! -L "${STATIC_DIR}/uploads" ]; then
    echo "Staging existing files in uploads to persistent storage..."
    cp -r ${STATIC_DIR}/uploads/* /opt/render/project/src/data/uploads/ 2>/dev/null || true
    rm -rf "${STATIC_DIR}/uploads"
fi

if [ -d "${STATIC_DIR}/qr" ] && [ ! -L "${STATIC_DIR}/qr" ]; then
    echo "Staging existing files in qr to persistent storage..."
    cp -r ${STATIC_DIR}/qr/* /opt/render/project/src/data/qr/ 2>/dev/null || true
    rm -rf "${STATIC_DIR}/qr"
fi

# Link to persistent storage
ln -sf /opt/render/project/src/data/uploads "${STATIC_DIR}/uploads"
ln -sf /opt/render/project/src/data/qr "${STATIC_DIR}/qr"

echo "==> Symlinks configured successfully:"
ls -la "${STATIC_DIR}"

echo "==> Starting Gunicorn Application Server..."
exec gunicorn --bind 0.0.0.0:$PORT run:app
