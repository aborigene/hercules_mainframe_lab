# IBM MQ Setup and Integration Guide

## Overview

This guide covers the setup of IBM MQ (WebSphere MQ) and its integration with CICS in the Hercules mainframe environment.

## Architecture

```
┌─────────────────────────────────────────┐
│            CICS Region                  │
│  ┌────────────────────────────────┐     │
│  │  Application Programs          │     │
│  │  (MQSEND, MQRECV)             │     │
│  └──────────┬─────────────────────┘     │
│             │                            │
│  ┌──────────▼─────────────────────┐     │
│  │  CICS-MQ Bridge                │     │
│  └──────────┬─────────────────────┘     │
└─────────────┼──────────────────────────┘
              │
              │ MQ API Calls
              │
┌─────────────▼──────────────────────────┐
│        MQ Queue Manager (MQM1)         │
├────────────────────────────────────────┤
│  Queues:                               │
│  - TEST.QUEUE.1                        │
│  - APP.REQUEST.QUEUE                   │
│  - APP.REPLY.QUEUE                     │
│  - CICS.BRIDGE.QUEUE                   │
│  - SYSTEM.DEAD.LETTER.QUEUE            │
└────────────────────────────────────────┘
```

## MQ Components

### Queue Manager (MQM1)

The queue manager is the primary MQ component that:
- Manages queues
- Routes messages
- Handles persistence
- Manages transactions

### Queues

Types of queues:
- **Local Queue**: Physical queue on this queue manager
- **Remote Queue**: Queue on another queue manager
- **Alias Queue**: Alternative name for another queue
- **Model Queue**: Template for dynamic queues

## Installation and Setup

### 1. Start Queue Manager

For the Hercules environment, MQ should be integrated into the MVS system.

On a real mainframe:

```
START QMGR=MQM1
```

### 2. Configure Queue Manager

Using MQSC (MQ Script Commands):

```bash
# Connect to the container
docker exec -it hercules_mvs bash

# Run MQSC
runmqsc MQM1
```

### 3. Define Queues

```mqsc
* Define test queue
DEFINE QLOCAL(TEST.QUEUE.1) +
       DESCR('Test Queue for CICS') +
       MAXDEPTH(5000) +
       DEFPSIST(YES) +
       USAGE(NORMAL)

* Define request queue
DEFINE QLOCAL(APP.REQUEST.QUEUE) +
       DESCR('Application Request Queue') +
       MAXDEPTH(5000) +
       DEFPSIST(YES)

* Define reply queue
DEFINE QLOCAL(APP.REPLY.QUEUE) +
       DESCR('Application Reply Queue') +
       MAXDEPTH(5000) +
       DEFPSIST(YES)

* Define error queue
DEFINE QLOCAL(APP.ERROR.QUEUE) +
       DESCR('Error Queue') +
       MAXDEPTH(5000) +
       DEFPSIST(YES)

* Define CICS bridge queue
DEFINE QLOCAL(CICS.BRIDGE.QUEUE) +
       DESCR('CICS Bridge Queue') +
       MAXDEPTH(5000) +
       TRIGGER +
       TRIGTYPE(FIRST) +
       TRIGDPTH(1) +
       PROCESS(CICS.BRIDGE.PROCESS)

* Define dead letter queue
DEFINE QLOCAL(SYSTEM.DEAD.LETTER.QUEUE) +
       DESCR('Dead Letter Queue') +
       MAXDEPTH(5000)

* Define server connection channel
DEFINE CHANNEL(SYSTEM.DEF.SVRCONN) +
       CHLTYPE(SVRCONN) +
       DESCR('Default Server Connection') +
       MAXMSGL(4194304)

* Set dead letter queue for queue manager
ALTER QMGR DEADQ(SYSTEM.DEAD.LETTER.QUEUE)
```

### 4. Configure Security (Development)

For testing, disable channel authentication:

```mqsc
* Disable CHLAUTH (development only!)
ALTER QMGR CHLAUTH(DISABLED)

* Set connection authentication
ALTER QMGR CONNAUTH(' ')

* Refresh security
REFRESH SECURITY TYPE(CONNAUTH)
```

**⚠️ Warning**: Only use these settings in development environments!

## CICS-MQ Integration

### 1. Configure CICS for MQ

Update CICS SIT parameters (in `config/cics.conf`):

```
MQCONN=YES
INITPARM=MQM1
```

### 2. Define MQ Connection in CICS

Using CEDA:

```
CEDA DEFINE CONNECTION(MQM1) +
     GROUP(MQGRP) +
     PROTOCOL(MQ) +
     QMGRNAME(MQM1) +
     STATUS(ENABLED)

CEDA INSTALL CONNECTION(MQM1)
```

### 3. Define MQ Queues in CICS

```
CEDA DEFINE MQQUEUE(TESTQ1) +
     GROUP(MQGRP) +
     QUEUE(TEST.QUEUE.1) +
     QMGR(MQM1)

CEDA DEFINE MQQUEUE(REQQ) +
     GROUP(MQGRP) +
     QUEUE(APP.REQUEST.QUEUE) +
     QMGR(MQM1)

CEDA DEFINE MQQUEUE(REPQ) +
     GROUP(MQGRP) +
     QUEUE(APP.REPLY.QUEUE) +
     QMGR(MQM1)

CEDA INSTALL GROUP(MQGRP)
```

