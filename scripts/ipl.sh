#!/bin/bash
#------------------------------------------------------------------------------
# IPL (Initial Program Load) - Boot the Mainframe
#------------------------------------------------------------------------------

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=========================================="
echo "Performing IPL (Initial Program Load)"
echo "=========================================="
echo ""

# Execute IPL command in Hercules
docker exec -it hercules_mvs bash -c "
    echo 'ipl 148' | nc localhost 8038
"

echo ""
echo "✓ IPL initiated"
echo "Monitor progress in HTTP console: http://localhost:8038"
echo ""
