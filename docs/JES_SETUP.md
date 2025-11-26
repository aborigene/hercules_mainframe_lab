# JES2 Setup and Configuration Guide

## Overview

JES2 (Job Entry Subsystem 2) manages batch job processing on MVS. This guide covers job submission, monitoring, and output retrieval.

## JES2 Architecture

```
┌────────────────────────────────────────┐
│              JES2                      │
├────────────────────────────────────────┤
│  Input Queue (Reader)                  │
│  Job Queue (Converter/Interpreter)    │
│  Execution Queue (Initiators)         │
│  Output Queue (Writer)                 │
│  Spool Management                      │
└────────────────────────────────────────┘
```

## Starting JES2

JES2 starts automatically during MVS IPL (Initial Program Load).

### Manual Start

From MVS console:

```
S JES2
```

### Verify JES2 is Running

```
$D STATUS
$D ACTIVE
```

## Job Classes

### Available Job Classes

- **Class A**: General batch jobs
- **Class B**: Low priority jobs
- **Class C**: High priority jobs
- **Class X**: Test jobs
- **Class Z**: System jobs

### Job Class Selection

In JCL header:

```jcl
//JOBNAME JOB (ACCT),'DESCRIPTION',CLASS=A,MSGCLASS=A
```

## Submitting Jobs

### Method 1: Via Scripts

```bash
./scripts/submit_jcl.sh jcl/HELLO.jcl
```

### Method 2: Via TSO

1. Log in to TSO
2. Edit job in a dataset
3. Submit:
   ```
   SUBMIT 'dataset.name(member)'
   ```

### Method 3: Via Internal Reader

Copy JCL to port 3505:

```bash
cat job.jcl | nc localhost 3505
```

### Method 4: Via FTP

```bash
ftp localhost 2121
# Login with TSO credentials
# ASCII mode
put job.jcl
```

## Sample Jobs

### 1. Hello World Job

**File**: `jcl/HELLO.jcl`

Simplest job - prints messages

```bash
./scripts/submit_jcl.sh jcl/HELLO.jcl
```

### 2. COBOL Compile Job

**File**: `jcl/COMPILE.jcl`

Compiles COBOL programs for CICS

### 3. Multi-Step Batch Job

**File**: `jcl/BATCHJOB.jcl`

Demonstrates:
- Data creation
- Sorting
- Processing
- Output generation

## Job Control Language (JCL) Basics

### Job Statement

```jcl
//JOBNAME  JOB (ACCOUNT),'DESCRIPTION',
//             CLASS=A,
//             MSGCLASS=A,
//             NOTIFY=&SYSUID,
//             REGION=4096K,
//             TIME=(0,30)
```

### EXEC Statement

```jcl
//STEPNAME EXEC PGM=programname
//         EXEC PROC=procname
```

### DD Statements

```jcl
//DDNAME   DD DSN=dataset.name,DISP=SHR
//         DD *
inline data
/*
//         DD SYSOUT=*
//         DD DUMMY
```

## Monitoring Jobs

### JES2 Commands

#### Display Jobs

```
$D JOBS              - Display all jobs
$D JOBS(JOBNAME)     - Display specific job
$D JOBS(JOB12345)    - Display by job number
```

#### Display Job Classes

```
$D CLASS(A)          - Display class A status
```

#### Display Initiators

```
$D INIT              - Display all initiators
$D INIT(1)           - Display specific initiator
```

#### Display Printers/Punches

```
$D PRT               - Display printers
$D PUN               - Display punches
```

### TSO Commands

#### SDSF (System Display and Search Facility)

If SDSF is available:

```
SDSF                 - Enter SDSF
ST                   - Status of jobs
H                    - Held output
O                    - Output queue
I                    - Input queue
```

#### Job Status

```
STATUS               - Show your jobs
ST                   - Same as STATUS
```

## Managing Jobs

### Hold a Job

```
$H JOB(JOBNAME)
```

### Release a Job

```
$A JOB(JOBNAME)
```

### Cancel a Job

```
$C JOB(JOBNAME)
```

### Purge Job Output

```
$P JOB(JOBNAME)
```

## Job Output

### Output Classes

- **Class A**: Standard output to printer
- **Class H**: Held output (requires manual release)
- **Class X**: Discard output

### Viewing Output

Output is written to:
- Spool files (view via SDSF or console)
- Physical files in `spool/` directory

### Output in Files

```
/opt/hercules/spool/printer.txt   - Line printer output
/opt/hercules/spool/punch.txt     - Card punch output
```

View on host:

```bash
./scripts/logs.sh
cat spool/printer.txt
```

## Return Codes

### Common Return Codes

- **RC=0000**: Successful completion
- **RC=0004**: Warning (job completed with minor errors)
- **RC=0008**: Error (job completed but with errors)
- **RC=0012**: Severe error
- **RC=0016**: Terminal error
- **RC=4095**: Job failed (ABEND)

### Conditional Processing

