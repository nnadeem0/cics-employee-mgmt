# Complete Beginner Guide: Run COBOL Locally with VS Code

## IMPORTANT — Pehle Yeh Samajh Lo

CICS ek **IBM Mainframe product** hai — yeh directly laptop pe nahi chalta.  
Lekin hum **GnuCOBOL** (free COBOL compiler) use karke same project ka local version  
bana sakte hain jo tumhare laptop pe compile aur run hoga.

**Kya local version mein hoga:**
- Same Employee Management logic (Add, Inquiry, Update, Delete)
- Same COBOL program structure, paragraphs, file handling
- Indexed file (ISAM) instead of VSAM — concept same hai
- Console-based menu instead of BMS screens — logic same hai
- Same validation, same record layout, same copybooks

**Kya nahi hoga (kyunke yeh mainframe-only hain):**
- EXEC CICS commands (SEND MAP, RECEIVE MAP, etc.)
- BMS Maps / 3270 screens
- DFHCOMMAREA (kyunke pseudo-conversational CICS concept hai)

---

## STEP 1: Install GnuCOBOL

### Windows:
1. Download GnuCOBOL from:  
   **https://sourceforge.net/projects/gnucobol/files/**  
   → Download latest `gnucobol-3.x-mingw` version

2. Ya easier method — **MSYS2 use karo:**
   - Download MSYS2 from: **https://www.msys2.org**
   - Install karo (default settings)
   - MSYS2 terminal kholo aur type karo:
   ```bash
   pacman -S mingw-w64-x86_64-gnucobol
   ```
   - Done! GnuCOBOL install ho gaya

3. **Verify installation** — terminal mein type karo:
   ```bash
   cobc --version
   ```
   Agar version number aaye toh sahi install hua.

### Mac:
```bash
brew install gnucobol
```

### Linux (Ubuntu/Debian):
```bash
sudo apt update
sudo apt install gnucobol
```

---

## STEP 2: VS Code Setup

### 2a. Install VS Code
- Download from: **https://code.visualstudio.com**
- Install karo (default settings, sab Next Next karo)

### 2b. Install COBOL Extension
1. VS Code kholo
2. Left side mein **Extensions icon** click karo (ya `Ctrl+Shift+X`)
3. Search karo: **"COBOL"**
4. Install karo: **"Broadcom COBOL"** (by Broadcom Inc.)
   - Yeh syntax highlighting aur autocomplete dega

### 2c. Install Code Runner Extension (Optional but helpful)
1. Extensions mein search: **"Code Runner"**
2. Install karo
3. Ab tum directly VS Code se run kar sakte ho

---

## STEP 3: Project Folder Banao

1. Apne computer mein ek folder banao:
   ```
   C:\Projects\cics-employee-mgmt\
   ```
   (Mac/Linux: `~/Projects/cics-employee-mgmt/`)

2. VS Code mein:
   - `File` → `Open Folder` → yeh folder select karo

3. Folder structure aisi honi chahiye:
   ```
   cics-employee-mgmt/
   ├── src/
   │   ├── cobol/
   │   │   ├── EMPMAIN.cbl          ← Original CICS version (reference)
   │   │   └── EMPLOCAL.cbl         ← LOCAL runnable version ★
   │   ├── bms/
   │   │   └── EMPMAPS.bms          ← BMS Map source (reference)
   │   └── copybook/
   │       ├── EMPREC.cpy
   │       └── EMPCOMM.cpy
   ├── local/
   │   └── EMPLOCAL.cbl             ← Copy here for easy compile
   ├── data/
   │   └── (employee.dat will be created when you run)
   ├── jcl/
   │   ├── DEFVSAM.jcl
   │   ├── COMPILE.jcl
   │   └── CSDDEFS.jcl
   ├── docs/
   ├── README.md
   └── .gitignore
   ```

---

## STEP 4: Compile Karo

Terminal kholo VS Code mein (`Ctrl+` ` ya Terminal → New Terminal):

```bash
cd local
cobc -x -o emplocal EMPLOCAL.cbl
```

**Explanation:**
- `cobc` = GnuCOBOL compiler
- `-x` = executable banao
- `-o emplocal` = output file name
- `EMPLOCAL.cbl` = source file

Agar **koi error nahi** aaya, toh `emplocal` (ya `emplocal.exe` Windows pe) ban gaya.

---

## STEP 5: Run Karo

```bash
./emplocal
```

Windows pe:
```bash
emplocal.exe
```

Ab tumhare terminal mein Employee Management menu dikhega!

---

## STEP 6: GitHub Pe Push Karo

### 6a. Git Install Karo (agar nahi hai)
- Download: **https://git-scm.com/downloads**
- Install (default settings)

### 6b. GitHub Account Banao (agar nahi hai)
- Go to: **https://github.com**
- Sign up karo

### 6c. GitHub Pe New Repository Banao
1. GitHub.com pe login karo
2. Click **"+"** → **"New repository"**
3. Name: `cics-employee-mgmt`
4. Description: `COBOL/CICS Employee Management System - Online Transaction Processing`
5. Public select karo
6. **DO NOT** check "Add a README" (humara already hai)
7. Click **"Create repository"**

### 6d. Code Push Karo
VS Code terminal mein:

```bash
# Project folder mein jao
cd C:\Projects\cics-employee-mgmt

# Git initialize
git init

# Sab files add karo
git add .

# First commit
git commit -m "CICS Employee Management System - COBOL/CICS/VSAM/BMS project"

# GitHub remote add karo (apna username dalo)
git remote add origin https://github.com/YOUR_USERNAME/cics-employee-mgmt.git

# Push karo
git branch -M main
git push -u origin main
```

Pehli baar push karte waqt GitHub login popup aayega — apna username/password ya token dalo.

---

## Troubleshooting

### "cobc: command not found"
→ GnuCOBOL sahi se install nahi hua. PATH mein add karo:
- Windows: System Properties → Environment Variables → PATH mein GnuCOBOL bin folder add karo
- MSYS2 use karo (easier)

### "git: command not found"  
→ Git install karo: https://git-scm.com/downloads
→ Terminal restart karo after install

### Compile errors
→ EMPLOCAL.cbl file check karo — yeh standard COBOL hai, EXEC CICS nahi hona chahiye isme
→ Column 7-72 ke beech code hona chahiye (fixed format)

### "Permission denied" on run
→ Linux/Mac pe: `chmod +x emplocal` phir `./emplocal`

---

## BONUS: Real Mainframe Access (Free!)

Agar asli CICS environment pe deploy karna hai:

### IBM Z Xplore (formerly Master the Mainframe)
1. Go to: **https://www.ibm.com/z/resources/zxplore**
2. Free account banao
3. Tumhe **real z/OS mainframe access** milega browser se
4. TSO/ISPF, JCL submit, COBOL compile — sab kar sakte ho
5. CICS wala original version wahan deploy ho sakta hai

Yeh IBM ka official free learning platform hai — resume pe bhi acha lagta hai!
