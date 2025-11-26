# Quick Start Guide

Get your Hercules mainframe environment up and running in minutes!

## Prerequisites

- Docker Desktop installed and running
- At least 4GB RAM available
- 10GB disk space
- TN3270 terminal emulator (optional - web terminal provided)

## 5-Minute Setup

### Step 1: Start the Environment

```bash
cd /path/to/hercules_mainframe_lab
./scripts/start.sh
```

Wait for the containers to build and start (first time may take 5-10 minutes).

### Step 2: Access the Web Terminal

Open your browser and go to:
```
http://localhost:8080
```

This provides a TN3270 terminal in your browser.

### Step 3: Log In

1. In the terminal, press `Clear` or `Ctrl+C`
2. Type `CESN` and press `Enter`
3. Enter credentials:
   - **User ID**: `HERC01`
   - **Password**: `CUL8TR`

### Step 4: Run Your First Transaction

Type:
```
HELO
```

You should see a welcome message!

## Common Operations

### View Logs

```bash
./scripts/logs.sh
```

### Stop Environment

```bash
./scripts/stop.sh
```

### Submit a Batch Job

```bash
./scripts/submit_jcl.sh jcl/HELLO.jcl
```

### Access Points

| Service | Address | Purpose |
|---------|---------|---------|
| Web Terminal | http://localhost:8080 | Browser-based TN3270 |
| TN3270 Direct | localhost:3270 | Terminal emulator connection |
| HTTP Console | http://localhost:8038 | Hercules console |
| FTP | localhost:2121 | File transfer |
| MQ Listener | localhost:1414 | MQ client connection |

## Test Scenarios

### Test CICS

```
CESN          # Sign on
HELO          # Hello World transaction
TEST          # Test transaction with TS
CEMT I TASK   # View active tasks
CESF          # Sign off
```

### Test JES2

```bash
# Submit hello world job
./scripts/submit_jcl.sh jcl/HELLO.jcl

# Submit multi-step job
./scripts/submit_jcl.sh jcl/BATCHJOB.jcl
```

### Test MQ Integration

```
MQSD          # Send MQ message
```

Then verify in MQ:
```bash
docker exec -it hercules_mvs bash -c "
  echo 'DISPLAY QLOCAL(TEST.QUEUE.1)' | runmqsc MQM1
"
```

## Troubleshooting

### Port Already in Use

If you get port conflicts:

1. Check what's using the port:
   ```bash
   lsof -i :3270
   lsof -i :8080
   ```

2. Edit `docker/docker-compose.yml` to change port mappings

### Container Won't Start

Check Docker resources:
- Docker Desktop → Settings → Resources
- Increase Memory to 4GB+
- Increase Disk to 20GB+

### Cannot Connect to Terminal

1. Verify container is running:
   ```bash
   docker ps
   ```

2. Check logs:
   ```bash
   ./scripts/logs.sh
   ```

3. Try direct TN3270 connection:
   ```bash
   telnet localhost 3270
   ```

## Next Steps

1. **Explore CICS**: Read `docs/CICS_SETUP.md`
2. **Run Batch Jobs**: Read `docs/JES_SETUP.md`
3. **Setup MQ**: Read `docs/MQ_SETUP.md`
4. **Test Dynatrace**: Read `docs/DYNATRACE_TESTING.md`

## Getting Help

### View Documentation

```bash
ls docs/
```

### Check System Status

In TN3270:
```
$D JOBS         # JES2 jobs
CEMT I SYSTEM   # CICS status
```

### View Hercules Console

```
http://localhost:8038
```

## Sample Test Flow

Here's a complete test to verify everything works:

```bash
# 1. Start environment
./scripts/start.sh

# 2. Wait for startup (check logs)
./scripts/logs.sh

# 3. Submit a job (in another terminal)
./scripts/submit_jcl.sh jcl/HELLO.jcl

# 4. Access terminal
# Go to http://localhost:8080

# 5. In terminal:
CESN         # Sign on (HERC01/CUL8TR)
HELO         # Run transaction
CEMT I TASK  # View tasks
TEST         # Run another transaction
MQSD         # Send MQ message
CESF         # Sign off

# 6. Verify MQ message
docker exec -it hercules_mvs bash -c "
  echo 'DISPLAY QLOCAL(TEST.QUEUE.1)' | runmqsc MQM1
"

# 7. Check job output
cat spool/printer.txt

# 8. Stop when done
./scripts/stop.sh
```

## Tips

- **Save your work**: Volumes persist between restarts
- **Multiple sessions**: You can open multiple terminal connections
- **Job output**: Check `spool/printer.txt` for batch job output
- **Performance**: First build takes longest; subsequent starts are fast
- **Resources**: Monitor Docker resources if system is slow

## Quick Reference Card

### CICS Commands
```
CESN          - Sign on
CESF          - Sign off
CEMT          - Master terminal
CEDA          - Resource definition
CECI          - Command interpreter
```

### JES2 Commands
```
$D JOBS       - Display jobs
$D STATUS     - System status
$H JOB(name)  - Hold job
$C JOB(name)  - Cancel job
$P JOB(name)  - Purge job
```

### MVS Console Commands
```
S CICS        - Start CICS
S JES2        - Start JES2
D A           - Display active tasks
V operator    - Vary operator
```

## Support

For issues or questions:
1. Check `docs/` for detailed guides
2. Review Docker logs: `./scripts/logs.sh`
3. Inspect Hercules console: http://localhost:8038

---

**Ready to test Dynatrace instrumentation?** See `docs/DYNATRACE_TESTING.md` for comprehensive testing scenarios!
