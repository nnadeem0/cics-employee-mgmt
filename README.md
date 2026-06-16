# CICS Employee Management System

A **COBOL/CICS** online transaction processing application that demonstrates real-time employee record management using **VSAM KSDS** file handling and **BMS Maps** for 3270 terminal screen interaction.

## Overview

This project implements a fully functional pseudo-conversational CICS application that allows users to **Add**, **Inquire**, **Update**, and **Delete** employee records through interactive 3270 terminal screens. It demonstrates core enterprise mainframe application development patterns used in production banking, insurance, and government systems.

## Features

- **Menu-Driven Interface** — Main menu with numbered options for all CRUD operations
- **Add Employee** — Create new employee records with full field validation
- **Inquire Employee** — Read and display employee details from VSAM file
- **Update Employee** — Modify existing records with selective field update logic
- **Delete Employee** — Two-step delete with confirmation prompt (Y/N)
- **Input Validation** — Required field checks, numeric validation, and proper error messaging
- **Key Handling** — ENTER, PF3 (Menu), PF5 (Clear), CLEAR (Exit) using DFHAID
- **Pseudo-Conversational Design** — Uses DFHCOMMAREA for state management across CICS RETURN/SEND cycles

## Architecture

```
┌──────────────────────────────────────────────────┐
│                   3270 TERMINAL                   │
│  ┌──────────────┐        ┌──────────────────┐    │
│  │  MENU SCREEN │        │  DETAIL SCREEN   │    │
│  │  (EMPMEN)    │───────>│  (EMPINQ)        │    │
│  │              │<───────│  ADD/INQ/UPD/DEL │    │
│  └──────────────┘  PF3   └──────────────────┘    │
└──────────────┬───────────────────┬───────────────┘
               │                   │
         ┌─────┴─────┐      ┌─────┴─────┐
         │ BMS MAPSET │      │ DFHAID    │
         │ (EMPSET)   │      │ Key Logic │
         └─────┬─────┘      └───────────┘
               │
    ┌──────────┴──────────┐
    │   COBOL PROGRAM     │
    │   (EMPMAIN)         │
    │                     │
    │  ┌───────────────┐  │
    │  │ DFHCOMMAREA   │  │   Pseudo-Conversational
    │  │ State Mgmt    │  │   State Preservation
    │  └───────────────┘  │
    │                     │
    │  EXEC CICS:         │
    │  - SEND MAP         │
    │  - RECEIVE MAP      │
    │  - READ / WRITE     │
    │  - REWRITE / DELETE │
    └──────────┬──────────┘
               │
    ┌──────────┴──────────┐
    │   VSAM KSDS FILE    │
    │   (EMPFILE)         │
    │   Key: EMP-ID (6B)  │
    │   RecLen: 120 Bytes │
    └─────────────────────┘
```

## Project Structure

```
cics-employee-mgmt/
│
├── src/
│   ├── cobol/
│   │   └── EMPMAIN.cbl          # Main COBOL/CICS program
│   ├── bms/
│   │   └── EMPMAPS.bms          # BMS Map source (EMPMEN + EMPINQ)
│   └── copybook/
│       ├── EMPREC.cpy           # Employee VSAM record layout
│       └── EMPCOMM.cpy          # COMMAREA copybook
│
├── jcl/
│   ├── DEFVSAM.jcl              # Define VSAM KSDS cluster + load sample data
│   ├── COMPILE.jcl              # Assemble BMS + Compile COBOL/CICS program
│   └── CSDDEFS.jcl              # CICS CSD resource definitions
│
├── local/
│   └── EMPLOCAL.cbl             # ★ LOCAL runnable version (GnuCOBOL)
│
├── docs/
│   ├── SCREEN-MENU.md           # Menu screen layout reference
│   ├── SCREEN-DETAIL.md         # Detail screen layout reference
│   └── LOCAL-SETUP-GUIDE.md     # Step-by-step local setup guide
│
└── README.md
```

## Technical Details

### BMS Map Design (EMPMAPS.bms)