```jcl
//STEP2    EXEC PGM=PROGRAM2,COND=(0,NE,STEP1)
//STEP3    EXEC PGM=PROGRAM3,COND=((0,NE,STEP1),(4,LT,STEP2))
```

## JES2 Spool Management

### Spool Volumes

Configured in `hercules.cnf`:

```
0440 3350 ./datasets/spool0.3350
0441 3350 ./datasets/spool1.3350
```

### Monitor Spool Usage

```
$D SPOOL
```

## Job Accounting

### Job Statistics

JES2 tracks:
- Job execution time
- CPU time used
- I/O operations
- Lines printed
- Cards punched

### Viewing Statistics

Check JESMSGLG output for job statistics.

## Advanced JCL Features

### Procedures (PROCS)

Create reusable JCL:

```jcl
//MYPROC   PROC
//STEP1    EXEC PGM=PROGRAM1
//DD1      DD DSN=&DSNAME,DISP=SHR
//         PEND
```

Use procedure:

```jcl
//JOBNAME  JOB ...
//STEP     EXEC PROC=MYPROC,DSNAME=MY.DATA.SET
```

### Generation Data Groups (GDG)

Define GDG:

```jcl
//DEFGDG   EXEC PGM=IDCAMS
//SYSIN    DD *
  DEFINE GDG(NAME(MY.GDG.BASE) -
         LIMIT(5) -
         NOEMPTY -
         SCRATCH)
/*
```

Use GDG:

```jcl
//DD1      DD DSN=MY.GDG.BASE(+1),DISP=(NEW,CATLG)
//DD2      DD DSN=MY.GDG.BASE(0),DISP=SHR
//DD3      DD DSN=MY.GDG.BASE(-1),DISP=SHR
```

### Symbolic Parameters

```jcl
//JOBNAME  JOB ...
//         SET MYDSN='TEST.DATA'
//         SET MYPGM='PROGRAM1'
//STEP1    EXEC PGM=&MYPGM
//INPUT    DD DSN=&MYDSN,DISP=SHR
```

## Dynatrace Integration Points

### What to Monitor

1. **Job Performance**
   - Total execution time
   - Individual step execution time
   - CPU time vs elapsed time
   - I/O wait time

2. **Job Scheduling**
   - Jobs in input queue
   - Jobs waiting for execution
   - Job throughput (jobs/hour)

3. **Resource Usage**
   - Spool utilization
   - Initiator usage
   - Output queue depth

4. **Job Failures**
   - ABEND frequency
   - Return code analysis
   - Failed job patterns

### Monitoring Points

Instrument:
1. Job submission (input to JES2)
2. Job start (initiator assignment)
3. Step start/end
4. Program execution
5. Dataset access
6. Job completion
7. Output generation

## Troubleshooting

### Job Not Starting

Check:
1. Job class has active initiator
2. Sufficient resources available
3. Job not held
4. JCL syntax valid

```
$D CLASS(A)
$D INIT
$D JOBS(JOBNAME)
```

### Job ABENDs

Common ABEND codes:

- **S001**: I/O error (dataset not found)
- **S013**: Dataset not opened
- **S0C1**: Operation exception (bad instruction)
- **S0C4**: Protection exception (bad address)
- **S0C7**: Data exception (bad data)
- **S222**: Job cancelled by operator
- **S322**: Time limit exceeded
- **S422**: Region size too small
- **S806**: Program not found
- **S80A**: Insufficient virtual storage
- **SB37**: Disk space exceeded

### JCL Errors

Check JESMSG output for:
- `JCL ERROR` messages
- Parameter errors
- Dataset allocation failures

### Output Not Appearing

Check:
1. MSGCLASS in JOB statement
2. Output not held
3. Writer is active

```
$D WTR
$D OUTPUT
```

## Performance Tuning

### Optimize Job Classes

Assign priorities:

```
$T CLASS(A),PRIORITY=10
$T CLASS(B),PRIORITY=5
```

### Initiator Tuning

```
$T INIT(1),CLASS=A,PRIORITY=10
```

### Spool Management

Regularly purge old output:

```
$P JOB(*) AGE>7
```

## Configuration Files

- **JES2 Parameters**: Set during MVS sysgen
- **Hercules Config**: `config/hercules.cnf`
- **Sample JCL**: `jcl/*.jcl`

## Useful Resources

- [MVS JCL Reference](https://www.ibm.com/docs/en/zos/latest?topic=mvs-jcl-reference)
- [JES2 Commands](https://www.ibm.com/docs/en/zos/latest?topic=reference-jes2-commands)
- [JCL Tutorial](http://www.mainframestechhelp.com/tutorials/jcl/)

## Next Steps

1. Review CICS integration: `CICS_SETUP.md`
2. Test batch jobs with provided samples
3. Create custom JCL for your applications
4. Set up job scheduling (if needed)
5. Configure Dynatrace monitoring: `DYNATRACE_TESTING.md`
