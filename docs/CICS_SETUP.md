# CICS Setup and Configuration Guide

## Overview

This guide covers the setup and configuration of CICS (Customer Information Control System) in the Hercules mainframe environment.

## CICS Architecture

```
┌─────────────────────────────────────┐
│         CICS Region (CICSPROD)      │
├─────────────────────────────────────┤
│  Terminal Control                   │
│  Transaction Manager                │
│  Program Manager                    │
│  File Control                       │
│  Temporary Storage                  │
│  Transient Data                     │
│  MQ Interface                       │
└─────────────────────────────────────┘
```

## Starting CICS

### Method 1: Using JCL

Submit the `STARTCIC.jcl` job:

```bash
./scripts/submit_jcl.sh jcl/STARTCIC.jcl
```

### Method 2: MVS Console Command

From the Hercules console or TSO:

```
S CICS
```

## Accessing CICS

### Via TN3270 Terminal

1. Connect to `localhost:3270` using a TN3270 emulator (x3270, c3270, or web terminal at `http://localhost:8080`)
2. Press **Clear** key
3. Type `CESN` and press **Enter**
4. Sign on with credentials:
   - **User ID**: `HERC01`
   - **Password**: `CUL8TR`

## CICS Master Terminal Transactions

### CEMT - Master Terminal Transaction

View and control CICS resources:

```
CEMT I TASK          - Inquire on tasks
CEMT I TRANSACTION   - Inquire on transactions
CEMT I PROGRAM       - Inquire on programs
CEMT I FILE          - Inquire on files
CEMT S SHUT          - Shutdown CICS
```

### CEDA - Resource Definition

Define CICS resources:

```
CEDA DISPLAY GROUP(groupname)
CEDA INSTALL TRANSACTION(tranid)
CEDA INSTALL PROGRAM(progname)
```

### CECI - Command Level Interpreter

Test CICS commands interactively:

```
CECI WRITE FILE(filename)
CECI READ FILE(filename)
```

## Installing Sample Programs

### 1. Compile COBOL Programs

Edit and submit `COMPILE.jcl` for each program:
- `HELLO.cbl`
- `TESTTRN.cbl`
- `MQSEND.cbl`

### 2. Define Programs in CICS

```
CEDA DEFINE PROGRAM(HELLO)
     GROUP(TESTGRP)
     LANGUAGE(COBOL)
     RELOAD(NO)
     RESIDENT(NO)

CEDA DEFINE PROGRAM(TESTTRN)
     GROUP(TESTGRP)
     LANGUAGE(COBOL)
     RELOAD(NO)
     RESIDENT(NO)

CEDA DEFINE PROGRAM(MQSEND)
     GROUP(TESTGRP)
     LANGUAGE(COBOL)
     RELOAD(NO)
     RESIDENT(NO)
```

### 3. Define Transactions

```
CEDA DEFINE TRANSACTION(HELO)
     GROUP(TESTGRP)
     PROGRAM(HELLO)
     TWASIZE(0)

CEDA DEFINE TRANSACTION(TEST)
     GROUP(TESTGRP)
     PROGRAM(TESTTRN)
     TWASIZE(0)

CEDA DEFINE TRANSACTION(MQSD)
     GROUP(TESTGRP)
     PROGRAM(MQSEND)
     TWASIZE(0)
```

### 4. Install Resources

```
CEDA INSTALL GROUP(TESTGRP)
```

## Running Transactions

### Execute HELLO Transaction

```
HELO
```

Expected output: Welcome message with timestamp

### Execute TEST Transaction

```
TEST
```

Expected output: Transaction details and counter

### Execute MQSEND Transaction

```
MQSD
```

Expected output: MQ message confirmation

## CICS Files

### Define a VSAM File

Create dataset using IDCAMS:

```jcl
//DEFVSAM  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DEFINE CLUSTER(NAME(CICS.TEST.FILE) -
         VOLUMES(CICS00) -
         INDEXED -
         KEYS(10 0) -
         RECORDSIZE(100 100) -
         TRACKS(10 5)) -
    DATA(NAME(CICS.TEST.FILE.DATA)) -
    INDEX(NAME(CICS.TEST.FILE.INDEX))
/*
```

Define in CICS:

```
CEDA DEFINE FILE(TESTFILE)
     GROUP(TESTGRP)
     DSNAME(CICS.TEST.FILE)
     STATUS(ENABLED)
     OPENTIME(STARTUP)
```

## Temporary Storage

CICS temporary storage is configured automatically. Test with:

```
CECI WRITEQ TS QUEUE(MYQUEUE) FROM(data)
CECI READQ TS QUEUE(MYQUEUE) INTO(data)
```

## Transaction Flow Monitoring

### Enable CICS Monitoring

```
CEMT S MONITOR ON
```

### View Statistics

```
CEMT I STATISTICS
CEMT I MONITOR
```

## Dynatrace Integration Points

### What Dynatrace Can Monitor

1. **Transaction Response Times**
   - CICS transaction execution time
   - Individual program execution time
   - Database call duration

2. **Resource Usage**
   - DSA/EDSA storage usage
   - Task count and MXT utilization
   - File I/O operations

3. **Error Detection**
   - ABEND codes
   - Transaction failures
   - Program check conditions

4. **MQ Integration**
   - Queue PUT/GET operations
   - Message flow between CICS and MQ
   - Bridge transaction performance

### Monitoring Setup

For Dynatrace monitoring, instrument:

1. CICS transaction start/end
2. EXEC CICS commands
3. Program calls
4. File operations
5. MQ API calls

## Troubleshooting

### CICS Won't Start

Check:
1. DFHCSD dataset is available
2. Sufficient storage allocated
3. No port conflicts (terminal definitions)

View messages in MSGUSR output

### Transaction ABEND

Common ABEND codes:
- `ASRA` - Program check (invalid data, divide by zero)
- `AICA` - Runaway task (time limit exceeded)
- `APCT` - Program not found
- `AEI0` - Execution interface block error

Use CEMT to view ABEND details:
```
CEMT I TASK
```

### Program Not Found

Ensure:
1. Program compiled successfully
2. Program defined in CICS (CEDA)
3. Program installed (CEDA INSTALL)
4. Load library in DFHRPL concatenation

## CICS Shutdown

### Normal Shutdown

```
CEMT PERFORM SHUTDOWN
```

or

```
CEMT S SHUT NORMAL
```

### Immediate Shutdown

```
CEMT S SHUT IMMEDIATE
```

### Cancel from MVS Console

```
C CICS
```

## Configuration Files

- **SIT Parameters**: `/config/cics.conf`
- **Region JCL**: `/jcl/STARTCIC.jcl`
- **DFHCSD**: CICS System Definition file
- **DFHRPL**: Program library concatenation

## Useful Resources

- [CICS TS Documentation](https://www.ibm.com/docs/en/cics-ts/)
- [CICS Command Reference](https://www.ibm.com/docs/en/cics-ts/latest?topic=reference-cics-commands)
- [CICS Messages and Codes](https://www.ibm.com/docs/en/cics-ts/latest?topic=reference-messages-codes)

## Next Steps

1. Review MQ integration: `MQ_SETUP.md`
2. Configure monitoring: `DYNATRACE_TESTING.md`
3. Create custom transactions
4. Set up CICS-DB2 connectivity (if needed)