| Component   | Description                                        |
|-------------|---------------------------------------------------|
| **MAPSET**  | `EMPSET` — Contains both maps                     |
| **EMPMEN**  | Menu screen — option selection with date/time      |
| **EMPINQ**  | Detail screen — employee fields + confirmation     |
| **Attributes** | `UNPROT` (editable), `PROT/ASKIP` (read-only), `NUM` (numeric-only), `BRT` (bright), `IC` (initial cursor), `FSET` (force MDT) |
| **Colors**  | `BLUE` (titles), `GREEN` (labels), `YELLOW` (input fields), `RED` (messages), `TURQUOISE` (info) |

### VSAM File Layout (EMPFILE)

| Field           | PIC Clause     | Length | Offset |
|-----------------|---------------|--------|--------|
| EMP-ID          | X(06)         | 6      | 0      |
| EMP-NAME        | X(30)         | 30     | 6      |
| EMP-DEPARTMENT  | X(20)         | 20     | 36     |
| EMP-DESIGNATION | X(20)         | 20     | 56     |
| EMP-SALARY      | 9(08)V99      | 10     | 76     |
| EMP-JOIN-DATE   | X(10)         | 10     | 86     |
| EMP-STATUS      | X(08)         | 8      | 96     |
| FILLER          | X(14)         | 14     | 104    |
| **Total**       |               | **120**|        |

### DFHCOMMAREA Layout

| Field           | Purpose                                      |
|-----------------|----------------------------------------------|
| CA-PROCESS-FLAG | Current operation (F/M/A/I/U/D/C)            |
| CA-EMP-ID       | Stored EMP-ID for delete confirmation         |
| CA-PREV-MAP     | Track which map was last displayed            |
| CA-RETURN-CODE  | Operation result code                         |

### CICS Commands Used

| Command               | Purpose                               |
|-----------------------|---------------------------------------|
| `EXEC CICS SEND MAP`  | Display BMS map to terminal           |
| `EXEC CICS RECEIVE MAP` | Read user input from terminal       |
| `EXEC CICS READ`      | Read VSAM record by key               |
| `EXEC CICS WRITE`     | Add new record to VSAM file           |
| `EXEC CICS REWRITE`   | Update existing VSAM record           |
| `EXEC CICS DELETE`    | Remove record from VSAM file          |
| `EXEC CICS RETURN`    | Return control (with TRANSID for pseudo-conv) |
| `EXEC CICS ASKTIME`   | Get current system time               |
| `EXEC CICS FORMATTIME`| Format date and time for display      |

### Response Code Handling

| RESP Code         | Handling                              |
|-------------------|---------------------------------------|
| `DFHRESP(NORMAL)` | Success — proceed with operation      |
| `DFHRESP(NOTFND)` | Record not found — display message    |
| `DFHRESP(DUPREC)` | Duplicate key — handled in ADD logic  |
| Other             | Display RESP code in error message    |

## Deployment Steps

### 1. Define VSAM File
```
SUBMIT JCL: DEFVSAM.jcl
- Deletes existing cluster (if any)
- Defines new KSDS cluster with KEY(6,0) RECSZ(120)
- Loads 3 sample employee records
```

### 2. Assemble BMS Maps
```
SUBMIT JCL: COMPILE.jcl (Steps 1-2)
- ASMPHYS: Assembles physical map → load library
- ASMSYMB: Generates symbolic map (DSECT) → copy library
```

### 3. Compile COBOL Program
```
SUBMIT JCL: COMPILE.jcl (Step 3)
- CICS Translator → COBOL Compiler → Linkedit
- Output: EMPMAIN load module
```

### 4. Define CICS Resources
```
SUBMIT JCL: CSDDEFS.jcl
- Defines PROGRAM(EMPMAIN), MAPSET(EMPSET)
- Defines TRANSACTION(EMPS), FILE(EMPFILE)
- Installs group EMPGRP
```

### 5. Run Application
```
On 3270 terminal, type: EMPS
```

## Screen Layouts

