* ============================================================================
* Sample 09: Zero-Touch Unicode .FRX Reporting (GDI+ PNG / Preview)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\09_unicode_frx_reporting.prg
* Silent output capture:
*   DO samples\09_unicode_frx_reporting.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrg, lcFrx, lcPng, lnPages, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPrg = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.prg")
IF !FILE(m.lcPrg)
    RETURN .F.
ENDIF
SET PROCEDURE TO (m.lcPrg) ADDITIVE

CREATE CURSOR curSmpRep (id I, party C(60) NOCPTRANS, notes M NOCPTRANS)
INSERT INTO curSmpRep VALUES (1, STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16), ;
    "Gujarati: " + STRCONV("E0AAAEE0AB81E0AA9CE0AAB0E0AAAEE0AAAE", 16))
GO TOP IN curSmpRep

lcFrx = ADDBS(SYS(2023)) + "foxp_rep_" + SYS(2015) + ".frx"
lcPng = FORCEEXT(m.lcFrx, "png")

= FoxPlus_CreateSampleFrx(m.lcFrx, "curSmpRep", "Unicode Invoice - " + STRCONV("E4B8ADE69687", 16))
lnPages = FoxPlus_ReportToPng(m.lcFrx, m.lcPng, 1, "curSmpRep")
llOk = (m.lnPages >= 1 AND FILE(m.lcPng) AND LEFT(FILETOSTR(m.lcPng), 4) == CHR(0x89) + "PNG")
tcOutput = "Rendered Pages=" + TRANSFORM(m.lnPages) + " | PNG Valid=" + TRANSFORM(m.llOk) + ;
           " | Size=" + TRANSFORM(LEN(FILETOSTR(m.lcPng))) + " bytes"

IF !m.tlSilent
    SET REPORTBEHAVIOR 90
    REPORT FORM (m.lcFrx) PREVIEW
ENDIF

ERASE (m.lcFrx)
ERASE (FORCEEXT(m.lcFrx, "frt"))
ERASE (m.lcPng)
USE IN SELECT("curSmpRep")
tlPassed = m.llOk
RETURN m.llOk
