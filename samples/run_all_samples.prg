* ============================================================================
* run_all_samples.prg
* Compiles and runs every numbered sample (01_*.prg .. 29_*.prg) in samples\
* and saves all pass/fail results + captured outputs to sample_outputs.txt.
*
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\run_all_samples.prg
*
* Silent batch mode:
*   DO samples\run_all_samples.prg WITH .T.
* ============================================================================
LPARAMETERS tlSilent, tcOutFile
LOCAL lcDir, lcOutPath, lcParentFxp, lcPrg, lcErrFile, lcSampleOut
LOCAL lnCnt, lnI, lnPass, lnFail, ltStart, lnElapsed, llOk, lcSummary
LOCAL ARRAY laFiles[1], laLines[1]
LOCAL lnLineCnt, lnL, lcLogBlock

SET TALK OFF
SET SAFETY OFF

lcDir = ADDBS(JUSTPATH(FULLPATH(SYS(16))))
IF VARTYPE(m.tcOutFile) == "C" AND !EMPTY(m.tcOutFile)
    lcOutPath = ALLTRIM(m.tcOutFile)
ELSE
    lcOutPath = m.lcDir + "sample_outputs.txt"
ENDIF

ERASE (m.lcOutPath)
STRTOFILE("FoxPlus Sample Suite Output Log (" + TTOC(DATETIME()) + ")" + CHR(13)+CHR(10) + ;
          REPLICATE("=", 76) + CHR(13)+CHR(10), m.lcOutPath, 0)

lnCnt = ADIR(laFiles, m.lcDir + "??_*.prg")
= ASORT(laFiles, 1)

lnPass = 0
lnFail = 0

FOR lnI = 1 TO m.lnCnt
    IF UPPER(ALLTRIM(laFiles[m.lnI, 1])) == "RUN_ALL_SAMPLES.PRG"
        LOOP
    ENDIF

    lcPrg     = m.lcDir + laFiles[m.lnI, 1]
    lcErrFile = FORCEEXT(m.lcPrg, "err")
    ERASE (m.lcErrFile)
    TRY
        ERASE (FORCEEXT(m.lcPrg, "fxp"))
    CATCH
    ENDTRY

    COMPILE (m.lcPrg)
    IF FILE(m.lcErrFile)
        lnFail = m.lnFail + 1
        STRTOFILE("[FAIL COMPILE] " + laFiles[m.lnI, 1] + CHR(13)+CHR(10) + ;
                  "  " + FILETOSTR(m.lcErrFile) + CHR(13)+CHR(10), m.lcOutPath, 1)
        LOOP
    ENDIF

    llOk        = .F.
    lcSampleOut = ""
    ltStart     = SECONDS()
    TRY
        DO (m.lcPrg) WITH .T., llOk, lcSampleOut
    CATCH TO loEx
        llOk        = .F.
        lcSampleOut = "EXCEPTION #" + TRANSFORM(loEx.ErrorNo) + " @ line " + ;
                      TRANSFORM(loEx.LineNo) + ": " + loEx.Message
    ENDTRY
    lnElapsed = SECONDS() - m.ltStart
    IF m.lnElapsed < 0
        lnElapsed = m.lnElapsed + 86400
    ENDIF

    IF VARTYPE(m.llOk) == "L" AND m.llOk
        lnPass = m.lnPass + 1
        lcLogBlock = "[PASS] " + laFiles[m.lnI, 1] + " (" + ALLTRIM(TRANSFORM(m.lnElapsed, "9999.99")) + "s)" + CHR(13)+CHR(10)
    ELSE
        lnFail = m.lnFail + 1
        lcLogBlock = "[FAIL] " + laFiles[m.lnI, 1] + " (" + ALLTRIM(TRANSFORM(m.lnElapsed, "9999.99")) + "s)" + CHR(13)+CHR(10)
    ENDIF

    IF VARTYPE(m.lcSampleOut) == "C" AND !EMPTY(m.lcSampleOut)
        lnLineCnt = ALINES(laLines, STRTRAN(m.lcSampleOut, CHR(13)+CHR(10), CHR(10)), 0, CHR(10))
        FOR lnL = 1 TO m.lnLineCnt
            IF !EMPTY(ALLTRIM(laLines[m.lnL]))
                lcLogBlock = m.lcLogBlock + "  " + laLines[m.lnL] + CHR(13)+CHR(10)
            ENDIF
        ENDFOR
    ENDIF
    STRTOFILE(m.lcLogBlock + CHR(13)+CHR(10), m.lcOutPath, 1)

    CLEAR PROGRAM (FORCEEXT(m.lcPrg, "fxp"))
    TRY
        ERASE (FORCEEXT(m.lcPrg, "fxp"))
    CATCH
    ENDTRY
ENDFOR

SET PROCEDURE TO
SET LIBRARY TO

FOR lnI = 1 TO m.lnCnt
    TRY
        ERASE (m.lcDir + FORCEEXT(laFiles[m.lnI, 1], "fxp"))
        ERASE (m.lcDir + FORCEEXT(laFiles[m.lnI, 1], "err"))
    CATCH
    ENDTRY
ENDFOR

lcParentFxp = FULLPATH(m.lcDir + "..\Install_IntelliSense.fxp")
IF FILE(m.lcParentFxp)
    TRY
        ERASE (m.lcParentFxp)
    CATCH
    ENDTRY
ENDIF

lcSummary = "SAMPLES_PASS=" + TRANSFORM(m.lnPass) + " SAMPLES_FAIL=" + TRANSFORM(m.lnFail)
STRTOFILE(REPLICATE("=", 76) + CHR(13)+CHR(10) + m.lcSummary + CHR(13)+CHR(10), m.lcOutPath, 1)

IF !m.tlSilent
    MESSAGEBOX(m.lcSummary + CHR(13)+CHR(10) + "Output saved to: " + m.lcOutPath, ;
               IIF(m.lnFail == 0, 64, 16), "FoxPlus Sample Runner")
ENDIF

RETURN (m.lnFail == 0)
