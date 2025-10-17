#!/bin/bash
# Start PostgreSQL database in Docker
# Usage: ./dev-db.sh

set -e

echo "🐘 Starting PostgreSQL database..."
cd docker && docker-compose up

# Note: Use 'docker-compose up -d' for detached mode
# To stop: docker-compose down
# To reset data: docker-compose down -v (WARNING: deletes all data)
