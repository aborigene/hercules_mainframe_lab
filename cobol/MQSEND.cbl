       IDENTIFICATION DIVISION.
       PROGRAM-ID. MQSEND.
       AUTHOR. DYNATRACE LAB.
      *****************************************************************
      * CICS-MQ INTEGRATION TEST PROGRAM                             *
      * THIS PROGRAM SENDS A MESSAGE TO AN MQ QUEUE                  *
      *****************************************************************
       
       ENVIRONMENT DIVISION.
       
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-QUEUE-NAME       PIC X(48) VALUE 'TEST.QUEUE.1'.
       01  WS-MESSAGE-DATA     PIC X(100) VALUE
           'TEST MESSAGE FROM CICS TO MQ - DYNATRACE MONITORING'.
       01  WS-MESSAGE-LENGTH   PIC S9(9) COMP VALUE 100.
       01  WS-QMGR-NAME        PIC X(48) VALUE 'MQM1'.
       
      * MQ Options and Descriptors
       01  WS-MQOPEN-OPTIONS   PIC S9(9) COMP VALUE 16.
       01  WS-MQCLOSE-OPTIONS  PIC S9(9) COMP VALUE 0.
       01  WS-COMPCODE         PIC S9(9) COMP.
       01  WS-REASON           PIC S9(9) COMP.
       01  WS-HCONN            PIC S9(9) COMP.
       01  WS-HOBJ             PIC S9(9) COMP.
       
       01  WS-RESPONSE-MSG     PIC X(80).
       01  WS-ERROR-MSG        PIC X(80).
       
      * Message Descriptor
       01  MQMD.
           05  MQMD-STRUCID        PIC X(4) VALUE 'MD  '.
           05  MQMD-VERSION        PIC S9(9) COMP VALUE 2.
           05  MQMD-REPORT         PIC S9(9) COMP VALUE 0.
           05  MQMD-MSGTYPE        PIC S9(9) COMP VALUE 8.
           05  MQMD-EXPIRY         PIC S9(9) COMP VALUE -1.
           05  MQMD-FEEDBACK       PIC S9(9) COMP VALUE 0.
           05  MQMD-ENCODING       PIC S9(9) COMP VALUE 0.
           05  MQMD-CODEDCHARSETID PIC S9(9) COMP VALUE 0.
           05  MQMD-FORMAT        PIC X(8) VALUE 'MQSTR   '.
           05  MQMD-PRIORITY      PIC S9(9) COMP VALUE 0.
           05  MQMD-PERSISTENCE   PIC S9(9) COMP VALUE 1.
           05  MQMD-MSGID         PIC X(24).
           05  MQMD-CORRELID      PIC X(24).
           05  MQMD-BACKOUTCOUNT  PIC S9(9) COMP.
           05  MQMD-REPLYTOQ      PIC X(48).
           05  MQMD-REPLYTOQMGR   PIC X(48).
           05  MQMD-USERID        PIC X(12).
           05  MQMD-ACCOUNTINGTOKEN PIC X(32).
           05  MQMD-APPLIDENTITYDATA PIC X(32).
       
      * Put Message Options
       01  MQPMO.
           05  MQPMO-STRUCID      PIC X(4) VALUE 'PMO '.
           05  MQPMO-VERSION      PIC S9(9) COMP VALUE 2.
           05  MQPMO-OPTIONS      PIC S9(9) COMP VALUE 0.
           05  MQPMO-TIMEOUT      PIC S9(9) COMP VALUE -1.
           05  MQPMO-CONTEXT      PIC S9(9) COMP VALUE 0.
       
       PROCEDURE DIVISION.
       MAIN-LOGIC.
      *    CONNECT TO MQ
           PERFORM CONNECT-TO-MQ.
           
           IF WS-COMPCODE = 0 THEN
      *        OPEN QUEUE
               PERFORM OPEN-QUEUE
               
               IF WS-COMPCODE = 0 THEN
      *            PUT MESSAGE
                   PERFORM PUT-MESSAGE
                   
      *            CLOSE QUEUE
                   PERFORM CLOSE-QUEUE
               END-IF
               
      *        DISCONNECT FROM MQ
               PERFORM DISCONNECT-FROM-MQ
           END-IF.
           
      *    DISPLAY RESULT
           PERFORM DISPLAY-RESULT.
           
      *    RETURN TO CICS
           EXEC CICS RETURN
           END-EXEC.
           
           STOP RUN.
       
       CONNECT-TO-MQ.
           CALL 'MQCONN' USING WS-QMGR-NAME
                               WS-HCONN
                               WS-COMPCODE
                               WS-REASON.
       
       OPEN-QUEUE.
           CALL 'MQOPEN' USING WS-HCONN
                               WS-QUEUE-NAME
                               WS-MQOPEN-OPTIONS
                               WS-HOBJ
                               WS-COMPCODE
                               WS-REASON.
       
       PUT-MESSAGE.
           CALL 'MQPUT' USING WS-HCONN
                              WS-HOBJ
                              MQMD
                              MQPMO
                              WS-MESSAGE-LENGTH
                              WS-MESSAGE-DATA
                              WS-COMPCODE
                              WS-REASON.
       
       CLOSE-QUEUE.
           CALL 'MQCLOSE' USING WS-HCONN
                                WS-HOBJ
                                WS-MQCLOSE-OPTIONS
                                WS-COMPCODE
                                WS-REASON.
       
       DISCONNECT-FROM-MQ.
           CALL 'MQDISC' USING WS-HCONN
                               WS-COMPCODE
                               WS-REASON.
       
       DISPLAY-RESULT.
           IF WS-COMPCODE = 0 THEN
               STRING 'MQ MESSAGE SENT SUCCESSFULLY TO '
                      WS-QUEUE-NAME
                      INTO WS-RESPONSE-MSG
               END-STRING
           ELSE
               STRING 'MQ ERROR - COMPCODE: '
                      WS-COMPCODE
                      ' REASON: '
                      WS-REASON
                      INTO WS-ERROR-MSG
               END-STRING
               MOVE WS-ERROR-MSG TO WS-RESPONSE-MSG
           END-IF.
           
           EXEC CICS SEND
                TEXT FROM(WS-RESPONSE-MSG)
                LENGTH(80)
                ERASE
           END-EXEC.
