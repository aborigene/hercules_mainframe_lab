#!/bin/bash
#------------------------------------------------------------------------------
# Stop Hercules Mainframe Environment
#------------------------------------------------------------------------------

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=========================================="
echo "Stopping Hercules Mainframe Environment"
echo "=========================================="
echo ""

# Change to docker directory
cd "$PROJECT_ROOT/docker"

# Stop containers
echo "Stopping containers..."
docker-compose down

echo ""
echo "✓ Environment stopped"
echo ""
