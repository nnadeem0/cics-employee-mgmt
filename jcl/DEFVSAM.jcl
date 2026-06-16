//DEFVSAM  JOB (ACCT),'DEFINE EMPFILE',
//         CLASS=A,MSGCLASS=X,NOTIFY=&SYSUID
//*=============================================================*
//*  JCL TO DEFINE VSAM KSDS FILE FOR EMPLOYEE MANAGEMENT       *
//*  CLUSTER : EMPFILE                                          *
//*  KEY     : EMP-ID (6 BYTES, OFFSET 0)                       *
//*  RECSIZE : 120 BYTES (FIXED)                                *
//*  AUTHOR  : NEHA NADEEM                                      *
//*=============================================================*
//*
//*--- DELETE EXISTING CLUSTER (IF ANY) ---
//STEP01  EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DELETE USERID.EMPLOYEE.KSDS.FILE -
         CLUSTER -
         PURGE
  SET MAXCC=0
/*
//*
//*--- DEFINE NEW KSDS CLUSTER ---
//STEP02  EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DEFINE CLUSTER -
         (NAME(USERID.EMPLOYEE.KSDS.FILE) -
          INDEXED -
          RECSZ(120 120) -
          KEYS(6 0) -
          FSPC(20 10) -
          SHR(2 3) -
          SPEED) -
         DATA -
         (NAME(USERID.EMPLOYEE.KSDS.DATA) -
          CYLINDERS(5 2) -
          CISZ(4096)) -
         INDEX -
         (NAME(USERID.EMPLOYEE.KSDS.INDEX) -
          CYLINDERS(1 1) -
          CISZ(2048))
/*
//*
//*--- LOAD INITIAL SAMPLE DATA ---
//STEP03  EXEC PGM=IDCAMS
//INFILE   DD  *
100001JOHN DOE                      IT DEPARTMENT         SOFTWARE ENGINEER   0007500025/01/2020ACTIVE  
100002SARAH AHMED                   FINANCE               SENIOR ANALYST      0006500015/03/2019ACTIVE  
100003MICHAEL CHEN                  HR DEPARTMENT          HR MANAGER          0008500001/06/2018ACTIVE  
/*
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  REPRO INFILE(INFILE) -
        OUTDATASET(USERID.EMPLOYEE.KSDS.FILE)
/*
