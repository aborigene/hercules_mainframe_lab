# Project Structure

Complete overview of the Hercules Mainframe Lab environment.

## Directory Tree

```
hercules_mainframe_lab/
├── README.md                       # Main documentation
├── QUICKSTART.md                   # Quick start guide
├── .gitignore                      # Git ignore patterns
│
├── docker/                         # Docker configuration
│   ├── Dockerfile                  # Container image definition
│   └── docker-compose.yml          # Multi-container orchestration
│
├── config/                         # System configuration files
│   ├── hercules.cnf                # Hercules emulator config
│   ├── cics.conf                   # CICS SIT parameters
│   └── mq.conf                     # IBM MQ configuration
│
├── datasets/                       # DASD volumes (created at runtime)
│   ├── README.md                   # Dataset documentation
│   ├── *.3350                      # DASD volumes (auto-generated)
│   └── *.aws                       # Tape volumes (auto-generated)
│
├── jcl/                           # Job Control Language scripts
│   ├── HELLO.jcl                   # Simple hello world job
│   ├── COMPILE.jcl                 # COBOL compilation job
│   ├── STARTCIC.jcl                # CICS startup job
│   └── BATCHJOB.jcl                # Multi-step batch job
│
├── cobol/                         # COBOL source programs
│   ├── HELLO.cbl                   # Simple CICS program
│   ├── TESTTRN.cbl                 # Test transaction program
│   └── MQSEND.cbl                  # MQ message sender
│
├── scripts/                       # Utility scripts
│   ├── start.sh                    # Start environment
│   ├── stop.sh                     # Stop environment
│   ├── ipl.sh                      # Perform IPL (boot)
│   ├── logs.sh                     # View logs
│   ├── submit_jcl.sh               # Submit JCL job
│   └── init-datasets.sh            # Initialize datasets
│
├── docs/                          # Detailed documentation
│   ├── CICS_SETUP.md               # CICS configuration guide
│   ├── JES_SETUP.md                # JES2 configuration guide
│   ├── MQ_SETUP.md                 # MQ integration guide
│   ├── DYNATRACE_TESTING.md        # Testing scenarios
│   └── TROUBLESHOOTING.md          # Problem resolution
│
├── logs/                          # Runtime logs (created at runtime)
│   └── hercules.log                # Hercules emulator logs
│
└── spool/                         # Job output (created at runtime)
    ├── printer.txt                 # Line printer output
    └── punch.txt                   # Card punch output
```

## File Descriptions

### Root Level

| File | Purpose |
|------|---------|
| `README.md` | Main project documentation with architecture and overview |
| `QUICKSTART.md` | 5-minute setup guide for quick start |
| `.gitignore` | Excludes runtime files and logs from version control |

### Docker Configuration

| File | Purpose |
|------|---------|
| `docker/Dockerfile` | Builds Hercules + MVS 3.8j container image |
| `docker/docker-compose.yml` | Defines services, ports, volumes, and networking |

**Key Features**:
- Automatic Hercules installation
- TK4- (MVS 3.8j Turnkey) download and setup
- Port mappings for terminals, HTTP, FTP, MQ
- Volume mounts for persistence

### Configuration Files

| File | Purpose |
|------|---------|
| `config/hercules.cnf` | Hercules emulator configuration (DASD, terminals, CPU) |
| `config/cics.conf` | CICS System Initialization Table (SIT) parameters |
| `config/mq.conf` | MQ queue manager and queue definitions |

### JCL (Job Control Language)

| File | Description | Usage |
|------|-------------|-------|
| `jcl/HELLO.jcl` | Simple test job | Tests JES2 submission |
| `jcl/COMPILE.jcl` | COBOL compiler job | Compiles COBOL programs |
| `jcl/STARTCIC.jcl` | CICS region startup | Starts CICS transaction server |
| `jcl/BATCHJOB.jcl` | Multi-step job | Tests sorting and processing |

**Submit with**: `./scripts/submit_jcl.sh jcl/FILENAME.jcl`

### COBOL Programs

| File | Description | CICS Transaction |
|------|-------------|------------------|
| `cobol/HELLO.cbl` | Displays welcome message | HELO |
| `cobol/TESTTRN.cbl` | Tests TS, transaction info | TEST |
| `cobol/MQSEND.cbl` | Sends message to MQ queue | MQSD |

**Compile with**: Submit `jcl/COMPILE.jcl` (edit for specific program)

### Scripts

| Script | Purpose | Usage |
|--------|---------|-------|
| `start.sh` | Start environment | `./scripts/start.sh` |
| `stop.sh` | Stop environment | `./scripts/stop.sh` |
| `ipl.sh` | Boot mainframe (IPL) | `./scripts/ipl.sh` |
| `logs.sh` | View container logs | `./scripts/logs.sh` |
| `submit_jcl.sh` | Submit batch job | `./scripts/submit_jcl.sh <file>` |
| `init-datasets.sh` | Initialize datasets directory | Auto-run on setup |

**All scripts are executable** (chmod +x already applied)

### Documentation

| Document | Content |
|----------|---------|
| `CICS_SETUP.md` | CICS installation, configuration, transactions, troubleshooting |
| `JES_SETUP.md` | JES2 job submission, monitoring, JCL syntax, commands |
| `MQ_SETUP.md` | MQ setup, queue definitions, CICS-MQ bridge, testing |
| `DYNATRACE_TESTING.md` | Monitoring strategies, test scenarios, instrumentation |
| `TROUBLESHOOTING.md` | Common issues, solutions, diagnostic commands |

