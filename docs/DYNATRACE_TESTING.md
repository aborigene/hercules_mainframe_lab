# Dynatrace Testing and Instrumentation Guide

## Overview

This guide provides comprehensive test scenarios and instrumentation strategies for monitoring the Hercules mainframe environment with Dynatrace.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Dynatrace Monitoring                 │
└───────────┬─────────────────────────────────┬───────────┘
            │                                 │
            ▼                                 ▼
┌─────────────────────┐           ┌─────────────────────┐
│   CICS Transactions │           │     JES2 Jobs       │
│   ┌──────────────┐  │           │  ┌──────────────┐   │
│   │ Programs     │  │           │  │ Batch Steps  │   │
│   │ Transactions │  │           │  │ JCL          │   │
│   └──────┬───────┘  │           │  └──────┬───────┘   │
│          │          │           │         │           │
└──────────┼──────────┘           └─────────┼───────────┘
           │                                 │
           │         ┌──────────────────────┐│
           └────────>│   IBM MQ Queues      │<
                     │  Message Flow        │
                     └──────────────────────┘
```

## Instrumentation Strategy

### 1. CICS Transaction Monitoring

#### Transaction Types to Monitor

1. **Interactive Transactions**
   - Terminal I/O
   - Response time
   - User experience

2. **Bridge Transactions**
   - MQ message processing
   - Queue operations
   - Message flow

3. **Background Transactions**
   - Trigger-started
   - Interval control
   - Resource utilization

#### Key Metrics

```yaml
cics_transaction:
  metrics:
    - transaction_id
    - program_name
    - response_time
    - cpu_time
    - elapsed_time
    - terminal_id
    - user_id
    - start_time
    - end_time
    - return_code
    - abend_code
  
  custom_metrics:
    - exec_cics_calls
    - file_operations
    - ts_operations
    - td_operations
    - mq_operations
```

#### Sample Transaction Flow

```
User Input → CICS → Program → File/DB → MQ → Response
    │          │        │         │       │       │
    ├──────────┼────────┼─────────┼───────┼───────┤
    │          │        │         │       │       │
  Trace    Trace    Trace     Trace   Trace   Trace
  Entry    Entry    Entry     Entry   Entry   Entry
```

### 2. JES2 Batch Job Monitoring

#### Job Lifecycle

```
Submit → Queue → Execute → Complete → Output
   │       │        │          │         │
   ├───────┼────────┼──────────┼─────────┤
   │       │        │          │         │
 Trace   Trace   Trace      Trace     Trace
 Point   Point   Point      Point     Point
```

#### Key Metrics

```yaml
jes2_job:
  metrics:
    - job_name
    - job_number
    - job_class
    - user_id
    - submission_time
    - start_time
    - end_time
    - elapsed_time
    - cpu_time
    - step_count
    - return_code
    - abend_code
  
  step_metrics:
    - step_name
    - program_name
    - step_start_time
    - step_end_time
    - step_return_code
    - io_operations
    - spool_usage
```

### 3. MQ Message Flow Monitoring

#### Message Lifecycle

```
Producer → PUT → Queue → GET → Consumer
    │        │      │      │        │
    ├────────┼──────┼──────┼────────┤
    │        │      │      │        │
  Trace   Trace  Trace  Trace   Trace
  Entry   Entry  Entry  Entry   Entry
```

#### Key Metrics

```yaml
mq_operations:
  metrics:
    - queue_manager
    - queue_name
    - operation_type  # PUT, GET, BROWSE
    - message_id
    - correlation_id
    - message_length
    - persistence
    - priority
    - timestamp
    - completion_code
    - reason_code
    - response_time
  
  queue_metrics:
    - current_depth
    - max_depth
    - open_input_count
    - open_output_count
    - oldest_message_age
