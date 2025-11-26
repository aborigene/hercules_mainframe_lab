#!/bin/bash
#------------------------------------------------------------------------------
# Initialize Datasets Directory
# Creates placeholder files for DASD volumes
#------------------------------------------------------------------------------

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DATASETS_DIR="$PROJECT_ROOT/datasets"

echo "=========================================="
echo "Initializing Datasets Directory"
echo "=========================================="
echo ""

# Create datasets directory if it doesn't exist
mkdir -p "$DATASETS_DIR"

# Create README
cat > "$DATASETS_DIR/README.md" << 'EOF'
# Datasets Directory

This directory contains DASD (Direct Access Storage Device) volumes used by the Hercules mainframe emulator.

## Volume Types

### System Volumes
- `mvsres.3350` - MVS system residence volume
- `mvs000.3350` - MVS system datasets

### Public Volumes
- `pub000.3350` - Public libraries
- `pub001.3350` - Additional public datasets

### Page Datasets
- `page00.3350` - Page dataset 0
- `page01.3350` - Page dataset 1

### Work Volumes
- `work00.3350` - Work volume 0
- `work01.3350` - Work volume 1

### CICS Volumes
- `cics00.3350` - CICS datasets and libraries

### Spool Volumes
- `spool0.3350` - JES2 spool volume 0
- `spool1.3350` - JES2 spool volume 1

### Tape Volumes
- `tape0.aws` - Tape volume 0
- `tape1.aws` - Tape volume 1

## Notes

- These volumes are created automatically when TK4- is initialized
- The `.3350` extension indicates IBM 3350 DASD format
- The `.aws` extension indicates AWSTAPE format
- Shadow files (`.*.shadow`) are created automatically for changed tracks

## Management

### Backup Volumes

```bash
tar czf datasets-backup-$(date +%Y%m%d).tar.gz datasets/*.3350 datasets/*.aws
```

### Restore Volumes

```bash
tar xzf datasets-backup-YYYYMMDD.tar.gz
```

### Check Volume Space

From MVS console or TSO:
```
D U,VOL=PUB000
```

## Initial Setup

On first run, the Docker container will:
1. Download TK4- (MVS 3.8j Turnkey System)
2. Extract pre-configured DASD volumes
3. Initialize JES2 spool
4. Set up CICS datasets

This may take several minutes on first startup.
EOF

echo "✓ Created datasets README"
echo ""
echo "Datasets directory initialized at:"
echo "  $DATASETS_DIR"
echo ""
echo "Note: Actual DASD volumes will be created when"
echo "the Docker container starts for the first time."
echo ""