## Runtime Directories

These directories are created automatically:

### datasets/
- Contains DASD volumes (3350 disks)
- Created when TK4- initializes
- Persists between container restarts
- **Backup regularly!**

### logs/
- Hercules emulator logs
- CICS logs (if configured)
- JES2 logs
- Useful for debugging

### spool/
- JES2 output
- `printer.txt` - Line printer output
- `punch.txt` - Card punch output
- Check here for batch job results

## Port Mappings

| Port | Service | Purpose |
|------|---------|---------|
| 3270 | TN3270 | Terminal emulator connection |
| 8038 | HTTP Console | Hercules web console |
| 8080 | Web Terminal | Browser-based 3270 |
| 2121 | FTP | File transfer |
| 1414 | MQ Listener | MQ client connections |
| 3390 | DASD | Direct disk access |

## Volume Mounts

| Container Path | Host Path | Purpose |
|----------------|-----------|---------|
| `/opt/hercules/config` | `./config` | Configuration files |
| `/opt/hercules/datasets` | `./datasets` | DASD volumes |
| `/opt/hercules/logs` | `./logs` | Log files |
| `/opt/hercules/jcl` | `./jcl` | JCL scripts |
| `/opt/hercules/spool` | `./spool` | Job output |

## Key Technologies

- **Hercules**: s390 mainframe emulator
- **MVS 3.8j**: Public domain IBM mainframe OS (via TK4-)
- **CICS**: Transaction processing system
- **JES2**: Job entry subsystem for batch processing
- **IBM MQ**: Message queuing middleware
- **Docker**: Containerization platform

## Development Workflow

1. **Start Environment**
   ```bash
   ./scripts/start.sh
   ```

2. **Develop COBOL Programs**
   - Edit files in `cobol/`
   - Compile with `jcl/COMPILE.jcl`

3. **Create JCL Jobs**
   - Add to `jcl/`
   - Submit with `./scripts/submit_jcl.sh`

4. **Test CICS Transactions**
   - Connect to terminal (localhost:3270 or :8080)
   - Sign on with CESN
   - Run transactions

5. **Monitor with Dynatrace**
   - Follow `docs/DYNATRACE_TESTING.md`
   - Instrument key flows
   - Create dashboards

6. **Stop Environment**
   ```bash
   ./scripts/stop.sh
   ```

## Maintenance

### Backup

```bash
# Backup datasets
tar czf backup-$(date +%Y%m%d).tar.gz datasets/ config/ jcl/ cobol/

# Backup specific volumes
cp datasets/cics00.3350 datasets/cics00.3350.backup
```

### Clean Up

```bash
# Remove old logs
rm -rf logs/*

# Clear spool
rm -rf spool/*

# Prune Docker resources
docker system prune
```

### Update

```bash
# Pull latest code
git pull

# Rebuild containers
cd docker
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

## Size Information

### Build Artifacts
- Docker image: ~2-3 GB
- TK4- download: ~200 MB
- DASD volumes: ~500 MB - 1 GB (grows with use)

### Runtime Memory
- Minimum: 2 GB RAM
- Recommended: 4 GB RAM
- Optimal: 8 GB RAM

### Disk Space
- Initial: ~5 GB
- With data: ~10 GB
- Recommended free: 20 GB

## Integration Points for Dynatrace

### Instrumentation Targets

1. **CICS Transactions**
   - Entry/exit points: `cobol/*.cbl`
   - Response time measurement
   - EXEC CICS calls

2. **JES2 Jobs**
   - Job submission: `scripts/submit_jcl.sh`
   - Step execution: Individual JCL steps
   - Output generation

3. **MQ Messages**
   - MQPUT/MQGET: `cobol/MQSEND.cbl`
   - Queue depth monitoring
   - Message flow tracing

4. **Cross-Component Flows**
   - CICS → MQ → CICS
   - CICS → Batch → MQ
   - End-to-end transactions

See `docs/DYNATRACE_TESTING.md` for detailed scenarios.

## Quick Reference

### Common Tasks

| Task | Command |
|------|---------|
| Start all | `./scripts/start.sh` |
| Stop all | `./scripts/stop.sh` |
| View logs | `./scripts/logs.sh` |
| Submit job | `./scripts/submit_jcl.sh jcl/FILE.jcl` |
| Terminal | http://localhost:8080 |
| Console | http://localhost:8038 |

### CICS Commands

```
CESN         - Sign on
HELO         - Hello world
TEST         - Test transaction
MQSD         - Send MQ message
CEMT I TASK  - View tasks
CESF         - Sign off
```

### JES2 Commands

```
$D JOBS      - Display jobs
$D STATUS    - System status
$D ACTIVE    - Active jobs
```

### MVS Commands

```
S CICS       - Start CICS
S JES2       - Start JES2
D A          - Display active
```

## Support and Resources

- **Quick Start**: `QUICKSTART.md`
- **Troubleshooting**: `docs/TROUBLESHOOTING.md`
- **Full Documentation**: `docs/` directory
- **Hercules**: http://www.hercules-390.org/
- **TK4-**: http://wotho.ethz.ch/tk4-/

## Version Information

- Hercules: SDL-Hyperion (latest from GitHub)
- MVS: 3.8j via TK4- v1.00
- CICS: MVS 3.8j included version
- MQ: Conceptual integration (full MQ requires additional setup)
- Docker: Compose V3.8 format

---

**Ready to start?** See `QUICKSTART.md` for 5-minute setup!
