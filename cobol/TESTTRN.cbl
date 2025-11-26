       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTTRN.
       AUTHOR. DYNATRACE LAB.
      *****************************************************************
      * CICS TEST TRANSACTION PROGRAM                                *
      * PERFORMS BASIC OPERATIONS FOR MONITORING                     *
      *****************************************************************
       
       ENVIRONMENT DIVISION.
       
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TRANSACTION-ID   PIC X(4).
       01  WS-TERMINAL-ID      PIC X(4).
       01  WS-USER-ID          PIC X(8).
       01  WS-PROGRAM-NAME     PIC X(8).
       01  WS-COUNTER          PIC 9(5) VALUE 0.
       01  WS-DISPLAY-LINE     PIC X(79).
       01  WS-RESPONSE         PIC S9(8) COMP.
       
       01  WS-TEMP-STORAGE.
           05  WS-TS-QUEUE     PIC X(8) VALUE 'TSQUEUE1'.
           05  WS-TS-ITEM      PIC S9(4) COMP VALUE 1.
           05  WS-TS-DATA      PIC X(80).
       
       PROCEDURE DIVISION.
       MAIN-LOGIC.
      *    GET CURRENT TRANSACTION INFO
           EXEC CICS ASSIGN
                TRANSID(WS-TRANSACTION-ID)
                TERMINAL(WS-TERMINAL-ID)
                USERID(WS-USER-ID)
                PROGRAM(WS-PROGRAM-NAME)
           END-EXEC.
           
      *    INCREMENT COUNTER
           ADD 1 TO WS-COUNTER.
           
      *    WRITE TO TEMPORARY STORAGE
           MOVE 'TEST DATA FOR DYNATRACE MONITORING' TO WS-TS-DATA.
           EXEC CICS WRITEQ TS
                QUEUE(WS-TS-QUEUE)
                FROM(WS-TS-DATA)
                LENGTH(80)
                ITEM(WS-TS-ITEM)
           END-EXEC.
           
      *    READ FROM TEMPORARY STORAGE
           EXEC CICS READQ TS
                QUEUE(WS-TS-QUEUE)
                INTO(WS-TS-DATA)
                LENGTH(80)
                ITEM(WS-TS-ITEM)
           END-EXEC.
           
      *    FORMAT DISPLAY MESSAGE
           STRING 'TRAN: ' WS-TRANSACTION-ID
                  ' TERM: ' WS-TERMINAL-ID
                  ' USER: ' WS-USER-ID
                  ' COUNT: ' WS-COUNTER
                  INTO WS-DISPLAY-LINE
           END-STRING.
           
      *    SEND TO TERMINAL
           EXEC CICS SEND
                TEXT FROM(WS-DISPLAY-LINE)
                LENGTH(79)
                ERASE
           END-EXEC.
           
      *    RETURN TO CICS
           EXEC CICS RETURN
           END-EXEC.
           
           STOP RUN.
