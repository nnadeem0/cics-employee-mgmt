# Menu Screen Layout (EMPMEN)

## Map Details
- **Map Name:** EMPMEN
- **Mapset:** EMPSET
- **Size:** 24 rows × 80 columns

## Screen Layout

```
Row 01, Col 20: *** EMPLOYEE MANAGEMENT SYSTEM ***     [ASKIP, BRT, BLUE]
Row 02, Col 20: =========================================  [ASKIP, BRT, BLUE]
Row 03, Col 02: DD/MM/YYYY (Date)                       [ASKIP, NORM, GREEN]
Row 03, Col 65: HH:MM:SS (Time)                         [ASKIP, NORM, GREEN]

Row 06, Col 15: 1. ADD NEW EMPLOYEE                     [ASKIP, NORM, TURQUOISE]
Row 08, Col 15: 2. INQUIRE EMPLOYEE RECORD              [ASKIP, NORM, TURQUOISE]
Row 10, Col 15: 3. UPDATE EMPLOYEE RECORD               [ASKIP, NORM, TURQUOISE]
Row 12, Col 15: 4. DELETE EMPLOYEE RECORD               [ASKIP, NORM, TURQUOISE]
Row 14, Col 15: 5. EXIT                                 [ASKIP, NORM, TURQUOISE]

Row 17, Col 15: ENTER OPTION (1-5):                     [ASKIP, NORM, GREEN]
Row 17, Col 36: _ (OPTFLD - 1 byte)                     [UNPROT, BRT, NUM, IC, FSET, YELLOW]

Row 20, Col 02: (Message Area - 76 bytes)               [ASKIP, BRT, RED]

Row 23, Col 02: ENTER=SUBMIT  CLEAR=EXIT  PF3=EXIT     [ASKIP, NORM, BLUE]
```

## Field Details

| Field  | Row | Col | Length | Attributes                | Purpose          |
|--------|-----|-----|--------|--------------------------|------------------|
| DTEFLD | 03  | 02  | 10     | ASKIP, NORM, GREEN       | Current date     |
| TIMFLD | 03  | 65  | 08     | ASKIP, NORM, GREEN       | Current time     |
| OPTFLD | 17  | 36  | 01     | UNPROT, BRT, NUM, IC, FSET, YELLOW | Menu option input |
| MSGFLD | 20  | 02  | 76     | ASKIP, BRT, RED          | Message display  |

## Attribute Notes
- **IC** (Initial Cursor): Cursor lands on OPTFLD when screen is displayed
- **NUM**: Only numeric input accepted (1-5)
- **FSET**: MDT is set so field is always transmitted on ENTER
- **ASKIP**: Auto-skip — cursor cannot enter these fields
