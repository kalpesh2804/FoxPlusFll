* ============================================================================
* Sample 35: Future-Proof Pure C++ UTF-8 Regex Engine (Zero VBScript.RegExp)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\35_native_regex_engine.prg
* Silent output capture:
*   DO samples\35_native_regex_engine.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, llEmail, lcFind, lcExt, lcRep, lcSplit, lcHindi, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcHindi = STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16)
llEmail = REGEX_MATCH("Billing <accounts@company.co.in>", "^[A-Za-z0-9._%+\- <>]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}>?$")
lcFind  = REGEX_FIND("Inv #104 ($250.50) & Inv #105 ($99.00)", "#(\d+)\s+\(\$(\d+\.\d+)\)")
lcExt   = REGEX_EXTRACT("GSTIN: 24ABCDE1234F1Z5 " + m.lcHindi, "([0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z])", 1)
lcRep   = REGEX_REPLACE("Date: 2026-11-28", "(\d{4})-(\d{2})-(\d{2})", "$3/$2/$1")
lcSplit = REGEX_SPLIT("one,  two;three|four", "[,;|]\s*")

llOk = (m.llEmail AND '"104"' $ m.lcFind AND '"99.00"' $ m.lcFind AND ;
        m.lcExt == "24ABCDE1234F1Z5" AND m.lcRep == "Date: 28/11/2026" AND '"three"' $ m.lcSplit)

tcOutput = "EmailMatch=" + TRANSFORM(m.llEmail) + " | GSTIN=" + m.lcExt + " | Replace=" + m.lcRep + ;
           CHR(13)+CHR(10) + "Split=" + m.lcSplit + CHR(13)+CHR(10) + "Find=" + m.lcFind

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 35: Native UTF-8 Regex")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