```

## Test Scenarios

### Scenario 1: Simple CICS Transaction

**Objective**: Monitor basic CICS transaction execution

**Steps**:

1. Start CICS:
   ```
   S CICS
   ```

2. Connect via TN3270 (localhost:3270)

3. Execute HELLO transaction:
   ```
   CESN          # Sign on
   HELO          # Run transaction
   CESF          # Sign off
   ```

**Expected Traces**:
- Transaction start
- Program load
- EXEC CICS SEND
- Transaction end

**Metrics to Verify**:
- Transaction response time < 100ms
- CPU time recorded
- No ABEND codes

### Scenario 2: CICS Transaction with Temporary Storage

**Objective**: Monitor CICS TS operations

**Steps**:

1. Execute TEST transaction:
   ```
   TEST
   ```

**Expected Traces**:
- Transaction start
- WRITEQ TS operation
- READQ TS operation
- Transaction end

**Metrics to Verify**:
- TS write duration
- TS read duration
- Total response time

### Scenario 3: CICS-MQ Message Send

**Objective**: Monitor end-to-end message flow from CICS to MQ

**Prerequisites**:
- MQ queue manager running
- TEST.QUEUE.1 defined
- MQSEND program installed

**Steps**:

1. Execute MQSEND transaction:
   ```
   MQSD
   ```

**Expected Traces**:
- Transaction start
- MQCONN (connect to MQM1)
- MQOPEN (open TEST.QUEUE.1)
- MQPUT (send message)
- MQCLOSE (close queue)
- MQDISC (disconnect)
- Transaction end

**Metrics to Verify**:
- MQCONN duration
- MQPUT duration
- Queue depth increased by 1
- Completion code = 0

**Verification**:
```mqsc
DISPLAY QLOCAL(TEST.QUEUE.1) CURDEPTH
```

### Scenario 4: Simple Batch Job

**Objective**: Monitor JES2 job execution

**Steps**:

1. Submit HELLO job:
   ```bash
   ./scripts/submit_jcl.sh jcl/HELLO.jcl
   ```

2. Monitor job:
   ```
   $D JOBS
   ```

**Expected Traces**:
- Job submission
- Job queue entry
- Job execution start
- Step execution (IEBGENER)
- Job completion

**Metrics to Verify**:
- Job execution time
- Step return code = 0
- Output generated

### Scenario 5: Multi-Step Batch Job

**Objective**: Monitor complex job with multiple steps

**Steps**:

1. Submit BATCHJOB:
   ```bash
   ./scripts/submit_jcl.sh jcl/BATCHJOB.jcl
   ```

**Expected Traces**:
- Job start
- Step 1: Create data (IEBGENER)
- Step 2: Sort data (SORT)
- Step 3: Print results (IEBGENER)
- Step 4: Notification (IEBGENER)
- Job end

**Metrics to Verify**:
- Total job time
- Individual step times
- Conditional execution
- Temporary dataset usage

### Scenario 6: Request-Reply Pattern via MQ

**Objective**: Monitor request-reply message flow

**Setup**:
1. Application A sends request to REQUEST queue
2. Application B processes and replies to REPLY queue
3. Application A receives reply

**Steps**:

1. Define programs for requester and responder
2. Start responder (listening on REQUEST queue)
3. Submit request via CICS or batch

**Expected Traces**:
- Request PUT (APP.REQUEST.QUEUE)
- Request GET (APP.REQUEST.QUEUE)
- Processing
- Reply PUT (APP.REPLY.QUEUE)
- Reply GET (APP.REPLY.QUEUE)

**Metrics to Verify**:
- End-to-end response time
- Processing time
- Message correlation
- Queue depths

### Scenario 7: High-Volume Transaction Load

**Objective**: Monitor performance under load

**Steps**:

1. Create test script to submit multiple transactions:
   ```bash
   for i in {1..100}; do
     echo "HELO" | nc localhost 3270
   done
   ```

**Metrics to Monitor**:
- Average response time
- Peak response time
- Transaction throughput (trans/sec)
- CPU utilization
- DSA/EDSA usage
- Task count

### Scenario 8: Error Handling

**Objective**: Monitor error conditions and ABENDs

**Test Cases**:

1. **Invalid Transaction**:
   ```
   XXXX  # Non-existent transaction
   ```
   Expected: ABEND APCT

2. **File Not Found**:
   Submit job with invalid dataset
   Expected: S001 ABEND

3. **Program Check**:
   Execute program with data exception
   Expected: S0C7 ABEND

**Metrics to Verify**:
- ABEND code captured
- Error message logged
- Transaction rolled back

### Scenario 9: Queue Monitoring

**Objective**: Monitor MQ queue health

**Test**:

1. Send multiple messages:
   ```bash
   for i in {1..50}; do
     echo "Test message $i" | /opt/mqm/samp/bin/amqsput TEST.QUEUE.1 MQM1
   done
   ```

2. Monitor queue depth

3. Retrieve messages

**Metrics to Monitor**:
- Queue depth over time
- Message age
- Queue full conditions
- PUT/GET rates

### Scenario 10: Cross-Component Flow

**Objective**: Trace flow across multiple components

**Scenario**:
User → CICS Transaction → Batch Job → MQ Message → Another CICS Transaction

**Steps**:

1. CICS transaction submits JCL job
2. Job processes data
3. Job sends MQ message
4. Message triggers CICS transaction
5. CICS transaction updates terminal

**Expected Trace**:
```
[CICS-1] Transaction START
  └─> [JES2] Job SUBMIT
       └─> [JES2] Step EXECUTE
            └─> [MQ] MQPUT
                 └─> [CICS-2] Transaction START (triggered)
                      └─> [CICS-2] Transaction END
