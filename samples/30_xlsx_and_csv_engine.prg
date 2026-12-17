* ============================================================================
* Sample 30: Zero-Office Excel (.XLSX) & RFC-4180 CSV Export / Import Engine
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\30_xlsx_and_csv_engine.prg
* Silent output capture:
*   DO samples\30_xlsx_and_csv_engine.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcXlsx, lcCsv, lcSheets, lcJson, lnExpX, lnImpX, lnExpC, lnImpC, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

CREATE CURSOR curSmpOffice (id I, party C(60) NOCPTRANS, amt N(12,2), active L, billdt D)
INSERT INTO curSmpOffice VALUES (101, "Alpha " + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16), 1250.75, .T., DATE(2026, 11, 28))
INSERT INTO curSmpOffice VALUES (102, 'Quoted, "Beta" ' + STRCONV("E4B8ADE69687", 16), 999.00, .F., DATE(2026, 11, 29))

lcXlsx = ADDBS(SYS(2023)) + "foxp_off_" + SYS(2015) + ".xlsx"
lcCsv  = ADDBS(SYS(2023)) + "foxp_off_" + SYS(2015) + ".csv"

lnExpX   = XLSX_EXPORT("curSmpOffice", m.lcXlsx, "Invoices", .T.)
lcSheets = XLSX_SHEETS(m.lcXlsx)
lcJson   = XLSX_READJSON(m.lcXlsx, "Invoices", .T.)
lnImpX   = XLSX_IMPORT(m.lcXlsx, "curXlsBack", 1, .T.)

lnExpC = CSV_EXPORT("curSmpOffice", m.lcCsv, ",", .T., .T.)
lnImpC = CSV_IMPORT(m.lcCsv, "curCsvBack", ",", .T.)

GO TOP IN curSmpOffice
GO TOP IN curXlsBack
GO BOTTOM IN curCsvBack

llOk = (m.lnExpX == 2 AND '"Invoices"' $ m.lcSheets AND m.lnImpX == 2 AND ;
        ALLTRIM(curXlsBack.party) == ALLTRIM(curSmpOffice.party) AND ;
        m.lnExpC == 2 AND m.lnImpC == 2 AND "Beta" $ curCsvBack.party)

tcOutput = "XLSX Export=" + TRANSFORM(m.lnExpX) + " Sheets=" + m.lcSheets + " Import=" + TRANSFORM(m.lnImpX) + ;
           " | CSV Export=" + TRANSFORM(m.lnExpC) + " Import=" + TRANSFORM(m.lnImpC) + CHR(13)+CHR(10) + ;
           "XLSX JSON=" + m.lcJson

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 30: Zero-Office XLSX & CSV")
ENDIF

USE IN SELECT("curSmpOffice")
USE IN SELECT("curXlsBack")
USE IN SELECT("curCsvBack")
ERASE (m.lcXlsx)
ERASE (m.lcCsv)
tlPassed = m.llOk
RETURN m.llOk