### Main Menu (EMPMEN)
```
              *** EMPLOYEE MANAGEMENT SYSTEM ***
              =========================================
 16/06/2026                                              14:30:00

               1. ADD NEW EMPLOYEE

               2. INQUIRE EMPLOYEE RECORD

               3. UPDATE EMPLOYEE RECORD

               4. DELETE EMPLOYEE RECORD

               5. EXIT

               ENTER OPTION (1-5): _


 ENTER=SUBMIT  CLEAR=EXIT  PF3=EXIT
```

### Detail Screen (EMPINQ) — Add Mode
```
              *** ADD NEW EMPLOYEE ***
              =========================================

     EMPLOYEE ID  : ______
     EMPLOYEE NAME: ______________________________
     DEPARTMENT   : ____________________
     DESIGNATION  : ____________________
     SALARY       : __________
     JOIN DATE    : __________
     STATUS       : ________   (ACTIVE/INACTIVE)




 ENTER=SUBMIT  PF3=MAIN MENU  PF5=CLEAR  CLEAR=EXIT
```

## Key Concepts Demonstrated

- **Pseudo-Conversational Programming** — CICS RETURN with TRANSID and COMMAREA
- **LINKAGE SECTION / DFHCOMMAREA** — State preservation across transactions
- **BMS Map Design** — MAP/MAPSET, symbolic maps, field attributes
- **VSAM KSDS Operations** — READ, WRITE, REWRITE, DELETE with RESP handling
- **Screen Validation** — Required fields, numeric checks, error messaging
- **Cursor Positioning** — IC attribute and CURSOR option on SEND MAP
- **Attribute Control** — Dynamic PROT/UNPROT switching (inquiry vs edit mode)
- **AID Key Handling** — EIBAID checks against DFHAID values
- **Modular Program Structure** — Separate paragraphs for each operation
- **Two-Phase Delete** — Display record → confirm → execute delete

## Technologies

- **COBOL** — Business logic and file I/O
- **CICS TS** — Online transaction processing
- **BMS** — Basic Mapping Support for 3270 screens
- **VSAM** — Virtual Storage Access Method (KSDS)
- **JCL** — Job Control Language for batch operations
- **IDCAMS** — Access Method Services for VSAM
- **3270 Terminal** — IBM terminal emulation

## Run Locally (Without Mainframe)

A **local console version** (`local/EMPLOCAL.cbl`) is included that compiles and runs with **GnuCOBOL** on any Windows/Mac/Linux machine. It uses the same record layout, validation logic, and CRUD operations but replaces CICS commands with standard COBOL indexed file I/O.

### Quick Start
```bash
# Install GnuCOBOL (Ubuntu/Debian)
sudo apt install gnucobol

# Compile
cd local
cobc -x -o emplocal EMPLOCAL.cbl

# Run
./emplocal
```

See [`docs/LOCAL-SETUP-GUIDE.md`](docs/LOCAL-SETUP-GUIDE.md) for detailed Windows/Mac/Linux setup instructions with VS Code.

### CICS vs Local Version Comparison

| Aspect              | CICS Version (EMPMAIN.cbl) | Local Version (EMPLOCAL.cbl) |
|---------------------|---------------------------|------------------------------|
| File Access         | EXEC CICS READ/WRITE      | Standard COBOL READ/WRITE    |
| Screen I/O          | BMS Maps (3270)            | DISPLAY/ACCEPT (Console)     |
| State Management    | DFHCOMMAREA                | Program runs continuously    |
| File Type           | VSAM KSDS                  | Indexed (ISAM)               |
| Record Layout       | Same (120 bytes)           | Same (120 bytes)             |
| Business Logic      | Same                       | Same                         |

## Notes

- Replace `USERID` in JCL/CSD with your actual TSO/CICS user ID
- Replace `CICSTS.CICS.*` dataset names with your installation's CICS libraries
- The symbolic map in EMPMAIN.cbl is manually coded; in production, use the DSECT output from BMS assembly (Step 2 of COMPILE.jcl)
- Sample data is loaded via DEFVSAM.jcl Step 3

## Author

**Neha Nadeem**
Mainframe Developer | COBOL · CICS · VSAM · JCL

---

*This project was built as a practical learning exercise to demonstrate core CICS online application development concepts used in enterprise mainframe environments.*
