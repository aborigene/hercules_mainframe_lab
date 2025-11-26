//HELLO    JOB (ACCT),'HELLO WORLD JOB',
//             CLASS=A,MSGCLASS=A,NOTIFY=&SYSUID
//*****************************************************************
//* SIMPLE HELLO WORLD JCL JOB                                   *
//* PURPOSE: TEST JES2 JOB SUBMISSION AND EXECUTION              *
//*****************************************************************
//STEP1    EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD *
HELLO FROM JES2 - DYNATRACE MONITORING TEST
THIS IS A SIMPLE BATCH JOB FOR TESTING
JOB STARTED AT: &SYSTIME
JOB DATE: &SYSDATE
/*
//SYSUT2   DD SYSOUT=*
//
