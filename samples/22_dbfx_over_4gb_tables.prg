* ============================================================================
* Sample 22: Clean-Room >4 GB .DBF/.FPT Engine (USEX, SCANX, GOX, BOFX, DBFX_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\22_dbfx_over_4gb_tables.prg
* Silent output capture:
*   DO samples\22_dbfx_over_4gb_tables.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcDbf, lcFpt, lnLf, lnTarget, lcScript, lcRes, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

* Create a 4.60 GB NTFS sparse .DBF (> 4,294,967,296 bytes, 0 physical disk overhead)
lcDbf = ADDBS(SYS(2023)) + "foxp_big5g_" + SYS(2015) + ".dbf"
lcFpt = FORCEEXT(m.lcDbf, "fpt")
= DBFX_CREATE(m.lcDbf, "id I, code C(20), amt N(12,2), note M, pad1 C(220), pad2 C(220)", .T.)
* Header=488 (32+6*32+1+263 = 488), RecLen=481 -> 9,600,000 rows = ~4.61 GB
lnTarget = 488 + (9600000 * 481)
lnLf = LF_OPEN(m.lcDbf, 2, .T.)
IF m.lnLf > 0
    = LF_SEEK(m.lnLf, m.lnTarget, 0)
    = LF_SETEND(m.lnLf)
    = LF_CLOSE(m.lnLf)
ENDIF

TEXT TO m.lcScript NOSHOW
    LPARAMETERS tcDbf
    LOCAL lnTot, lnRec, llBof, llEof, lnCnt
    USEX (m.tcDbf) IN 0 ALIAS big5g PAGE 20
    SELECT big5g
    lnTot = RecCountX("big5g")
    APPENDX BLANK
    lnRec = RecNoX("big5g")
    REPLACE id WITH 9600001, code WITH "PAST_4GB", amt WITH 9876.54, note WITH "UTF8 Memo Past 4 GB!"
    COMMITX
    CLOSEX IN SELECT("big5g")

    USEX (m.tcDbf) ALIAS big5g PAGE 20
    GOX 9600001 IN big5g
    = DBFX_SKIP(-1, "big5g")
    = DBFX_GOTO(1, "big5g")
    = DBFX_SKIP(-1, "big5g")
    llBof = BofX("big5g")
    GOX BOTTOM IN big5g
*   BROWSEX IN big5g TITLE "4.61 GB Customer Table"  && PageUp/PageDown + Status Bar record pointer!
    = DBFX_SKIP(1, "big5g")
    llEof = EofX("big5g")
    CLOSEX ALL
    RETURN TRANSFORM(m.lnTot) + "|" + TRANSFORM(m.lnRec) + "|" + TRANSFORM(m.llBof) + "|" + ;
           TRANSFORM(m.llEof) + "|" + TRANSFORM(!USED("big5g"))
ENDTEXT
lcRes = EXECSCRIPT(m.lcScript, m.lcDbf)
llOk  = (m.lcRes == "9600000|9600001|.T.|.T.|.T.")
tcOutput = "4.61 GB Sparse DBF RecCount|AppendedRecNo|BOFX|EOFX|Closed = " + m.lcRes

IF !m.tlSilent
    MESSAGEBOX("4.61 GB .DBF Test Result: " + m.lcRes, 64, "Sample 22: >4 GB DBF Engine (USEX)")
ENDIF

ERASE (m.lcDbf)
ERASE (m.lcFpt)
= MEMX_STOP()
tlPassed = m.llOk
RETURN m.llOk
