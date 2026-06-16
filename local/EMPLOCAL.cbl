       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPLOCAL.
      *===============================================================*
      *  EMPLOCAL - EMPLOYEE MANAGEMENT SYSTEM (LOCAL VERSION)        *
      *  AUTHOR  : NEHA NADEEM                                       *
      *                                                               *
      *  DESCRIPTION:                                                 *
      *    LOCAL CONSOLE VERSION OF THE CICS EMPLOYEE MANAGEMENT      *
      *    SYSTEM. USES STANDARD COBOL INDEXED FILE I/O INSTEAD       *
      *    OF EXEC CICS COMMANDS. SAME BUSINESS LOGIC AND RECORD      *
      *    LAYOUT AS THE CICS VERSION (EMPMAIN.CBL).                  *
      *                                                               *
      *  FILE: EMPLOYEE.DAT (INDEXED/ISAM, KEY = EMP-ID)             *
      *                                                               *
      *  OPERATIONS:                                                  *
      *    1. ADD NEW EMPLOYEE                                        *
      *    2. INQUIRE EMPLOYEE RECORD                                 *
      *    3. UPDATE EMPLOYEE RECORD                                  *
      *    4. DELETE EMPLOYEE RECORD                                  *
      *    5. DISPLAY ALL RECORDS                                     *
      *    6. EXIT                                                    *
      *===============================================================*
      *
       ENVIRONMENT DIVISION.
      *
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EMPLOYEE-FILE
               ASSIGN TO "employee.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EMP-ID
               FILE STATUS IS WS-FILE-STATUS.
      *
       DATA DIVISION.
      *
       FILE SECTION.
       FD  EMPLOYEE-FILE.
       01  EMPLOYEE-RECORD.
           05  EMP-ID              PIC X(06).
           05  EMP-NAME            PIC X(30).
           05  EMP-DEPARTMENT      PIC X(20).
           05  EMP-DESIGNATION     PIC X(20).
           05  EMP-SALARY          PIC 9(08)V99.
           05  EMP-JOIN-DATE       PIC X(10).
           05  EMP-STATUS          PIC X(08).
           05  FILLER              PIC X(14).
      *
       WORKING-STORAGE SECTION.
      *
       01  WS-FILE-STATUS          PIC X(02).
           88  WS-SUCCESS              VALUE '00'.
           88  WS-DUP-KEY             VALUE '22'.
           88  WS-REC-NOT-FOUND       VALUE '23'.
           88  WS-END-OF-FILE         VALUE '10'.
      *
       01  WS-OPTION               PIC 9(01).
       01  WS-CONFIRM              PIC X(01).
       01  WS-CONTINUE             PIC X(01).
       01  WS-EOF-FLAG             PIC X(01) VALUE 'N'.
           88  WS-EOF                  VALUE 'Y'.
           88  WS-NOT-EOF              VALUE 'N'.
       01  WS-FILE-OPEN-FLAG       PIC X(01) VALUE 'N'.
      *
      *--- INPUT FIELDS ---
       01  WS-INP-ID               PIC X(06).
       01  WS-INP-NAME             PIC X(30).
       01  WS-INP-DEPT             PIC X(20).
       01  WS-INP-DESG             PIC X(20).
       01  WS-INP-SALARY           PIC X(10).
       01  WS-INP-DATE             PIC X(10).
       01  WS-INP-STATUS           PIC X(08).
      *
      *--- DISPLAY FIELDS ---
       01  WS-DISP-SALARY          PIC Z,ZZZ,ZZ9.99.
       01  WS-SALARY-NUM           PIC 9(08)V99.
      *
      *--- RECORD COUNTER ---
       01  WS-REC-COUNT            PIC 9(04) VALUE 0.
      *
      *--- SEPARATOR LINE ---
       01  WS-SEP-LINE             PIC X(60) VALUE ALL '='.
       01  WS-DASH-LINE            PIC X(60) VALUE ALL '-'.
      *
       PROCEDURE DIVISION.
      *
      *===============================================================*
      *  0000 - MAIN CONTROL                                         *
      *===============================================================*
       0000-MAIN-CONTROL.
      *
           PERFORM 0100-OPEN-FILE
      *
           IF WS-FILE-STATUS NOT = '00'
              AND WS-FILE-STATUS NOT = '05'
               DISPLAY ' '
               DISPLAY '*** ERROR OPENING FILE. STATUS: '
                   WS-FILE-STATUS
               DISPLAY '*** FILE WILL BE CREATED ON FIRST ADD'
               DISPLAY ' '
           END-IF
      *
           PERFORM 1000-PROCESS-MENU
               UNTIL WS-OPTION = 6
      *
           PERFORM 0200-CLOSE-FILE
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '  EMPLOYEE SYSTEM ENDED. THANK YOU.'
           DISPLAY WS-SEP-LINE
      *
           STOP RUN.
      *
      *--- OPEN FILE ---
       0100-OPEN-FILE.
           OPEN I-O EMPLOYEE-FILE
           IF WS-FILE-STATUS = '35'
               OPEN OUTPUT EMPLOYEE-FILE
               CLOSE EMPLOYEE-FILE
               OPEN I-O EMPLOYEE-FILE
           END-IF
           MOVE 'Y' TO WS-FILE-OPEN-FLAG.
      *
      *--- CLOSE FILE ---
       0200-CLOSE-FILE.
           IF WS-FILE-OPEN-FLAG = 'Y'
               CLOSE EMPLOYEE-FILE
               MOVE 'N' TO WS-FILE-OPEN-FLAG
           END-IF.
      *
      *===============================================================*
      *  1000 - DISPLAY MENU AND GET OPTION                          *
      *===============================================================*
       1000-PROCESS-MENU.
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '       *** EMPLOYEE MANAGEMENT SYSTEM ***'
           DISPLAY WS-SEP-LINE
           DISPLAY ' '
           DISPLAY '         1. ADD NEW EMPLOYEE'
           DISPLAY '         2. INQUIRE EMPLOYEE RECORD'
           DISPLAY '         3. UPDATE EMPLOYEE RECORD'
           DISPLAY '         4. DELETE EMPLOYEE RECORD'
           DISPLAY '         5. DISPLAY ALL RECORDS'
           DISPLAY '         6. EXIT'
           DISPLAY ' '
           DISPLAY WS-DASH-LINE
           DISPLAY '  ENTER OPTION (1-6): ' WITH NO ADVANCING
           ACCEPT WS-OPTION
      *
           EVALUATE WS-OPTION
               WHEN 1
                   PERFORM 2000-ADD-EMPLOYEE
               WHEN 2
                   PERFORM 3000-INQUIRE-EMPLOYEE
               WHEN 3
                   PERFORM 4000-UPDATE-EMPLOYEE
               WHEN 4
                   PERFORM 5000-DELETE-EMPLOYEE
               WHEN 5
                   PERFORM 6000-DISPLAY-ALL
               WHEN 6
                   CONTINUE
               WHEN OTHER
                   DISPLAY ' '
                   DISPLAY '  *** INVALID OPTION. ENTER 1-6. ***'
           END-EVALUATE.
      *
      *===============================================================*
      *  2000 - ADD NEW EMPLOYEE                                     *
      *===============================================================*
       2000-ADD-EMPLOYEE.
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '       *** ADD NEW EMPLOYEE ***'
           DISPLAY WS-SEP-LINE
           DISPLAY ' '
      *
      *    GET EMPLOYEE ID
           DISPLAY '  EMPLOYEE ID    (6 DIGITS) : '
               WITH NO ADVANCING
           ACCEPT WS-INP-ID
      *
      *    VALIDATE - ID MUST NOT BE EMPTY
           IF WS-INP-ID = SPACES
               DISPLAY '  *** EMPLOYEE ID IS REQUIRED. ***'
               GO TO 2000-EXIT
           END-IF
      *
      *    CHECK IF RECORD ALREADY EXISTS
           MOVE WS-INP-ID TO EMP-ID
           READ EMPLOYEE-FILE
               INVALID KEY CONTINUE
               NOT INVALID KEY
                   DISPLAY '  *** EMPLOYEE ID '
                       WS-INP-ID ' ALREADY EXISTS. ***'
                   GO TO 2000-EXIT
           END-READ
      *
      *    GET REMAINING FIELDS
           DISPLAY '  EMPLOYEE NAME  (30 CHARS) : '
               WITH NO ADVANCING
           ACCEPT WS-INP-NAME
      *
           IF WS-INP-NAME = SPACES
               DISPLAY '  *** EMPLOYEE NAME IS REQUIRED. ***'
               GO TO 2000-EXIT
           END-IF
      *
           DISPLAY '  DEPARTMENT     (20 CHARS) : '
               WITH NO ADVANCING
           ACCEPT WS-INP-DEPT
      *
           IF WS-INP-DEPT = SPACES
               DISPLAY '  *** DEPARTMENT IS REQUIRED. ***'
               GO TO 2000-EXIT
           END-IF
      *
           DISPLAY '  DESIGNATION    (20 CHARS) : '
               WITH NO ADVANCING
           ACCEPT WS-INP-DESG
      *
           DISPLAY '  SALARY                    : '
               WITH NO ADVANCING
           ACCEPT WS-INP-SALARY
      *
           IF WS-INP-SALARY = SPACES
               DISPLAY '  *** SALARY IS REQUIRED. ***'
               GO TO 2000-EXIT
           END-IF
      *
           DISPLAY '  JOIN DATE      (DD/MM/YYYY): '
               WITH NO ADVANCING
           ACCEPT WS-INP-DATE
      *
           IF WS-INP-DATE = SPACES
               DISPLAY '  *** JOIN DATE IS REQUIRED. ***'
               GO TO 2000-EXIT
           END-IF
      *
           DISPLAY '  STATUS (ACTIVE/INACTIVE)  : '
               WITH NO ADVANCING
           ACCEPT WS-INP-STATUS
      *
      *    BUILD RECORD
           INITIALIZE EMPLOYEE-RECORD
           MOVE WS-INP-ID     TO EMP-ID
           MOVE WS-INP-NAME   TO EMP-NAME
           MOVE WS-INP-DEPT   TO EMP-DEPARTMENT
           MOVE WS-INP-DESG   TO EMP-DESIGNATION
      *
           COMPUTE WS-SALARY-NUM =
               FUNCTION NUMVAL(WS-INP-SALARY)
           MOVE WS-SALARY-NUM TO EMP-SALARY
      *
           MOVE WS-INP-DATE   TO EMP-JOIN-DATE
      *
           IF WS-INP-STATUS = SPACES
               MOVE 'ACTIVE' TO EMP-STATUS
           ELSE
               MOVE WS-INP-STATUS TO EMP-STATUS
           END-IF
      *
      *    WRITE RECORD TO FILE
           WRITE EMPLOYEE-RECORD
               INVALID KEY
                   DISPLAY '  *** WRITE FAILED. FILE STATUS: '
                       WS-FILE-STATUS ' ***'
               NOT INVALID KEY
                   DISPLAY ' '
                   DISPLAY '  >>> EMPLOYEE ' WS-INP-ID
                       ' ADDED SUCCESSFULLY. <<<'
           END-WRITE.
      *
       2000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  3000 - INQUIRE EMPLOYEE                                     *
      *===============================================================*
       3000-INQUIRE-EMPLOYEE.
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '       *** INQUIRE EMPLOYEE RECORD ***'
           DISPLAY WS-SEP-LINE
           DISPLAY ' '
      *
           DISPLAY '  ENTER EMPLOYEE ID: ' WITH NO ADVANCING
           ACCEPT WS-INP-ID
      *
           IF WS-INP-ID = SPACES
               DISPLAY '  *** EMPLOYEE ID IS REQUIRED. ***'
               GO TO 3000-EXIT
           END-IF
      *
      *    READ RECORD BY KEY
           MOVE WS-INP-ID TO EMP-ID
      *
           READ EMPLOYEE-FILE
               INVALID KEY
                   DISPLAY '  *** EMPLOYEE ' WS-INP-ID
                       ' NOT FOUND. ***'
                   GO TO 3000-EXIT
               NOT INVALID KEY
                   CONTINUE
           END-READ
      *
      *    DISPLAY RECORD
           PERFORM 7000-DISPLAY-RECORD
      *
           DISPLAY ' '
           DISPLAY '  >>> RECORD FOUND SUCCESSFULLY. <<<'.
      *
       3000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  4000 - UPDATE EMPLOYEE                                      *
      *===============================================================*
       4000-UPDATE-EMPLOYEE.
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '       *** UPDATE EMPLOYEE RECORD ***'
           DISPLAY WS-SEP-LINE
           DISPLAY ' '
      *
           DISPLAY '  ENTER EMPLOYEE ID: ' WITH NO ADVANCING
           ACCEPT WS-INP-ID
      *
           IF WS-INP-ID = SPACES
               DISPLAY '  *** EMPLOYEE ID IS REQUIRED. ***'
               GO TO 4000-EXIT
           END-IF
      *
      *    READ RECORD
           MOVE WS-INP-ID TO EMP-ID
      *
           READ EMPLOYEE-FILE
               INVALID KEY
                   DISPLAY '  *** EMPLOYEE ' WS-INP-ID
                       ' NOT FOUND. ***'
                   GO TO 4000-EXIT
               NOT INVALID KEY
                   CONTINUE
           END-READ
      *
      *    SHOW CURRENT RECORD
           DISPLAY ' '
           DISPLAY '  --- CURRENT RECORD ---'
           PERFORM 7000-DISPLAY-RECORD
      *
      *    GET UPDATED FIELDS (BLANK = KEEP EXISTING)
           DISPLAY ' '
           DISPLAY '  --- ENTER NEW VALUES (BLANK=NO CHANGE) ---'
           DISPLAY ' '
      *
           DISPLAY '  NEW NAME         : ' WITH NO ADVANCING
           ACCEPT WS-INP-NAME
           IF WS-INP-NAME NOT = SPACES
               MOVE WS-INP-NAME TO EMP-NAME
           END-IF
      *
           DISPLAY '  NEW DEPARTMENT   : ' WITH NO ADVANCING
           ACCEPT WS-INP-DEPT
           IF WS-INP-DEPT NOT = SPACES
               MOVE WS-INP-DEPT TO EMP-DEPARTMENT
           END-IF
      *
           DISPLAY '  NEW DESIGNATION  : ' WITH NO ADVANCING
           ACCEPT WS-INP-DESG
           IF WS-INP-DESG NOT = SPACES
               MOVE WS-INP-DESG TO EMP-DESIGNATION
           END-IF
      *
           DISPLAY '  NEW SALARY       : ' WITH NO ADVANCING
           ACCEPT WS-INP-SALARY
           IF WS-INP-SALARY NOT = SPACES
               COMPUTE WS-SALARY-NUM =
                   FUNCTION NUMVAL(WS-INP-SALARY)
               MOVE WS-SALARY-NUM TO EMP-SALARY
           END-IF
      *
           DISPLAY '  NEW JOIN DATE    : ' WITH NO ADVANCING
           ACCEPT WS-INP-DATE
           IF WS-INP-DATE NOT = SPACES
               MOVE WS-INP-DATE TO EMP-JOIN-DATE
           END-IF
      *
           DISPLAY '  NEW STATUS       : ' WITH NO ADVANCING
           ACCEPT WS-INP-STATUS
           IF WS-INP-STATUS NOT = SPACES
               MOVE WS-INP-STATUS TO EMP-STATUS
           END-IF
      *
      *    REWRITE RECORD
           REWRITE EMPLOYEE-RECORD
               INVALID KEY
                   DISPLAY '  *** UPDATE FAILED. STATUS: '
                       WS-FILE-STATUS ' ***'
               NOT INVALID KEY
                   DISPLAY ' '
                   DISPLAY '  >>> EMPLOYEE ' WS-INP-ID
                       ' UPDATED SUCCESSFULLY. <<<'
           END-REWRITE.
      *
       4000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  5000 - DELETE EMPLOYEE                                      *
      *===============================================================*
       5000-DELETE-EMPLOYEE.
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '       *** DELETE EMPLOYEE RECORD ***'
           DISPLAY WS-SEP-LINE
           DISPLAY ' '
      *
           DISPLAY '  ENTER EMPLOYEE ID: ' WITH NO ADVANCING
           ACCEPT WS-INP-ID
      *
           IF WS-INP-ID = SPACES
               DISPLAY '  *** EMPLOYEE ID IS REQUIRED. ***'
               GO TO 5000-EXIT
           END-IF
      *
      *    READ RECORD
           MOVE WS-INP-ID TO EMP-ID
      *
           READ EMPLOYEE-FILE
               INVALID KEY
                   DISPLAY '  *** EMPLOYEE ' WS-INP-ID
                       ' NOT FOUND. ***'
                   GO TO 5000-EXIT
               NOT INVALID KEY
                   CONTINUE
           END-READ
      *
      *    SHOW RECORD AND CONFIRM
           DISPLAY ' '
           DISPLAY '  --- RECORD TO DELETE ---'
           PERFORM 7000-DISPLAY-RECORD
      *
           DISPLAY ' '
           DISPLAY '  CONFIRM DELETE? (Y/N): ' WITH NO ADVANCING
           ACCEPT WS-CONFIRM
      *
           IF WS-CONFIRM = 'Y' OR WS-CONFIRM = 'y'
               DELETE EMPLOYEE-FILE
                   INVALID KEY
                       DISPLAY '  *** DELETE FAILED. STATUS: '
                           WS-FILE-STATUS ' ***'
                   NOT INVALID KEY
                       DISPLAY ' '
                       DISPLAY '  >>> EMPLOYEE ' WS-INP-ID
                           ' DELETED SUCCESSFULLY. <<<'
               END-DELETE
           ELSE
               DISPLAY '  *** DELETE CANCELLED. ***'
           END-IF.
      *
       5000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  6000 - DISPLAY ALL RECORDS                                  *
      *===============================================================*
       6000-DISPLAY-ALL.
      *
           DISPLAY ' '
           DISPLAY WS-SEP-LINE
           DISPLAY '       *** ALL EMPLOYEE RECORDS ***'
           DISPLAY WS-SEP-LINE
      *
           MOVE 0 TO WS-REC-COUNT
           SET WS-NOT-EOF TO TRUE
      *
      *    START FROM BEGINNING
           MOVE LOW-VALUES TO EMP-ID
           START EMPLOYEE-FILE KEY >= EMP-ID
               INVALID KEY
                   DISPLAY '  *** NO RECORDS FOUND. ***'
                   GO TO 6000-EXIT
               NOT INVALID KEY
                   CONTINUE
           END-START
      *
      *    READ ALL RECORDS SEQUENTIALLY
           PERFORM UNTIL WS-EOF
               READ EMPLOYEE-FILE NEXT
                   AT END
                       SET WS-EOF TO TRUE
                   NOT AT END
                       ADD 1 TO WS-REC-COUNT
                       DISPLAY ' '
                       DISPLAY '  --- RECORD #' WS-REC-COUNT
                           ' ---'
                       PERFORM 7000-DISPLAY-RECORD
               END-READ
           END-PERFORM
      *
           DISPLAY ' '
           DISPLAY WS-DASH-LINE
           DISPLAY '  TOTAL RECORDS: ' WS-REC-COUNT.
      *
       6000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  7000 - DISPLAY SINGLE RECORD                                *
      *===============================================================*
       7000-DISPLAY-RECORD.
      *
           MOVE EMP-SALARY TO WS-DISP-SALARY
      *
           DISPLAY '  EMPLOYEE ID  : ' EMP-ID
           DISPLAY '  NAME         : ' EMP-NAME
           DISPLAY '  DEPARTMENT   : ' EMP-DEPARTMENT
           DISPLAY '  DESIGNATION  : ' EMP-DESIGNATION
           DISPLAY '  SALARY       : ' WS-DISP-SALARY
           DISPLAY '  JOIN DATE    : ' EMP-JOIN-DATE
           DISPLAY '  STATUS       : ' EMP-STATUS.
      *
      *===============================================================*
