       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPMAIN.
      *===============================================================*
      *  EMPMAIN - EMPLOYEE MANAGEMENT SYSTEM (CICS ONLINE)          *
      *  TRANS  : EMPS                                               *
      *  MAPSET : EMPSET                                             *
      *  FILE   : EMPFILE (VSAM KSDS)                               *
      *  AUTHOR : NEHA NADEEM                                        *
      *                                                              *
      *  DESCRIPTION:                                                *
      *    PSEUDO-CONVERSATIONAL CICS PROGRAM THAT PROVIDES:         *
      *    - ADD NEW EMPLOYEE RECORD TO VSAM FILE                    *
      *    - INQUIRE/READ EMPLOYEE RECORD                            *
      *    - UPDATE EXISTING EMPLOYEE RECORD                         *
      *    - DELETE EMPLOYEE RECORD WITH CONFIRMATION                *
      *                                                              *
      *  KEY HANDLING:                                                *
      *    ENTER  = SUBMIT/PROCESS                                   *
      *    PF3    = RETURN TO MAIN MENU                              *
      *    PF5    = CLEAR SCREEN FIELDS                              *
      *    CLEAR  = EXIT TRANSACTION                                 *
      *                                                              *
      *  COMMUNICATION:                                              *
      *    USES DFHCOMMAREA FOR PSEUDO-CONVERSATIONAL STATE MGMT     *
      *===============================================================*
      *
       ENVIRONMENT DIVISION.
      *
       DATA DIVISION.
      *
       WORKING-STORAGE SECTION.
      *
       01  WS-RESP               PIC S9(08) COMP.
       01  WS-RESP2              PIC S9(08) COMP.
       01  WS-LENGTH             PIC S9(04) COMP.
       01  WS-COMMLEN            PIC S9(04) COMP VALUE +50.
       01  WS-TRANS-ID           PIC X(04)  VALUE 'EMPS'.
      *
      *--- WORKING FIELDS ---
       01  WS-DATE-WORK.
           05  WS-DATE-CC        PIC 9(02).
           05  WS-DATE-YY        PIC 9(02).
           05  WS-DATE-MM        PIC 9(02).
           05  WS-DATE-DD        PIC 9(02).
      *
       01  WS-DATE-DISPLAY       PIC X(10).
       01  WS-TIME-WORK          PIC 9(06).
       01  WS-TIME-DISPLAY       PIC X(08).
      *
       01  WS-SALARY-EDIT        PIC Z,ZZZ,ZZ9.99.
       01  WS-SALARY-NUM         PIC 9(08)V99.
      *
       01  WS-MSG                PIC X(76)  VALUE SPACES.
       01  WS-TITLE              PIC X(40)  VALUE SPACES.
      *
      *--- FLAG FIELDS ---
       01  WS-VALID-FLAG         PIC X(01)  VALUE 'Y'.
           88  WS-DATA-VALID         VALUE 'Y'.
           88  WS-DATA-INVALID       VALUE 'N'.
      *
      *--- COMMAREA ---
           COPY EMPCOMM.
      *
      *--- EMPLOYEE RECORD ---
           COPY EMPREC.
      *
      *--- BMS SYMBOLIC MAP (MENU) ---
       01  EMPMENI.
           05  FILLER             PIC X(12).
           05  DTEFLDI.
               10  DTEFLDL       PIC S9(04) COMP.
               10  DTEFLDF       PIC X(01).
               10  FILLER REDEFINES DTEFLDF.
                   15  DTEFLDA   PIC X(01).
               10  DTEFLDI-DATA  PIC X(10).
           05  TIMFLDI.
               10  TIMFLDL       PIC S9(04) COMP.
               10  TIMFLDF       PIC X(01).
               10  FILLER REDEFINES TIMFLDF.
                   15  TIMFLDA   PIC X(01).
               10  TIMFLDI-DATA  PIC X(08).
           05  OPTFLDI.
               10  OPTFLDL       PIC S9(04) COMP.
               10  OPTFLDF       PIC X(01).
               10  FILLER REDEFINES OPTFLDF.
                   15  OPTFLDA   PIC X(01).
               10  OPTFLDI-DATA  PIC X(01).
           05  MSGFLDI.
               10  MSGFLDL       PIC S9(04) COMP.
               10  MSGFLDF       PIC X(01).
               10  FILLER REDEFINES MSGFLDF.
                   15  MSGFLDA   PIC X(01).
               10  MSGFLDI-DATA  PIC X(76).
      *
       01  EMPMENO REDEFINES EMPMENI.
           05  FILLER             PIC X(12).
           05  DTEFLDO.
               10  FILLER        PIC X(04).
               10  DTEFLDO-ATTR  PIC X(01).
               10  DTEFLDO-DATA  PIC X(10).
           05  TIMFLDO.
               10  FILLER        PIC X(04).
               10  TIMFLDO-ATTR  PIC X(01).
               10  TIMFLDO-DATA  PIC X(08).
           05  OPTFLDO.
               10  FILLER        PIC X(04).
               10  OPTFLDO-ATTR  PIC X(01).
               10  OPTFLDO-DATA  PIC X(01).
           05  MSGFLDO.
               10  FILLER        PIC X(04).
               10  MSGFLDO-ATTR  PIC X(01).
               10  MSGFLDO-DATA  PIC X(76).
      *
      *--- BMS SYMBOLIC MAP (DETAIL) ---
       01  EMPINQI.
           05  FILLER             PIC X(12).
           05  SCRTITLI.
               10  SCRTITLL     PIC S9(04) COMP.
               10  SCRTITLF     PIC X(01).
               10  FILLER REDEFINES SCRTITLF.
                   15  SCRTITLA PIC X(01).
               10  SCRTITLI-DATA PIC X(40).
           05  EMPIDI.
               10  EMPIDL        PIC S9(04) COMP.
               10  EMPIDF        PIC X(01).
               10  FILLER REDEFINES EMPIDF.
                   15  EMPIDA    PIC X(01).
               10  EMPIDI-DATA   PIC X(06).
           05  EMPNMI.
               10  EMPNML        PIC S9(04) COMP.
               10  EMPNMF        PIC X(01).
               10  FILLER REDEFINES EMPNMF.
                   15  EMPNMA    PIC X(01).
               10  EMPNMI-DATA   PIC X(30).
           05  EMPDPTI.
               10  EMPDPTL       PIC S9(04) COMP.
               10  EMPDPTF       PIC X(01).
               10  FILLER REDEFINES EMPDPTF.
                   15  EMPDPTA   PIC X(01).
               10  EMPDPTI-DATA  PIC X(20).
           05  EMPDESI.
               10  EMPDESL       PIC S9(04) COMP.
               10  EMPDESF       PIC X(01).
               10  FILLER REDEFINES EMPDESF.
                   15  EMPDESA   PIC X(01).
               10  EMPDESI-DATA  PIC X(20).
           05  EMPSALI.
               10  EMPSALL       PIC S9(04) COMP.
               10  EMPSALF       PIC X(01).
               10  FILLER REDEFINES EMPSALF.
                   15  EMPSALA   PIC X(01).
               10  EMPSALI-DATA  PIC X(10).
           05  EMPJDTI.
               10  EMPJDTL       PIC S9(04) COMP.
               10  EMPJDTF       PIC X(01).
               10  FILLER REDEFINES EMPJDTF.
                   15  EMPJDTA   PIC X(01).
               10  EMPJDTI-DATA  PIC X(10).
           05  EMPSTSI.
               10  EMPSTSL       PIC S9(04) COMP.
               10  EMPSTSF       PIC X(01).
               10  FILLER REDEFINES EMPSTSF.
                   15  EMPSTSA   PIC X(01).
               10  EMPSTSI-DATA  PIC X(08).
           05  CNFFLDI.
               10  CNFFLDL       PIC S9(04) COMP.
               10  CNFFLDF       PIC X(01).
               10  FILLER REDEFINES CNFFLDF.
                   15  CNFFLDA   PIC X(01).
               10  CNFFLDI-DATA  PIC X(50).
           05  CNFINPI.
               10  CNFINPL       PIC S9(04) COMP.
               10  CNFINPF       PIC X(01).
               10  FILLER REDEFINES CNFINPF.
                   15  CNFINPA   PIC X(01).
               10  CNFINPI-DATA  PIC X(01).
           05  MSGFL2I.
               10  MSGFL2L       PIC S9(04) COMP.
               10  MSGFL2F       PIC X(01).
               10  FILLER REDEFINES MSGFL2F.
                   15  MSGFL2A   PIC X(01).
               10  MSGFL2I-DATA  PIC X(76).
      *
       01  EMPINQO REDEFINES EMPINQI.
           05  FILLER             PIC X(12).
           05  SCRTITLO.
               10  FILLER        PIC X(04).
               10  SCRTITLO-ATTR PIC X(01).
               10  SCRTITLO-DATA PIC X(40).
           05  EMPIDO.
               10  FILLER        PIC X(04).
               10  EMPIDO-ATTR   PIC X(01).
               10  EMPIDO-DATA   PIC X(06).
           05  EMPNMO.
               10  FILLER        PIC X(04).
               10  EMPNMO-ATTR   PIC X(01).
               10  EMPNMO-DATA   PIC X(30).
           05  EMPDPTO.
               10  FILLER        PIC X(04).
               10  EMPDPTO-ATTR  PIC X(01).
               10  EMPDPTO-DATA  PIC X(20).
           05  EMPDESO.
               10  FILLER        PIC X(04).
               10  EMPDESO-ATTR  PIC X(01).
               10  EMPDESO-DATA  PIC X(20).
           05  EMPSALO.
               10  FILLER        PIC X(04).
               10  EMPSALO-ATTR  PIC X(01).
               10  EMPSALO-DATA  PIC X(10).
           05  EMPJDTO.
               10  FILLER        PIC X(04).
               10  EMPJDTO-ATTR  PIC X(01).
               10  EMPJDTO-DATA  PIC X(10).
           05  EMPSTSO.
               10  FILLER        PIC X(04).
               10  EMPSTSO-ATTR  PIC X(01).
               10  EMPSTSO-DATA  PIC X(08).
           05  CNFFLDO.
               10  FILLER        PIC X(04).
               10  CNFFLDO-ATTR  PIC X(01).
               10  CNFFLDO-DATA  PIC X(50).
           05  CNFINPO.
               10  FILLER        PIC X(04).
               10  CNFINPO-ATTR  PIC X(01).
               10  CNFINPO-DATA  PIC X(01).
           05  MSGFL2O.
               10  FILLER        PIC X(04).
               10  MSGFL2O-ATTR  PIC X(01).
               10  MSGFL2O-DATA  PIC X(76).
      *
      *--- DFHAID COPY (AID KEY VALUES) ---
       01  DFHAID-KEYS.
           05  DFHENTER          PIC X VALUE ''''.
           05  DFHCLEAR          PIC X VALUE '_'.
           05  DFHPF1            PIC X VALUE '1'.
           05  DFHPF2            PIC X VALUE '2'.
           05  DFHPF3            PIC X VALUE '3'.
           05  DFHPF4            PIC X VALUE '4'.
           05  DFHPF5            PIC X VALUE '5'.
           05  DFHPF6            PIC X VALUE '6'.
           05  DFHPF7            PIC X VALUE '7'.
           05  DFHPF8            PIC X VALUE '8'.
           05  DFHPF9            PIC X VALUE '9'.
           05  DFHPF10           PIC X VALUE ':'.
           05  DFHPF11           PIC X VALUE '#'.
           05  DFHPF12           PIC X VALUE '@'.
      *
      *--- ATTRIBUTE BYTES ---
       01  WS-ATTR-UNPROT-BRT   PIC X(01) VALUE 'H'.
       01  WS-ATTR-PROT-NORM    PIC X(01) VALUE '-'.
       01  WS-ATTR-UNPROT-NORM  PIC X(01) VALUE ' '.
       01  WS-ATTR-PROT-BRT     PIC X(01) VALUE 'Y'.
      *
       LINKAGE SECTION.
      *
       01  DFHCOMMAREA           PIC X(50).
      *
       PROCEDURE DIVISION.
      *
      *===============================================================*
      *  MAIN CONTROL LOGIC                                          *
      *===============================================================*
       0000-MAIN-PROCESS.
      *
      *    CHECK IF FIRST TIME (NO COMMAREA)
           IF EIBCALEN = 0
               PERFORM 1000-FIRST-TIME
               GO TO 0000-EXIT
           END-IF
      *
      *    RESTORE COMMAREA
           MOVE DFHCOMMAREA TO WS-COMMAREA
      *
      *    CHECK FOR CLEAR KEY - EXIT
           IF EIBAID = DFHCLEAR
               EXEC CICS SEND TEXT
                   FROM('EMPLOYEE SYSTEM ENDED. THANK YOU.')
                   LENGTH(35)
                   FREEKB
                   ERASE
               END-EXEC
               EXEC CICS RETURN
               END-EXEC
           END-IF
      *
      *    ROUTE BASED ON PROCESS FLAG
           EVALUATE TRUE
               WHEN CA-MENU-RETURN
                   PERFORM 2000-PROCESS-MENU
               WHEN CA-ADD-PROCESS
                   PERFORM 3000-PROCESS-ADD
               WHEN CA-INQ-PROCESS
                   PERFORM 4000-PROCESS-INQUIRY
               WHEN CA-UPD-PROCESS
                   PERFORM 5000-PROCESS-UPDATE
               WHEN CA-DEL-PROCESS
                   PERFORM 6000-PROCESS-DELETE
               WHEN CA-DEL-CONFIRM
                   PERFORM 6500-CONFIRM-DELETE
               WHEN OTHER
                   PERFORM 1000-FIRST-TIME
           END-EVALUATE.
      *
       0000-EXIT.
           EXEC CICS RETURN
               TRANSID(WS-TRANS-ID)
               COMMAREA(WS-COMMAREA)
               LENGTH(WS-COMMLEN)
           END-EXEC.
      *
           STOP RUN.
      *
      *===============================================================*
      *  1000 - FIRST TIME - SHOW MENU                               *
      *===============================================================*
       1000-FIRST-TIME.
      *
           MOVE LOW-VALUES TO EMPMENO
           PERFORM 8000-GET-DATE-TIME
           MOVE WS-DATE-DISPLAY TO DTEFLDO-DATA
           MOVE WS-TIME-DISPLAY TO TIMFLDO-DATA
           MOVE SPACES TO MSGFLDO-DATA
      *
           EXEC CICS SEND MAP('EMPMEN')
               MAPSET('EMPSET')
               FROM(EMPMENO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC
      *
           SET CA-MENU-RETURN TO TRUE
           MOVE 'EMPMEN' TO CA-PREV-MAP.
      *
      *===============================================================*
      *  2000 - PROCESS MENU SELECTION                               *
      *===============================================================*
       2000-PROCESS-MENU.
      *
      *    CHECK FOR PF3 - EXIT
           IF EIBAID = DFHPF3
               EXEC CICS SEND TEXT
                   FROM('EMPLOYEE SYSTEM ENDED. THANK YOU.')
                   LENGTH(35)
                   FREEKB
                   ERASE
               END-EXEC
               EXEC CICS RETURN
               END-EXEC
           END-IF
      *
      *    CHECK FOR ENTER KEY
           IF EIBAID NOT = DFHENTER
               MOVE 'INVALID KEY PRESSED. USE ENTER TO SUBM
      -             'IT.'
                   TO WS-MSG
               PERFORM 2900-SEND-MENU-MSG
               GO TO 2000-EXIT
           END-IF
      *
      *    RECEIVE MENU MAP
           EXEC CICS RECEIVE MAP('EMPMEN')
               MAPSET('EMPSET')
               INTO(EMPMENI)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE 'ERROR RECEIVING MAP DATA.'
                   TO WS-MSG
               PERFORM 2900-SEND-MENU-MSG
               GO TO 2000-EXIT
           END-IF
      *
      *    VALIDATE OPTION
           EVALUATE OPTFLDI-DATA
               WHEN '1'
                   MOVE '*** ADD NEW EMPLOYEE ***'
                       TO WS-TITLE
                   SET CA-ADD-PROCESS TO TRUE
                   PERFORM 7000-SEND-DETAIL-MAP
               WHEN '2'
                   MOVE '*** INQUIRE EMPLOYEE RECORD ***'
                       TO WS-TITLE
                   SET CA-INQ-PROCESS TO TRUE
                   PERFORM 7000-SEND-DETAIL-MAP
               WHEN '3'
                   MOVE '*** UPDATE EMPLOYEE RECORD ***'
                       TO WS-TITLE
                   SET CA-UPD-PROCESS TO TRUE
                   PERFORM 7000-SEND-DETAIL-MAP
               WHEN '4'
                   MOVE '*** DELETE EMPLOYEE RECORD ***'
                       TO WS-TITLE
                   SET CA-DEL-PROCESS TO TRUE
                   PERFORM 7000-SEND-DETAIL-MAP
               WHEN '5'
                   EXEC CICS SEND TEXT
                       FROM('EMPLOYEE SYSTEM ENDED. THANK YOU
      -                    '.')
                       LENGTH(35)
                       FREEKB
                       ERASE
                   END-EXEC
                   EXEC CICS RETURN
                   END-EXEC
               WHEN OTHER
                   MOVE 'INVALID OPTION. ENTER 1-5.'
                       TO WS-MSG
                   PERFORM 2900-SEND-MENU-MSG
           END-EVALUATE.
      *
       2000-EXIT.
           EXIT.
      *
      *--- SEND MENU WITH MESSAGE ---
       2900-SEND-MENU-MSG.
           MOVE LOW-VALUES TO EMPMENO
           PERFORM 8000-GET-DATE-TIME
           MOVE WS-DATE-DISPLAY TO DTEFLDO-DATA
           MOVE WS-TIME-DISPLAY TO TIMFLDO-DATA
           MOVE WS-MSG TO MSGFLDO-DATA
           MOVE SPACES TO WS-MSG
      *
           EXEC CICS SEND MAP('EMPMEN')
               MAPSET('EMPSET')
               FROM(EMPMENO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC
      *
           SET CA-MENU-RETURN TO TRUE.
      *
      *===============================================================*
      *  3000 - PROCESS ADD EMPLOYEE                                 *
      *===============================================================*
       3000-PROCESS-ADD.
      *
      *    CHECK PF3 - RETURN TO MENU
           IF EIBAID = DFHPF3
               PERFORM 1000-FIRST-TIME
               GO TO 3000-EXIT
           END-IF
      *
      *    CHECK PF5 - CLEAR FIELDS
           IF EIBAID = DFHPF5
               MOVE '*** ADD NEW EMPLOYEE ***' TO WS-TITLE
               SET CA-ADD-PROCESS TO TRUE
               PERFORM 7000-SEND-DETAIL-MAP
               GO TO 3000-EXIT
           END-IF
      *
      *    CHECK ENTER KEY
           IF EIBAID NOT = DFHENTER
               MOVE 'INVALID KEY. USE ENTER, PF3, OR PF5.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 3000-EXIT
           END-IF
      *
      *    RECEIVE DETAIL MAP
           EXEC CICS RECEIVE MAP('EMPINQ')
               MAPSET('EMPSET')
               INTO(EMPINQI)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE 'ERROR RECEIVING SCREEN DATA.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 3000-EXIT
           END-IF
      *
      *    VALIDATE INPUT FIELDS
           PERFORM 8500-VALIDATE-FIELDS
           IF WS-DATA-INVALID
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 3000-EXIT
           END-IF
      *
      *    CHECK IF RECORD ALREADY EXISTS
           EXEC CICS READ
               FILE('EMPFILE')
               INTO(EMPLOYEE-RECORD)
               RIDFLD(EMPIDI-DATA)
               LENGTH(WS-LENGTH)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NORMAL)
               MOVE 'EMPLOYEE ID ALREADY EXISTS.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 3000-EXIT
           END-IF
      *
      *    BUILD RECORD FROM SCREEN FIELDS
           MOVE SPACES TO EMPLOYEE-RECORD
           MOVE EMPIDI-DATA   TO EMP-ID
           MOVE EMPNMI-DATA   TO EMP-NAME
           MOVE EMPDPTI-DATA  TO EMP-DEPARTMENT
           MOVE EMPDESI-DATA  TO EMP-DESIGNATION
      *
           MOVE EMPSALI-DATA  TO WS-SALARY-EDIT
           COMPUTE WS-SALARY-NUM =
               FUNCTION NUMVAL(EMPSALI-DATA)
           MOVE WS-SALARY-NUM TO EMP-SALARY
      *
           MOVE EMPJDTI-DATA  TO EMP-JOIN-DATE
      *
           IF EMPSTSI-DATA = SPACES OR LOW-VALUES
               MOVE 'ACTIVE' TO EMP-STATUS
           ELSE
               MOVE EMPSTSI-DATA TO EMP-STATUS
           END-IF
      *
      *    WRITE RECORD TO VSAM FILE
           MOVE 120 TO WS-LENGTH
      *
           EXEC CICS WRITE
               FILE('EMPFILE')
               FROM(EMPLOYEE-RECORD)
               RIDFLD(EMP-ID)
               LENGTH(WS-LENGTH)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NORMAL)
               STRING 'EMPLOYEE ' EMPIDI-DATA
                   ' ADDED SUCCESSFULLY.'
                   DELIMITED BY SIZE INTO WS-MSG
           ELSE
               STRING 'WRITE FAILED. RESP='
                   WS-RESP
                   DELIMITED BY SIZE INTO WS-MSG
           END-IF
      *
           PERFORM 7500-SEND-DETAIL-MSG.
      *
       3000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  4000 - PROCESS INQUIRY                                      *
      *===============================================================*
       4000-PROCESS-INQUIRY.
      *
      *    CHECK PF3 - RETURN TO MENU
           IF EIBAID = DFHPF3
               PERFORM 1000-FIRST-TIME
               GO TO 4000-EXIT
           END-IF
      *
      *    CHECK PF5 - CLEAR
           IF EIBAID = DFHPF5
               MOVE '*** INQUIRE EMPLOYEE RECORD ***'
                   TO WS-TITLE
               SET CA-INQ-PROCESS TO TRUE
               PERFORM 7000-SEND-DETAIL-MAP
               GO TO 4000-EXIT
           END-IF
      *
      *    CHECK ENTER KEY
           IF EIBAID NOT = DFHENTER
               MOVE 'INVALID KEY. USE ENTER, PF3, OR PF5.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 4000-EXIT
           END-IF
      *
      *    RECEIVE MAP
           EXEC CICS RECEIVE MAP('EMPINQ')
               MAPSET('EMPSET')
               INTO(EMPINQI)
               RESP(WS-RESP)
           END-EXEC
      *
      *    VALIDATE EMPLOYEE ID
           IF EMPIDL = 0 OR EMPIDI-DATA = SPACES
               MOVE 'ENTER EMPLOYEE ID TO INQUIRE.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 4000-EXIT
           END-IF
      *
      *    READ FROM VSAM
           MOVE 120 TO WS-LENGTH
      *
           EXEC CICS READ
               FILE('EMPFILE')
               INTO(EMPLOYEE-RECORD)
               RIDFLD(EMPIDI-DATA)
               LENGTH(WS-LENGTH)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NOTFND)
               MOVE 'EMPLOYEE RECORD NOT FOUND.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 4000-EXIT
           END-IF
      *
           IF WS-RESP NOT = DFHRESP(NORMAL)
               STRING 'READ ERROR. RESP=' WS-RESP
                   DELIMITED BY SIZE INTO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 4000-EXIT
           END-IF
      *
      *    POPULATE SCREEN WITH RECORD DATA
           MOVE LOW-VALUES TO EMPINQO
           MOVE '*** INQUIRE EMPLOYEE RECORD ***'
               TO SCRTITLO-DATA
           MOVE EMP-ID           TO EMPIDO-DATA
           MOVE EMP-NAME         TO EMPNMO-DATA
           MOVE EMP-DEPARTMENT   TO EMPDPTO-DATA
           MOVE EMP-DESIGNATION  TO EMPDESO-DATA
           MOVE EMP-SALARY       TO WS-SALARY-EDIT
           MOVE WS-SALARY-EDIT   TO EMPSALO-DATA
           MOVE EMP-JOIN-DATE    TO EMPJDTO-DATA
           MOVE EMP-STATUS       TO EMPSTSO-DATA
           MOVE SPACES           TO CNFFLDO-DATA
           MOVE 'RECORD FOUND SUCCESSFULLY.'
               TO MSGFL2O-DATA
      *
      *    SET FIELDS TO PROTECTED FOR INQUIRY
           MOVE WS-ATTR-PROT-BRT TO EMPIDO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPNMO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPDPTO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPDESO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPSALO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPJDTO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPSTSO-ATTR
      *
           EXEC CICS SEND MAP('EMPINQ')
               MAPSET('EMPSET')
               FROM(EMPINQO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC.
      *
       4000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  5000 - PROCESS UPDATE                                       *
      *===============================================================*
       5000-PROCESS-UPDATE.
      *
      *    CHECK PF3 - RETURN TO MENU
           IF EIBAID = DFHPF3
               PERFORM 1000-FIRST-TIME
               GO TO 5000-EXIT
           END-IF
      *
      *    CHECK PF5 - CLEAR
           IF EIBAID = DFHPF5
               MOVE '*** UPDATE EMPLOYEE RECORD ***'
                   TO WS-TITLE
               SET CA-UPD-PROCESS TO TRUE
               PERFORM 7000-SEND-DETAIL-MAP
               GO TO 5000-EXIT
           END-IF
      *
      *    CHECK ENTER KEY
           IF EIBAID NOT = DFHENTER
               MOVE 'INVALID KEY. USE ENTER, PF3, OR PF5.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 5000-EXIT
           END-IF
      *
      *    RECEIVE MAP
           EXEC CICS RECEIVE MAP('EMPINQ')
               MAPSET('EMPSET')
               INTO(EMPINQI)
               RESP(WS-RESP)
           END-EXEC
      *
      *    VALIDATE EMPLOYEE ID
           IF EMPIDL = 0 OR EMPIDI-DATA = SPACES
               MOVE 'ENTER EMPLOYEE ID TO UPDATE.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 5000-EXIT
           END-IF
      *
      *    READ FOR UPDATE
           MOVE 120 TO WS-LENGTH
      *
           EXEC CICS READ
               FILE('EMPFILE')
               INTO(EMPLOYEE-RECORD)
               RIDFLD(EMPIDI-DATA)
               LENGTH(WS-LENGTH)
               UPDATE
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NOTFND)
               MOVE 'EMPLOYEE RECORD NOT FOUND.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 5000-EXIT
           END-IF
      *
           IF WS-RESP NOT = DFHRESP(NORMAL)
               STRING 'READ-UPDATE ERROR. RESP=' WS-RESP
                   DELIMITED BY SIZE INTO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 5000-EXIT
           END-IF
      *
      *    UPDATE FIELDS (ONLY NON-BLANK SCREEN FIELDS)
           IF EMPNML > 0 AND EMPNMI-DATA NOT = SPACES
               MOVE EMPNMI-DATA TO EMP-NAME
           END-IF
      *
           IF EMPDPTL > 0 AND EMPDPTI-DATA NOT = SPACES
               MOVE EMPDPTI-DATA TO EMP-DEPARTMENT
           END-IF
      *
           IF EMPDESL > 0 AND EMPDESI-DATA NOT = SPACES
               MOVE EMPDESI-DATA TO EMP-DESIGNATION
           END-IF
      *
           IF EMPSALL > 0 AND EMPSALI-DATA NOT = SPACES
               COMPUTE WS-SALARY-NUM =
                   FUNCTION NUMVAL(EMPSALI-DATA)
               MOVE WS-SALARY-NUM TO EMP-SALARY
           END-IF
      *
           IF EMPJDTL > 0 AND EMPJDTI-DATA NOT = SPACES
               MOVE EMPJDTI-DATA TO EMP-JOIN-DATE
           END-IF
      *
           IF EMPSTSL > 0 AND EMPSTSI-DATA NOT = SPACES
               MOVE EMPSTSI-DATA TO EMP-STATUS
           END-IF
      *
      *    REWRITE UPDATED RECORD
           EXEC CICS REWRITE
               FILE('EMPFILE')
               FROM(EMPLOYEE-RECORD)
               LENGTH(WS-LENGTH)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NORMAL)
               STRING 'EMPLOYEE ' EMPIDI-DATA
                   ' UPDATED SUCCESSFULLY.'
                   DELIMITED BY SIZE INTO WS-MSG
           ELSE
               STRING 'REWRITE FAILED. RESP=' WS-RESP
                   DELIMITED BY SIZE INTO WS-MSG
           END-IF
      *
           PERFORM 7500-SEND-DETAIL-MSG.
      *
       5000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  6000 - PROCESS DELETE (FIRST PASS - SHOW RECORD)            *
      *===============================================================*
       6000-PROCESS-DELETE.
      *
      *    CHECK PF3 - RETURN TO MENU
           IF EIBAID = DFHPF3
               PERFORM 1000-FIRST-TIME
               GO TO 6000-EXIT
           END-IF
      *
      *    CHECK ENTER KEY
           IF EIBAID NOT = DFHENTER
               MOVE 'INVALID KEY. USE ENTER OR PF3.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 6000-EXIT
           END-IF
      *
      *    RECEIVE MAP
           EXEC CICS RECEIVE MAP('EMPINQ')
               MAPSET('EMPSET')
               INTO(EMPINQI)
               RESP(WS-RESP)
           END-EXEC
      *
      *    VALIDATE EMPLOYEE ID
           IF EMPIDL = 0 OR EMPIDI-DATA = SPACES
               MOVE 'ENTER EMPLOYEE ID TO DELETE.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 6000-EXIT
           END-IF
      *
      *    READ RECORD
           MOVE 120 TO WS-LENGTH
      *
           EXEC CICS READ
               FILE('EMPFILE')
               INTO(EMPLOYEE-RECORD)
               RIDFLD(EMPIDI-DATA)
               LENGTH(WS-LENGTH)
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NOTFND)
               MOVE 'EMPLOYEE RECORD NOT FOUND.'
                   TO WS-MSG
               PERFORM 7500-SEND-DETAIL-MSG
               GO TO 6000-EXIT
           END-IF
      *
      *    DISPLAY RECORD AND ASK CONFIRMATION
           MOVE LOW-VALUES TO EMPINQO
           MOVE '*** DELETE EMPLOYEE RECORD ***'
               TO SCRTITLO-DATA
           MOVE EMP-ID           TO EMPIDO-DATA
           MOVE EMP-NAME         TO EMPNMO-DATA
           MOVE EMP-DEPARTMENT   TO EMPDPTO-DATA
           MOVE EMP-DESIGNATION  TO EMPDESO-DATA
           MOVE EMP-SALARY       TO WS-SALARY-EDIT
           MOVE WS-SALARY-EDIT   TO EMPSALO-DATA
           MOVE EMP-JOIN-DATE    TO EMPJDTO-DATA
           MOVE EMP-STATUS       TO EMPSTSO-DATA
      *
      *    PROTECT ALL FIELDS
           MOVE WS-ATTR-PROT-BRT TO EMPIDO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPNMO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPDPTO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPDESO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPSALO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPJDTO-ATTR
           MOVE WS-ATTR-PROT-BRT TO EMPSTSO-ATTR
      *
      *    SHOW CONFIRMATION PROMPT
           MOVE 'CONFIRM DELETE? (Y/N):'
               TO CNFFLDO-DATA
           MOVE 'PRESS ENTER AFTER CONFIRMATION.'
               TO MSGFL2O-DATA
      *
           EXEC CICS SEND MAP('EMPINQ')
               MAPSET('EMPSET')
               FROM(EMPINQO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC
      *
      *    SET FLAG FOR CONFIRMATION PASS
           SET CA-DEL-CONFIRM TO TRUE
           MOVE EMPIDI-DATA TO CA-EMP-ID.
      *
       6000-EXIT.
           EXIT.
      *
      *===============================================================*
      *  6500 - CONFIRM DELETE (SECOND PASS)                         *
      *===============================================================*
       6500-CONFIRM-DELETE.
      *
      *    CHECK PF3 - RETURN TO MENU
           IF EIBAID = DFHPF3
               PERFORM 1000-FIRST-TIME
               GO TO 6500-EXIT
           END-IF
      *
      *    RECEIVE MAP
           EXEC CICS RECEIVE MAP('EMPINQ')
               MAPSET('EMPSET')
               INTO(EMPINQI)
               RESP(WS-RESP)
           END-EXEC
      *
      *    CHECK CONFIRMATION
           IF CNFINPI-DATA NOT = 'Y' AND
              CNFINPI-DATA NOT = 'y'
               MOVE 'DELETE CANCELLED.'
                   TO WS-MSG
               PERFORM 1000-FIRST-TIME
               GO TO 6500-EXIT
           END-IF
      *
      *    READ FOR UPDATE AND DELETE
           MOVE 120 TO WS-LENGTH
      *
           EXEC CICS READ
               FILE('EMPFILE')
               INTO(EMPLOYEE-RECORD)
               RIDFLD(CA-EMP-ID)
               LENGTH(WS-LENGTH)
               UPDATE
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE 'ERROR READING RECORD FOR DELETE.'
                   TO WS-MSG
               PERFORM 1000-FIRST-TIME
               GO TO 6500-EXIT
           END-IF
      *
           EXEC CICS DELETE
               FILE('EMPFILE')
               RESP(WS-RESP)
           END-EXEC
      *
           IF WS-RESP = DFHRESP(NORMAL)
               STRING 'EMPLOYEE ' CA-EMP-ID
                   ' DELETED SUCCESSFULLY.'
                   DELIMITED BY SIZE INTO WS-MSG
           ELSE
               STRING 'DELETE FAILED. RESP=' WS-RESP
                   DELIMITED BY SIZE INTO WS-MSG
           END-IF
      *
      *    RETURN TO MENU WITH MESSAGE
           MOVE LOW-VALUES TO EMPMENO
           PERFORM 8000-GET-DATE-TIME
           MOVE WS-DATE-DISPLAY TO DTEFLDO-DATA
           MOVE WS-TIME-DISPLAY TO TIMFLDO-DATA
           MOVE WS-MSG TO MSGFLDO-DATA
           MOVE SPACES TO WS-MSG
      *
           EXEC CICS SEND MAP('EMPMEN')
               MAPSET('EMPSET')
               FROM(EMPMENO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC
      *
           SET CA-MENU-RETURN TO TRUE.
      *
       6500-EXIT.
           EXIT.
      *
      *===============================================================*
      *  7000 - SEND BLANK DETAIL MAP                                *
      *===============================================================*
       7000-SEND-DETAIL-MAP.
      *
           MOVE LOW-VALUES TO EMPINQO
           MOVE WS-TITLE TO SCRTITLO-DATA
           MOVE SPACES TO CNFFLDO-DATA
           MOVE SPACES TO MSGFL2O-DATA
      *
           EXEC CICS SEND MAP('EMPINQ')
               MAPSET('EMPSET')
               FROM(EMPINQO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC
      *
           MOVE 'EMPINQ' TO CA-PREV-MAP.
      *
      *===============================================================*
      *  7500 - SEND DETAIL MAP WITH MESSAGE                         *
      *===============================================================*
       7500-SEND-DETAIL-MSG.
      *
           MOVE LOW-VALUES TO EMPINQO
           MOVE WS-TITLE TO SCRTITLO-DATA
           MOVE WS-MSG TO MSGFL2O-DATA
           MOVE SPACES TO CNFFLDO-DATA
           MOVE SPACES TO WS-MSG
      *
           EXEC CICS SEND MAP('EMPINQ')
               MAPSET('EMPSET')
               FROM(EMPINQO)
               ERASE
               FREEKB
               CURSOR
           END-EXEC.
      *
      *===============================================================*
      *  8000 - GET CURRENT DATE AND TIME                            *
      *===============================================================*
       8000-GET-DATE-TIME.
      *
           EXEC CICS ASKTIME
               ABSTIME(WS-TIME-WORK)
           END-EXEC
      *
           EXEC CICS FORMATTIME
               ABSTIME(WS-TIME-WORK)
               DATESEP('/')
               DDMMYYYY(WS-DATE-DISPLAY)
               TIME(WS-TIME-DISPLAY)
               TIMESEP(':')
           END-EXEC.
      *
      *===============================================================*
      *  8500 - VALIDATE INPUT FIELDS                                *
      *===============================================================*
       8500-VALIDATE-FIELDS.
      *
           SET WS-DATA-VALID TO TRUE
      *
      *    VALIDATE EMPLOYEE ID
           IF EMPIDL = 0 OR EMPIDI-DATA = SPACES
               MOVE 'EMPLOYEE ID IS REQUIRED.'
                   TO WS-MSG
               SET WS-DATA-INVALID TO TRUE
               GO TO 8500-EXIT
           END-IF
      *
      *    VALIDATE NAME
           IF EMPNML = 0 OR EMPNMI-DATA = SPACES
               MOVE 'EMPLOYEE NAME IS REQUIRED.'
                   TO WS-MSG
               SET WS-DATA-INVALID TO TRUE
               GO TO 8500-EXIT
           END-IF
      *
      *    VALIDATE DEPARTMENT
           IF EMPDPTL = 0 OR EMPDPTI-DATA = SPACES
               MOVE 'DEPARTMENT IS REQUIRED.'
                   TO WS-MSG
               SET WS-DATA-INVALID TO TRUE
               GO TO 8500-EXIT
           END-IF
      *
      *    VALIDATE SALARY (MUST BE NUMERIC)
           IF EMPSALL = 0 OR EMPSALI-DATA = SPACES
               MOVE 'SALARY IS REQUIRED.'
                   TO WS-MSG
               SET WS-DATA-INVALID TO TRUE
               GO TO 8500-EXIT
           END-IF
      *
      *    VALIDATE JOIN DATE
           IF EMPJDTL = 0 OR EMPJDTI-DATA = SPACES
               MOVE 'JOIN DATE IS REQUIRED (DD/MM/YYYY).'
                   TO WS-MSG
               SET WS-DATA-INVALID TO TRUE
               GO TO 8500-EXIT
           END-IF.
      *
       8500-EXIT.
           EXIT.
      *
