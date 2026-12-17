* ============================================================================
* Sample 46: Plain USE / BROWSE on a 10 GB .DBF (automatic USEX / BROWSEX)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\46_auto_use_over_4gb.prg
* Silent output capture:
*   DO samples\46_auto_use_over_4gb.prg WITH .T., llOk, lcOut
*
* Automatic routing is OFF by default. Turn it on with SYS(5088, 2) before the
* code is compiled, and again when the program starts. The compiler then turns ordinary statements into
* size-aware dispatchers:
*     USE <table> ...      -> DBF or FPT >= SYS(5089) MB (default 3994 = 3.9 GB)
*                              opens through USEX (64-bit DBFX engine); smaller
*                              tables open with the normal native USE.
*     USE / USE IN <x>     -> CLOSEX for DBFX aliases, native USE otherwise
*     BROWSE [flags]       -> BROWSEX window for DBFX aliases, native otherwise
* Config:  SYS(5088, 0|1|2) 0=off (default), 1=on in VFP only, 2=on everywhere
*                          (FOXP_CONFIG("autoUseX"))
*          SYS(5089, nMB)  switch threshold in MB  (FOXP_CONFIG("autoUseXMB"))
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcFolder, llMade, lcMade, lcBig, lcSmall, lcScript, lcRes, llOk, lnOldAuto
SET TALK OFF
SET SAFETY OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE
lnOldAuto = VAL(FOXP_SYS(5088))

* 1) 10 GB sparse test table (re-uses Sample 45, files kept in a temp folder)
lcFolder = ADDBS(SYS(2023)) + "foxp_autouse_" + SYS(2015) + "\"
llMade = .F.
lcMade = ""
DO (ADDBS(JUSTPATH(SYS(16))) + "45_create_10gb_dbf_test.prg") WITH .T., llMade, lcMade, m.lcFolder, 10.00, 2.50, .T., .F.
lcBig = m.lcFolder + "test_10gb.dbf"

* 2) small native table for comparison
lcSmall = m.lcFolder + "small_native.dbf"
CREATE TABLE (m.lcSmall) FREE (id I, nm C(20))
INSERT INTO small_native VALUES (1, "native row")
USE IN small_native

* 3) ordinary FoxPro code - compiled after SET LIBRARY, so it is auto-routed
TEXT TO m.lcScript NOSHOW
    LPARAMETERS tcBig, tcSmall, tlSilent
    LOCAL lcAlias, llBigX, llSmallNat, lcCode, lnTot, llClosed
    lcAlias = "big10g"

    USE (m.tcBig) IN 0 ALIAS (m.lcAlias) SHARED     && 10 GB  -> DBFX (USEX) automatically
    USE (m.tcSmall) IN 0 ALIAS small SHARED         && tiny   -> native USE, untouched

    llBigX     = DBFX_INFO("big10g") != "{}"
    llSmallNat = DBFX_INFO("small") == "{}" AND small.id == 1
    lnTot      = RecCountX("big10g")
    GOX 10000000 IN big10g
    lcCode     = ALLTRIM(big10g.code)

    IF !m.tlSilent
        SELECT big10g
        BROWSE TITLE "10 GB table opened with plain USE"   && -> BROWSEX (PageUp/PageDown over all rows)
        SELECT small
        BROWSE                                              && -> native BROWSE
    ENDIF

    USE IN big10g                                   && -> CLOSEX
    USE IN small                                    && -> native
    llClosed = !USED("big10g") AND !USED("small")
    RETURN TRANSFORM(m.llBigX) + "|" + TRANSFORM(m.llSmallNat) + "|" + TRANSFORM(m.lnTot) + "|" + ;
           m.lcCode + "|" + TRANSFORM(m.llClosed)
ENDTEXT

= FOXP_SYS(5088, 2)                                 && opt in to automatic routing
lcRes = "ERROR"
IF m.llMade AND FILE(m.lcBig)
    TRY
        lcRes = EXECSCRIPT(m.lcScript, m.lcBig, m.lcSmall, m.tlSilent)
    CATCH TO loErr
        lcRes = "ERROR " + TRANSFORM(loErr.ErrorNo) + ": " + loErr.Message
    ENDTRY
ENDIF
llOk = (LEFT(m.lcRes, 8) == ".T.|.T.|") AND ("|INV-10000000|.T." $ m.lcRes)
tcOutput = "Plain USE on 10 GB DBF: AutoX|Native|RecCountX|Row10M|Closed = " + m.lcRes

= FOXP_SYS(5088, m.lnOldAuto)
CLOSEX ALL
TRY
    ERASE (m.lcFolder + "*.*")
    RD (m.lcFolder)
CATCH
ENDTRY
= MEMX_STOP()

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, IIF(m.llOk, 64, 16), "Sample 46: Automatic USEX / BROWSEX")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