## Testing CICS-MQ Integration

### Method 1: Using MQSEND Program

1. Compile `MQSEND.cbl`:
   ```bash
   ./scripts/submit_jcl.sh jcl/COMPILE.jcl
   ```

2. Define transaction in CICS:
   ```
   CEDA DEFINE TRANSACTION(MQSD) +
        GROUP(TESTGRP) +
        PROGRAM(MQSEND)
   CEDA INSTALL TRANSACTION(MQSD)
   ```

3. Run transaction:
   ```
   MQSD
   ```

4. Expected output:
   ```
   MQ MESSAGE SENT SUCCESSFULLY TO TEST.QUEUE.1
   ```

### Method 2: Using CICS Supplied Transactions

#### CKQC - Define Queue Connection

```
CKQC
```

Then define queue connection settings.

#### CKBR - Browse Messages

```
CKBR
Queue Name: TEST.QUEUE.1
```

### Method 3: Using MQ Sample Programs

```
CSQUTIL
```

## MQ Commands

### Display Queue Information

```mqsc
DISPLAY QLOCAL(TEST.QUEUE.1)
DISPLAY QLOCAL(*) WHERE(CURDEPTH GT 0)
```

### Display Queue Manager Status

```mqsc
DISPLAY QMGR
DISPLAY QMSTATUS
```

### Display Channel Status

```mqsc
DISPLAY CHANNEL(*)
DISPLAY CHSTATUS(*)
```

### Clear Queue

```mqsc
CLEAR QLOCAL(TEST.QUEUE.1)
```

### Delete Queue

```mqsc
DELETE QLOCAL(TEST.QUEUE.1)
```

## Message Operations

### Put Message to Queue

Using `amqsput`:

```bash
/opt/mqm/samp/bin/amqsput TEST.QUEUE.1 MQM1
```

Type message and press Enter twice.

### Get Message from Queue

Using `amqsget`:

```bash
/opt/mqm/samp/bin/amqsget TEST.QUEUE.1 MQM1
```

### Browse Messages

Using `amqsbcg`:

```bash
/opt/mqm/samp/bin/amqsbcg TEST.QUEUE.1 MQM1
```

## Request-Reply Pattern

### Setup

1. Define request and reply queues (already defined above)
2. Create programs for request and reply

### Example Flow

```
Application A              MQ               Application B
    │                      │                     │
    │──PUT(request)───────>│                     │
    │  ReplyToQ=REP.Q      │                     │
    │  CorrelId=X          │                     │
    │                      │──GET─────────────>  │
    │                      │                     │
    │                      │<─PUT(reply)────────│
    │                      │  CorrelId=X        │
    │<──GET(reply)─────────│                     │
    │  CorrelId=X          │                     │
```

## Triggering

### Configure Trigger Monitor

1. Define process:
   ```mqsc
   DEFINE PROCESS(CICS.BRIDGE.PROCESS) +
          APPLTYPE(CICS) +
          APPLICID(CICSPROD)
   ```

2. Define triggered queue:
   ```mqsc
   ALTER QLOCAL(CICS.BRIDGE.QUEUE) +
         TRIGGER +
         TRIGTYPE(FIRST) +
         TRIGDPTH(1) +
         PROCESS(CICS.BRIDGE.PROCESS) +
         INITQ(SYSTEM.CICS.INITIATION.QUEUE)
   ```

3. Start trigger monitor in CICS:
   ```
   CEMT S TRIGGER START
   ```

## Persistence and Recovery

### Message Persistence

Messages can be:
- **Persistent**: Survive queue manager restart
- **Non-persistent**: Lost on restart

Set in program:

```cobol
MOVE 1 TO MQMD-PERSISTENCE.  *> Persistent
MOVE 0 TO MQMD-PERSISTENCE.  *> Non-persistent
```

### Transaction Coordination

CICS and MQ can coordinate transactions:

```cobol
EXEC CICS SYNCPOINT END-EXEC.
```

This commits both CICS and MQ updates.

## Monitoring MQ

### Queue Depths

```mqsc
DISPLAY QLOCAL(*) CURDEPTH MAXDEPTH
```

### Monitor Channels

```mqsc
DISPLAY CHSTATUS(*) SUBSTATE
```

### Display Connections

```mqsc
DISPLAY CONN(*) TYPE(CONN)
```

### MQ Error Logs

Check:
- `/var/mqm/qmgrs/MQM1/errors/AMQERR01.LOG`
- `/var/mqm/errors/AMQERR01.LOG`

## Dynatrace Integration Points

### What to Monitor

1. **Message Flow**
   - Messages PUT to queues
   - Messages GET from queues
   - Message processing time
   - End-to-end message flow (CICS → MQ → Target)

