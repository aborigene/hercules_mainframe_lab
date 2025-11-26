# Troubleshooting Guide

## Common Issues and Solutions

### Docker Issues

#### Issue: Container won't start

**Symptoms**:
- `docker-compose up` fails
- Container exits immediately
- Error messages in logs

**Solutions**:

1. **Check Docker is running**:
   ```bash
   docker info
   ```

2. **Check resource allocation**:
   - Docker Desktop → Settings → Resources
   - Memory: At least 4GB
   - Disk: At least 10GB free

3. **Check port availability**:
   ```bash
   lsof -i :3270
   lsof -i :8038
   lsof -i :8080
   ```
   
   If ports are in use, edit `docker/docker-compose.yml` to change mappings

4. **View detailed logs**:
   ```bash
   docker-compose logs -f
   ```

5. **Rebuild containers**:
   ```bash
   docker-compose down -v
   docker-compose build --no-cache
   docker-compose up -d
   ```

#### Issue: Docker build fails

**Symptoms**:
- Build process stops with errors
- Network timeout during build
- Package installation fails

**Solutions**:

1. **Check internet connection**

2. **Clear Docker cache**:
   ```bash
   docker system prune -a
   ```

3. **Retry build**:
   ```bash
   docker-compose build --no-cache
   ```

4. **Check disk space**:
   ```bash
   df -h
   docker system df
   ```

### Terminal Connection Issues

#### Issue: Cannot connect to TN3270

**Symptoms**:
- Terminal connection refused
- Timeout connecting to localhost:3270
- Web terminal shows error

**Solutions**:

1. **Verify container is running**:
   ```bash
   docker ps | grep hercules
   ```

2. **Check port mapping**:
   ```bash
   docker port hercules_mvs
   ```

3. **Test connection**:
   ```bash
   telnet localhost 3270
   ```

4. **Check logs**:
   ```bash
   ./scripts/logs.sh
   ```

5. **Restart container**:
   ```bash
   ./scripts/stop.sh
   ./scripts/start.sh
   ```

#### Issue: Terminal displays garbage characters

**Symptoms**:
- Unreadable characters on screen
- Terminal not responding correctly

**Solutions**:

1. **Press Clear/Reset** in your terminal emulator

2. **Check terminal type**:
   - Should be IBM-3270 or compatible
   - Try different 3270 emulator

3. **Use web terminal**:
   ```
   http://localhost:8080
   ```

### CICS Issues

#### Issue: CICS won't start

**Symptoms**:
- `S CICS` command fails
- CICS region doesn't come up
- Error messages in console

**Solutions**:

1. **Check JCL**:
   - Review `jcl/STARTCIC.jcl`
   - Ensure datasets exist

2. **Check available storage**:
   ```
   D M=STOR
   ```

3. **View CICS messages**:
   - Check MSGUSR output
   - Look for initialization errors

4. **Check dependencies**:
   - JES2 should be running
   - Required datasets should be allocated

5. **Review CICS configuration**:
   - Check `config/cics.conf`
   - Verify SIT parameters

#### Issue: Transaction ABEND

**Symptoms**:
- Transaction fails with ABEND code
- Error messages displayed

**Common ABEND Codes**:

| Code | Description | Solution |
|------|-------------|----------|
| ASRA | Program check | Check program logic, data validation |
| AICA | Runaway task | Increase DTIMOUT or fix loop |
| APCT | Program not found | Install program with CEDA |
| AEI0 | EIB error | Check EXEC CICS syntax |
| AEYD | Wrong program language | Verify LANGUAGE in CEDA |

**Solutions**:

1. **View transaction dump**:
   ```
   CEMT I TASK
   ```

2. **Check program definition**:
   ```
   CEDA VIEW PROGRAM(progname)
   ```

3. **Reinstall program**:
   ```
   CEDA INSTALL PROGRAM(progname)
   ```

4. **Check logs**:
   - Review CICS log
   - Check dump datasets

#### Issue: Program not found

**Symptoms**:
- APCT ABEND
- Transaction fails to load program

**Solutions**:

1. **Check program is defined**:
   ```
   CEDA VIEW PROGRAM(progname)
   ```

2. **Define program**:
   ```
   CEDA DEFINE PROGRAM(progname) GROUP(grpname) LANGUAGE(COBOL)
   ```

3. **Install program**:
   ```
   CEDA INSTALL PROGRAM(progname)
   ```

4. **Check DFHRPL**:
   - Ensure load library in DFHRPL concatenation
   - Verify program compiled successfully

