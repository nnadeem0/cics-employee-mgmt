      *--------------------------------------------------------------*
      *  EMPREC - EMPLOYEE VSAM RECORD LAYOUT                       *
      *  FILE   : EMPFILE (KSDS)                                    *
      *  KEY    : EMP-ID (6 BYTES)                                  *
      *  RECLEN : 120 BYTES                                         *
      *--------------------------------------------------------------*
       01  EMPLOYEE-RECORD.
           05  EMP-ID              PIC X(06).
           05  EMP-NAME            PIC X(30).
           05  EMP-DEPARTMENT      PIC X(20).
           05  EMP-DESIGNATION     PIC X(20).
           05  EMP-SALARY          PIC 9(08)V99.
           05  EMP-JOIN-DATE       PIC X(10).
           05  EMP-STATUS          PIC X(08).
           05  FILLER              PIC X(14).
