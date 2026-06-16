# Detail Screen Layout (EMPINQ)

## Map Details
- **Map Name:** EMPINQ
- **Mapset:** EMPSET
- **Size:** 24 rows × 80 columns
- **Usage:** Shared screen for Add, Inquire, Update, and Delete operations

## Screen Layout

```
Row 01, Col 20: (Dynamic Title - 40 bytes)              [ASKIP, BRT, BLUE]
Row 02, Col 20: =========================================  [ASKIP, BRT, BLUE]

Row 04, Col 05: EMPLOYEE ID  :                          [ASKIP, NORM, GREEN]
Row 04, Col 21: ______ (EMPID - 6 bytes)                [UNPROT, BRT, NUM, IC, FSET, YELLOW]

Row 06, Col 05: EMPLOYEE NAME:                          [ASKIP, NORM, GREEN]
Row 06, Col 21: ______________________________ (30 bytes) [UNPROT, BRT, FSET, YELLOW]

Row 08, Col 05: DEPARTMENT   :                          [ASKIP, NORM, GREEN]
Row 08, Col 21: ____________________ (20 bytes)         [UNPROT, BRT, FSET, YELLOW]

Row 10, Col 05: DESIGNATION  :                          [ASKIP, NORM, GREEN]
Row 10, Col 21: ____________________ (20 bytes)         [UNPROT, BRT, FSET, YELLOW]

Row 12, Col 05: SALARY       :                          [ASKIP, NORM, GREEN]
Row 12, Col 21: __________ (10 bytes)                   [UNPROT, BRT, NUM, FSET, YELLOW]

Row 14, Col 05: JOIN DATE    :                          [ASKIP, NORM, GREEN]
Row 14, Col 21: __________ (10 bytes)                   [UNPROT, BRT, FSET, YELLOW]

Row 16, Col 05: STATUS       :                          [ASKIP, NORM, GREEN]
Row 16, Col 21: ________ (8 bytes)                      [UNPROT, BRT, FSET, YELLOW]
Row 16, Col 30: (ACTIVE/INACTIVE)                       [ASKIP, NORM, TURQUOISE]

Row 18, Col 05: (Confirmation prompt - 50 bytes)        [ASKIP, BRT, RED]
Row 18, Col 56: _ (CNFINP - 1 byte)                    [UNPROT, BRT, FSET, YELLOW]

Row 20, Col 02: (Message Area - 76 bytes)               [ASKIP, BRT, RED]

Row 23, Col 02: ENTER=SUBMIT  PF3=MAIN MENU  PF5=CLEAR  CLEAR=EXIT  [ASKIP, NORM, BLUE]
```

## Field Details

| Field   | Row | Col | Length | Attributes                         | Purpose               |
|---------|-----|-----|--------|------------------------------------|----------------------|
| SCRTITL | 01  | 20  | 40     | ASKIP, BRT, BLUE                   | Dynamic screen title  |
| EMPID   | 04  | 21  | 06     | UNPROT, BRT, NUM, IC, FSET, YELLOW | Employee ID input     |
| EMPNM   | 06  | 21  | 30     | UNPROT, BRT, FSET, YELLOW          | Employee name         |
| EMPDPT  | 08  | 21  | 20     | UNPROT, BRT, FSET, YELLOW          | Department            |
| EMPDES  | 10  | 21  | 20     | UNPROT, BRT, FSET, YELLOW          | Designation           |
| EMPSAL  | 12  | 21  | 10     | UNPROT, BRT, NUM, FSET, YELLOW     | Salary (numeric only) |
| EMPJDT  | 14  | 21  | 10     | UNPROT, BRT, FSET, YELLOW          | Join date             |
| EMPSTS  | 16  | 21  | 08     | UNPROT, BRT, FSET, YELLOW          | Status                |
| CNFFLD  | 18  | 05  | 50     | ASKIP, BRT, RED                    | Confirm delete prompt |
| CNFINP  | 18  | 56  | 01     | UNPROT, BRT, FSET, YELLOW          | Y/N confirmation      |
| MSGFL2  | 20  | 02  | 76     | ASKIP, BRT, RED                    | Message display       |

## Dynamic Behavior by Operation

| Operation | Title Shown                        | Fields         | Confirmation |
|-----------|-----------------------------------|----------------|--------------|
| ADD       | *** ADD NEW EMPLOYEE ***          | All UNPROT      | Hidden       |
| INQUIRE   | *** INQUIRE EMPLOYEE RECORD ***   | All PROT (read-only) | Hidden  |
| UPDATE    | *** UPDATE EMPLOYEE RECORD ***    | All UNPROT      | Hidden       |
| DELETE    | *** DELETE EMPLOYEE RECORD ***    | All PROT (read-only) | Shown (Y/N) |

## Attribute Switching
In **Inquire** and **Delete** modes, all data fields are dynamically changed to `PROT/BRT` (protected, bright) to prevent editing. In **Add** and **Update** modes, fields remain `UNPROT/BRT` for user input.