```

## Instrumentation Code Examples

### COBOL - Custom Trace Points

```cobol
       WORKING-STORAGE SECTION.
       01  DYNATRACE-EVENT.
           05  DT-EVENT-TYPE    PIC X(20).
           05  DT-TIMESTAMP     PIC X(26).
           05  DT-METRIC-NAME   PIC X(50).
           05  DT-METRIC-VALUE  PIC 9(10)V99.
       
       PROCEDURE DIVISION.
      *    Start transaction trace
           MOVE 'TRANSACTION_START' TO DT-EVENT-TYPE.
           PERFORM LOG-DYNATRACE-EVENT.
           
      *    Your business logic here
           
      *    End transaction trace
           MOVE 'TRANSACTION_END' TO DT-EVENT-TYPE.
           PERFORM LOG-DYNATRACE-EVENT.
       
       LOG-DYNATRACE-EVENT.
      *    Call Dynatrace logging routine
           CALL 'DTLOG' USING DYNATRACE-EVENT.
```

### JCL - Monitoring Step

```jcl
//MONITOR  EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD *
DYNATRACE_METRIC:JOB_START:&JOBNAME:&SYSTIME
/*
//SYSUT2   DD DSN=DYNATRACE.METRICS,DISP=MOD
```

## Dashboards and Reports

### Recommended Dashboards

#### 1. CICS Performance Dashboard

- Transaction response time (avg, p95, p99)
- Transactions per second
- Active task count
- Storage utilization
- Top 10 transactions by volume
- Top 10 transactions by response time

#### 2. JES2 Job Dashboard

- Jobs submitted per hour
- Average job execution time
- Job success rate
- Failed jobs
- Queue depth
- Top 10 longest jobs

#### 3. MQ Message Flow Dashboard

- Messages per second (PUT/GET)
- Queue depths
- Average message processing time
- Dead letter queue count
- Channel status
- Queue manager health

#### 4. System Health Dashboard

- CPU utilization
- Memory usage
- DASD I/O rates
- Network throughput
- Error rates
- ABEND frequency

## Alerts and Thresholds

### Critical Alerts

```yaml
alerts:
  cics_high_response_time:
    condition: transaction_response_time > 1000ms
    severity: WARNING
    
  cics_abend:
    condition: abend_code != null
    severity: CRITICAL
    
  job_failure:
    condition: job_return_code > 4
    severity: ERROR
    
  queue_full:
    condition: queue_depth > (maxdepth * 0.9)
    severity: WARNING
    
  mq_failure:
    condition: mq_reason_code != 0
    severity: ERROR
    
  storage_critical:
    condition: dsa_usage > 90%
    severity: CRITICAL
```

## Performance Baselines

### Establish Baselines

Run each test scenario 10 times and record:

1. **CICS Transactions**:
   - HELLO: < 50ms (baseline)
   - TEST: < 100ms (baseline)
   - MQSD: < 200ms (baseline)

2. **Batch Jobs**:
   - HELLO: < 5 seconds
   - BATCHJOB: < 30 seconds

3. **MQ Operations**:
   - MQPUT: < 10ms
   - MQGET: < 5ms

## Troubleshooting Guide

### High Response Time

**Investigation**:
1. Check CPU usage
2. Check I/O wait time
3. Check MQ queue depths
4. Check network latency
5. Review program logic

**Resolution**:
- Optimize database queries
- Increase CICS MXT
- Tune MQ channels
- Review indexes

### Message Loss

**Investigation**:
1. Check dead letter queue
2. Review MQ logs
3. Check persistence settings
4. Verify transaction coordination

### Job Failures

**Investigation**:
1. Check JESMSGLG
2. Review SYSOUT
3. Check dataset availability
4. Verify JCL syntax

## Best Practices

1. **Always instrument**:
   - Transaction entry/exit
   - External calls (DB, MQ, files)
   - Error conditions
   - Business milestones

2. **Use correlation IDs** to track flows across components

3. **Set appropriate log levels** (INFO, WARN, ERROR)

4. **Monitor thresholds**, not just metrics

5. **Create runbooks** for common issues

6. **Test failure scenarios** regularly

7. **Maintain baseline metrics** for comparison

## Integration with Dynatrace

### OneAgent Installation

For real mainframe systems:

1. Download Dynatrace OneAgent for z/OS
2. Install on LPAR
3. Configure monitoring
4. Restart CICS regions

### Custom Extensions

Create custom extensions for:
- CICS transaction monitoring
- JES2 job tracking
- MQ message flow
- Custom metrics

### API Integration

Use Dynatrace API to:
- Send custom metrics
- Create synthetic monitors
- Generate reports
- Configure alerts

## Conclusion

This guide provides a comprehensive framework for testing and monitoring the Hercules mainframe environment with Dynatrace. Adjust scenarios and metrics based on your specific customer requirements.

## Next Steps

1. Execute all test scenarios
2. Establish performance baselines
3. Configure dashboards
4. Set up alerts
5. Create custom instrumentation
6. Document customer-specific flows
