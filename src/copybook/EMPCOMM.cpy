      *--------------------------------------------------------------*
      *  EMPCOMM - COMMUNICATION AREA FOR EMPLOYEE SYSTEM           *
      *  USED WITH DFHCOMMAREA FOR PSEUDO-CONVERSATIONAL DESIGN     *
      *--------------------------------------------------------------*
       01  WS-COMMAREA.
           05  CA-PROCESS-FLAG     PIC X(01).
               88  CA-FIRST-TIME       VALUE 'F'.
               88  CA-MENU-RETURN      VALUE 'M'.
               88  CA-ADD-PROCESS      VALUE 'A'.
               88  CA-INQ-PROCESS      VALUE 'I'.
               88  CA-UPD-PROCESS      VALUE 'U'.
               88  CA-DEL-PROCESS      VALUE 'D'.
               88  CA-DEL-CONFIRM      VALUE 'C'.
           05  CA-EMP-ID           PIC X(06).
           05  CA-PREV-MAP         PIC X(07).
           05  CA-RETURN-CODE      PIC 9(02).
           05  FILLER              PIC X(34).