2. **Queue Metrics**
   - Queue depth (current messages)
   - Queue depth trending
   - Age of oldest message
   - Queue full events

3. **Performance**
   - MQPUT duration
   - MQGET duration
   - Queue manager CPU usage
   - Channel activity

4. **Errors**
   - Failed PUT/GET operations
   - Poison messages (retry count)
   - Dead letter queue messages
   - Channel failures

5. **CICS-MQ Integration**
   - Bridge transaction performance
   - Connection failures
   - Syncpoint activity

### Instrumentation Points

Instrument these MQ API calls:
- `MQCONN` / `MQCONNX` - Connect to queue manager
- `MQOPEN` - Open queue
- `MQPUT` / `MQPUT1` - Put message
- `MQGET` - Get message
- `MQINQ` - Inquire queue attributes
- `MQCLOSE` - Close queue
- `MQDISC` - Disconnect

### Sample Monitoring Queries

```
# Queue depth over time
SELECT queue_name, current_depth, timestamp
FROM mq_queue_stats
WHERE queue_manager = 'MQM1'

# Message processing duration
SELECT AVG(processing_time), COUNT(*)
FROM mq_operations
WHERE operation = 'MQGET'
  AND queue_name = 'TEST.QUEUE.1'
  AND timestamp > NOW() - 1 HOUR
```

## Troubleshooting

### Connection Issues

**Symptom**: CICS cannot connect to MQ

**Checks**:
1. Queue manager running:
   ```
   dspmq
   ```
2. CICS connection defined:
   ```
   CEMT I CONN(MQM1)
   ```
3. MQ listener active:
   ```mqsc
   DISPLAY LISTENER(*)
   ```

### Reason Codes

Common MQ reason codes:

- **2000 (MQRC_NOT_OPEN_FOR_OUTPUT)**: Queue not opened for PUT
- **2003 (MQRC_OBJECT_CHANGED)**: Queue definition changed
- **2009 (MQRC_CONNECTION_BROKEN)**: Connection to QM lost
- **2033 (MQRC_NO_MSG_AVAILABLE)**: No message on queue (GET)
- **2053 (MQRC_Q_FULL)**: Queue is full
- **2085 (MQRC_UNKNOWN_OBJECT_NAME)**: Queue not found
- **2195 (MQRC_UNEXPECTED_ERROR)**: Unexpected error

### Queue Full

```mqsc
* Increase queue depth
ALTER QLOCAL(TEST.QUEUE.1) MAXDEPTH(10000)

* Or clear old messages
CLEAR QLOCAL(TEST.QUEUE.1)
```

### Dead Letter Queue Messages

Browse DLQ:

```bash
/opt/mqm/samp/bin/amqsbcg SYSTEM.DEAD.LETTER.QUEUE MQM1
```

Analyze DLQ header for reason.

## Configuration Files

- **MQ Config**: `config/mq.conf`
- **MQSC Commands**: Run via `runmqsc MQM1`
- **CICS-MQ Settings**: `config/cics.conf`

## Best Practices

1. **Always define a dead letter queue**
2. **Set appropriate message persistence**
3. **Use correlation IDs for request-reply**
4. **Monitor queue depths**
5. **Handle poison messages**
6. **Use transactions for data consistency**
7. **Set message expiry to prevent queue buildup**
8. **Log all MQ errors**

## Sample MQSC Script

Create `mq-setup.mqsc`:

```mqsc
* Queue Manager Configuration
ALTER QMGR DEADQ(SYSTEM.DEAD.LETTER.QUEUE)
ALTER QMGR MAXMSGL(4194304)

* Define Queues
DEFINE QLOCAL(TEST.QUEUE.1) MAXDEPTH(5000) DEFPSIST(YES)
DEFINE QLOCAL(APP.REQUEST.QUEUE) MAXDEPTH(5000) DEFPSIST(YES)
DEFINE QLOCAL(APP.REPLY.QUEUE) MAXDEPTH(5000) DEFPSIST(YES)
DEFINE QLOCAL(SYSTEM.DEAD.LETTER.QUEUE) MAXDEPTH(5000)

* Define Channel
DEFINE CHANNEL(SYSTEM.DEF.SVRCONN) CHLTYPE(SVRCONN) MAXMSGL(4194304)

* Security (development only)
ALTER QMGR CHLAUTH(DISABLED)
REFRESH SECURITY TYPE(CONNAUTH)

END
```

Run:

```bash
runmqsc MQM1 < mq-setup.mqsc
```

## Next Steps

1. Test CICS-MQ integration with provided samples
2. Create custom MQ-enabled transactions
3. Set up Dynatrace monitoring: `DYNATRACE_TESTING.md`
4. Configure message persistence strategy
5. Implement error handling and DLQ processing

## Resources

- [IBM MQ Documentation](https://www.ibm.com/docs/en/ibm-mq/)
- [CICS-MQ Integration](https://www.ibm.com/docs/en/cics-ts/latest?topic=support-mq-cics-bridge)
- [MQ Reason Codes](https://www.ibm.com/docs/en/ibm-mq/latest?topic=codes-reason-mqrc)
