#!/bin/bash
#------------------------------------------------------------------------------
# View Mainframe Logs
#------------------------------------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=========================================="
echo "Hercules Mainframe Logs"
echo "=========================================="
echo ""
echo "Press Ctrl+C to exit"
echo ""

cd "$PROJECT_ROOT/docker"
docker-compose logs -f
