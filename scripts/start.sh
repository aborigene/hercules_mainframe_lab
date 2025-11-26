#!/bin/bash
#------------------------------------------------------------------------------
# Start Hercules Mainframe Environment
#------------------------------------------------------------------------------

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=========================================="
echo "Starting Hercules Mainframe Environment"
echo "=========================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Error: Docker is not running"
    echo "Please start Docker Desktop and try again"
    exit 1
fi

echo "✓ Docker is running"
echo ""

# Change to docker directory
cd "$PROJECT_ROOT/docker"

# Check if containers already exist
if docker-compose ps | grep -q "hercules_mvs"; then
    echo "⚠️  Container already exists"
    echo "Stopping existing container..."
    docker-compose down
fi

# Create necessary directories
echo "Creating required directories..."
mkdir -p "$PROJECT_ROOT/datasets"
mkdir -p "$PROJECT_ROOT/logs"
mkdir -p "$PROJECT_ROOT/spool"

# Build and start
echo ""
echo "Building Docker image (this may take several minutes on first run)..."
docker-compose build

echo ""
echo "Starting containers..."
docker-compose up -d

echo ""
echo "Waiting for services to initialize..."
sleep 10

# Check status
if docker-compose ps | grep -q "Up"; then
    echo ""
    echo "=========================================="
    echo "✓ Hercules Mainframe Environment Started"
    echo "=========================================="
    echo ""
    echo "Access Points:"
    echo "  TN3270 Terminal:  localhost:3270"
    echo "  HTTP Console:     http://localhost:8038"
    echo "  Web Terminal:     http://localhost:8080"
    echo "  FTP:              localhost:2121"
    echo ""
    echo "Default Credentials:"
    echo "  TSO User:  HERC01"
    echo "  Password:  CUL8TR"
    echo ""
    echo "To view logs:  docker-compose logs -f"
    echo "To stop:       $SCRIPT_DIR/stop.sh"
    echo ""
else
    echo ""
    echo "❌ Error: Failed to start containers"
    echo "Check logs with: docker-compose logs"
    exit 1
fi
