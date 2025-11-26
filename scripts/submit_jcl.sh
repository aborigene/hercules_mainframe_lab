#!/bin/bash
#------------------------------------------------------------------------------
# Submit JCL Job to JES2
#------------------------------------------------------------------------------

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <jcl-file>"
    echo "Example: $0 ../jcl/HELLO.jcl"
    exit 1
fi

JCL_FILE="$1"

if [ ! -f "$JCL_FILE" ]; then
    echo "Error: JCL file not found: $JCL_FILE"
    exit 1
fi

echo "=========================================="
echo "Submitting JCL Job: $(basename $JCL_FILE)"
echo "=========================================="
echo ""

# Copy JCL to container and submit
docker cp "$JCL_FILE" hercules_mvs:/tmp/job.jcl

docker exec -it hercules_mvs bash -c "
    # Submit via internal reader
    cat /tmp/job.jcl > /dev/tcp/localhost/3505
"

echo ""
echo "✓ Job submitted to JES2"
echo "Check job status via TSO or console"
echo ""
