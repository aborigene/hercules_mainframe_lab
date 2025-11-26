# Hercules Mainframe Lab Environment

A virtual mainframe environment for testing Dynatrace instrumentation and customization.

## Overview

This environment provides:
- **CICS** (Customer Information Control System) for transaction processing
- **JES2** (Job Entry Subsystem) for batch job processing
- **IBM MQ** connectivity for message queuing
- **Hercules** emulator running MVS 3.8j

## Architecture

```
┌─────────────────────────────────────────┐
│         Docker Container                │
│  ┌───────────────────────────────────┐  │
│  │   Hercules Emulator               │  │
│  │  ┌─────────────────────────────┐  │  │
│  │  │      MVS 3.8j OS            │  │  │
│  │  │  ┌────────┐    ┌─────────┐  │  │  │
│  │  │  │  CICS  │───▶│   MQ    │  │  │  │
│  │  │  └────────┘    └─────────┘  │  │  │
│  │  │  ┌────────┐                 │  │  │
│  │  │  │  JES2  │                 │  │  │
│  │  │  └────────┘                 │  │  │
│  │  └─────────────────────────────┘  │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

## Quick Start

### Prerequisites
- Docker installed and running
- At least 4GB RAM available
- 10GB disk space

### Starting the Environment

```bash
# Build the Docker image
docker-compose build

# Start the mainframe environment
docker-compose up -d

# View logs
docker-compose logs -f
```

### Accessing the System

- **TN3270 Terminal**: `localhost:3270`
- **HTTP Console**: `http://localhost:8038`
- **FTP**: `localhost:2121`

### Default Credentials

- **TSO User**: `HERC01` / Password: `CUL8TR`
- **CICS Region**: `CICS`
- **MQ Queue Manager**: `MQM1`

## Usage

### Running CICS Transactions

1. Connect via TN3270 emulator to `localhost:3270`
2. Log in to TSO
3. Start CICS: `S CICS`
4. Run transactions: `CESN` (sign on), `CEMT` (master terminal)

### Submitting JES Jobs

1. Create JCL in a dataset
2. Submit via TSO: `SUBMIT 'dataset.name'`
3. Check output: `ST` (status), `SE` (output)

### Testing CICS-MQ Integration

1. Start MQ Queue Manager
2. Define queues using MQSC commands
3. Use CICS bridge transactions to send messages

## Directory Structure

```
hercules_mainframe_lab/
├── docker/
│   ├── Dockerfile
│   └── docker-compose.yml
├── config/
│   ├── hercules.cnf          # Hercules configuration
│   ├── cics.conf              # CICS configuration
│   └── mq.conf                # MQ configuration
├── datasets/                  # MVS datasets
├── jcl/                       # Sample JCL jobs
│   ├── sample_job.jcl
│   └── cics_start.jcl
├── cobol/                     # Sample COBOL programs
│   ├── HELLO.cbl
│   └── MQSEND.cbl
├── scripts/
│   ├── start.sh
│   ├── stop.sh
│   └── ipl.sh
└── docs/
    ├── CICS_SETUP.md
    ├── JES_SETUP.md
    └── MQ_SETUP.md
```

## Testing Dynatrace Integration

### Instrumentation Points

1. **CICS Transactions**
   - Transaction response times
   - EXEC CICS commands
   - Terminal I/O

2. **JES Jobs**
   - Job execution times
   - Step-level monitoring
   - Resource usage

3. **MQ Messages**
   - Queue depths
   - Message flow
   - CICS-MQ bridge transactions

### Sample Test Scenarios

See `docs/DYNATRACE_TESTING.md` for detailed test scenarios.

## Troubleshooting

### Common Issues

1. **Port conflicts**: Ensure ports 3270, 8038, 2121 are available
2. **Memory issues**: Increase Docker memory allocation
3. **IPL failures**: Check `hercules.log` for errors

### Logs

- Hercules log: `logs/hercules.log`
- CICS log: `logs/cics.log`
- JES2 log: `logs/jes2.log`

## References

- [Hercules Documentation](http://www.hercules-390.org/)
- [MVS 3.8j Turnkey](http://wotho.ethz.ch/tk4-/)
- [CICS Documentation](https://www.ibm.com/docs/en/cics-ts/)
- [IBM MQ Documentation](https://www.ibm.com/docs/en/ibm-mq/)

## License

This is a testing environment using public domain software and configurations.