### JES2 Issues

#### Issue: Job won't submit

**Symptoms**:
- Job submission fails
- Job sits in input queue
- JCL errors

**Solutions**:

1. **Check JCL syntax**:
   - Ensure proper format
   - Verify dataset names
   - Check JOB statement

2. **View JCL errors**:
   ```
   $D JOBS
   ```
   Check JESMSG output

3. **Check job class**:
   ```
   $D CLASS(A)
   ```

4. **Verify internal reader**:
   ```
   $D INTRDR
   ```

#### Issue: Job stays in input queue

**Symptoms**:
- Job doesn't execute
- Status remains INPUT

**Solutions**:

1. **Check initiators**:
   ```
   $D INIT
   ```

2. **Start initiator if needed**:
   ```
   $S INIT
   ```

3. **Check job class**:
   ```
   $D CLASS(A)
   ```

4. **Release held job**:
   ```
   $A JOB(jobname)
   ```

#### Issue: Job ABEND

**Common Job ABEND Codes**:

| Code | Description | Solution |
|------|-------------|----------|
| S001 | I/O error | Check dataset exists |
| S013 | Dataset not opened | Fix DCB parameters |
| S0C1 | Operation exception | Fix program code |
| S0C4 | Protection exception | Check addressing |
| S0C7 | Data exception | Validate data |
| S222 | Operator cancelled | Resubmit job |
| S322 | Time limit exceeded | Increase TIME parameter |
| S806 | Program not found | Check STEPLIB |
| SB37 | Disk full | Increase SPACE or free space |

**Solutions**:

1. **View job output**:
   - Check JESMSGLG
   - Review SYSOUT
   - Check step messages

2. **Fix and resubmit**:
   - Correct error
   - Submit again

### MQ Issues

#### Issue: Cannot connect to queue manager

**Symptoms**:
- MQCONN fails
- Reason code 2059 (Queue manager not available)

**Solutions**:

1. **Check queue manager is running**:
   ```bash
   docker exec -it hercules_mvs bash -c "dspmq"
   ```

2. **Start queue manager**:
   ```bash
   docker exec -it hercules_mvs bash -c "strmqm MQM1"
   ```

3. **Check listener**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'DISPLAY LISTENER(*)' | runmqsc MQM1
   "
   ```

4. **Start listener**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'START LISTENER(SYSTEM.DEFAULT.LISTENER.TCP)' | runmqsc MQM1
   "
   ```

#### Issue: Queue not found

**Symptoms**:
- MQOPEN fails
- Reason code 2085 (Unknown object name)

**Solutions**:

1. **List queues**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'DISPLAY QLOCAL(*)' | runmqsc MQM1
   "
   ```

2. **Define queue**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'DEFINE QLOCAL(TEST.QUEUE.1) MAXDEPTH(5000)' | runmqsc MQM1
   "
   ```

3. **Check queue name spelling**:
   - Queue names are case-sensitive
   - Verify exact name in program

#### Issue: Queue full

**Symptoms**:
- MQPUT fails
- Reason code 2053 (Queue full)

**Solutions**:

1. **Check queue depth**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'DISPLAY QLOCAL(TEST.QUEUE.1) CURDEPTH MAXDEPTH' | runmqsc MQM1
   "
   ```

2. **Clear queue**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'CLEAR QLOCAL(TEST.QUEUE.1)' | runmqsc MQM1
   "
   ```

3. **Increase max depth**:
   ```bash
   docker exec -it hercules_mvs bash -c "
     echo 'ALTER QLOCAL(TEST.QUEUE.1) MAXDEPTH(10000)' | runmqsc MQM1
   "
   ```

#### Issue: CICS-MQ bridge not working

**Symptoms**:
- CICS programs cannot access MQ
- MQ calls fail in CICS

**Solutions**:

1. **Check CICS-MQ connection**:
   ```
   CEMT I CONN(MQM1)
   ```

2. **Enable connection**:
   ```
   CEMT S CONN(MQM1) ENABLED
   ```

3. **Check MQCONN parameter in SIT**:
   - Should be `MQCONN=YES`
   - Should have `INITPARM=MQM1`

4. **Define connection in CICS**:
   ```
   CEDA DEFINE CONNECTION(MQM1) GROUP(MQGRP) PROTOCOL(MQ)
   CEDA INSTALL CONNECTION(MQM1)
   ```

### Performance Issues

#### Issue: Slow response times

