       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       AUTHOR. DYNATRACE LAB.
      *****************************************************************
      * SIMPLE CICS HELLO WORLD PROGRAM                              *
      * THIS PROGRAM DISPLAYS A WELCOME MESSAGE                      *
      *****************************************************************
       
       ENVIRONMENT DIVISION.
       
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MESSAGE          PIC X(50) VALUE
           'HELLO FROM CICS - DYNATRACE MONITORING TEST'.
       01  WS-RESPONSE         PIC S9(8) COMP.
       01  WS-CURRENT-TIME.
           05  WS-HOURS        PIC 99.
           05  WS-MINUTES      PIC 99.
           05  WS-SECONDS      PIC 99.
       01  WS-DISPLAY-MSG      PIC X(80).
       
       PROCEDURE DIVISION.
       MAIN-LOGIC.
      *    GET CURRENT TIME
           EXEC CICS ASKTIME
                ABSTIME(WS-CURRENT-TIME)
           END-EXEC.
           
      *    FORMAT DISPLAY MESSAGE
           STRING 'TIME: ' DELIMITED BY SIZE
                  WS-HOURS ':' WS-MINUTES ':' WS-SECONDS
                  DELIMITED BY SIZE
                  ' - ' DELIMITED BY SIZE
                  WS-MESSAGE DELIMITED BY SIZE
                  INTO WS-DISPLAY-MSG
           END-STRING.
           
      *    SEND MESSAGE TO TERMINAL
           EXEC CICS SEND
                TEXT FROM(WS-DISPLAY-MSG)
                LENGTH(80)
                ERASE
           END-EXEC.
           
      *    RETURN TO CICS
           EXEC CICS RETURN
           END-EXEC.
           
           STOP RUN.