**Symptoms**:
- Transactions take too long
- System feels sluggish

**Solutions**:

1. **Check CPU usage**:
   ```bash
   docker stats hercules_mvs
   ```

2. **Increase Docker resources**:
   - Docker Desktop → Settings → Resources
   - Increase CPU cores
   - Increase memory

3. **Check CICS storage**:
   ```
   CEMT I SYSTEM
   ```

4. **Tune CICS parameters**:
   - Increase MXT for more concurrent tasks
   - Increase DSA/EDSA for more storage

5. **Check I/O wait**:
   - Review DASD response times
   - Consider faster disk

#### Issue: Out of storage

**Symptoms**:
- ASRA ABENDs
- Storage allocation failures
- CICS short on storage messages

**Solutions**:

1. **Increase REGION size in JCL**:
   ```jcl
   //STEP1 EXEC PGM=program,REGION=8M
   ```

2. **Increase CICS storage**:
   - Edit `config/cics.conf`
   - Increase DSA and EDSA

3. **Restart CICS**:
   ```
   CEMT PERFORM SHUTDOWN
   S CICS
   ```

### Data Issues

#### Issue: Dataset not found

**Symptoms**:
- S001 ABEND in batch job
- File operation fails in CICS

**Solutions**:

1. **Check dataset name**:
   - From TSO: `LISTDS`
   - Verify exact name and spelling

2. **Allocate dataset**:
   ```
   ALLOCATE DATASET('dataset.name') SPACE(1,1) TRACKS
   ```

3. **Check volume**:
   ```
   D U,VOL=volser
   ```

#### Issue: Dataset out of space

**Symptoms**:
- SB37 ABEND
- Dataset extends fail

**Solutions**:

1. **Delete old data**:
   ```
   DELETE 'dataset.name'
   ```

2. **Allocate with more space**:
   ```jcl
   //DD1 DD DSN=dataset,DISP=(NEW,CATLG),
   //        SPACE=(TRK,(10,5))
   ```

3. **Use secondary allocation**

## Diagnostic Commands

### MVS Console Commands

```
D A             Display active tasks
D M=STOR        Display storage
D U             Display units
D TS            Display time sharing
```

### CICS Commands

```
CEMT I SYSTEM   System status
CEMT I TASK     Active tasks
CEMT I TRAN     Transactions
CEMT I PROG     Programs
CEMT I FILE     Files
```

### JES2 Commands

```
$D STATUS       JES2 status
$D JOBS         All jobs
$D CLASS        Job classes
$D INIT         Initiators
$D SPOOL        Spool usage
```

### MQ Commands

```mqsc
DISPLAY QMGR
DISPLAY QLOCAL(*)
DISPLAY CHANNEL(*)
DISPLAY CHSTATUS(*)
DISPLAY CONN(*)
```

## Getting More Help

### Log Files

- Hercules: `logs/hercules.log`
- CICS: Check MSGUSR output
- JES2: Check JESMSGLG
- MQ: `/var/mqm/qmgrs/MQM1/errors/AMQERR01.LOG`

### Verbose Logging

Enable in `config/hercules.cnf`:
```
LOGOPT TIMESTAMP
```

### Documentation

- `README.md` - Overview
- `QUICKSTART.md` - Quick start guide
- `docs/CICS_SETUP.md` - CICS details
- `docs/JES_SETUP.md` - JES2 details
- `docs/MQ_SETUP.md` - MQ details
- `docs/DYNATRACE_TESTING.md` - Testing guide

### Online Resources

- [Hercules Documentation](http://www.hercules-390.org/)
- [TK4- Guide](http://wotho.ethz.ch/tk4-/)
- [IBM CICS Docs](https://www.ibm.com/docs/en/cics-ts/)
- [IBM MQ Docs](https://www.ibm.com/docs/en/ibm-mq/)

## Still Stuck?

If you've tried the solutions above and still have issues:

1. **Collect information**:
   ```bash
   docker-compose logs > logs-$(date +%Y%m%d).txt
   docker ps -a >> logs-$(date +%Y%m%d).txt
   docker stats --no-stream >> logs-$(date +%Y%m%d).txt
   ```

2. **Check container health**:
   ```bash
   docker inspect hercules_mvs
   ```

3. **Try clean restart**:
   ```bash
   ./scripts/stop.sh
   docker system prune
   ./scripts/start.sh
   ```

4. **Review recent changes**:
   - What worked before?
   - What changed?
   - Can you roll back?
