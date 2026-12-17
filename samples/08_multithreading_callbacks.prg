* ============================================================================
* Sample 08: Multi-Threading Engine with Progress & Finish Object Callbacks
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\08_multithreading_callbacks.prg
* Silent output capture:
*   DO samples\08_multithreading_callbacks.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrg, loTracker, lnTask, lcExpected, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPrg = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.prg")
IF FILE(m.lcPrg)
    SET PROCEDURE TO (m.lcPrg) ADDITIVE
ENDIF

lcExpected = HASH_FILE(m.lcFll, "SHA256")
loTracker  = CREATEOBJECT("SmpMtTracker")

lnTask = MT_HASHFILE(m.lcFll, m.loTracker, "OnTaskDone", "OnTaskProgress")
MT_WAIT(m.lnTask, 10000, .T.)
FOXP_SYS(5010)

llOk = (m.loTracker.nDone == 1 AND m.loTracker.cState == "DONE" AND ;
        m.loTracker.cResult == m.lcExpected AND m.loTracker.nProg >= 1)

tcOutput = "State=" + m.loTracker.cState + " | ProgressCallbacks=" + TRANSFORM(m.loTracker.nProg) + ;
           " | SHA256=" + m.loTracker.cResult

IF !m.tlSilent
    MESSAGEBOX("Background SHA-256 completed with " + TRANSFORM(m.loTracker.nProg) + ;
               " progress callbacks!" + CHR(13)+CHR(10) + m.loTracker.cResult, 64, "Sample 08: Multi-Threading")
ENDIF

MT_FREE(0)
tlPassed = m.llOk
RETURN m.llOk

DEFINE CLASS SmpMtTracker AS Custom
    nProg   = 0
    nDone   = 0
    cState  = ""
    cResult = ""

    PROCEDURE OnTaskProgress(tnTaskId, tnPct, tcState)
        THIS.nProg = THIS.nProg + 1
    ENDPROC

    PROCEDURE OnTaskDone(tnTaskId, tcState, tcResult, tcError)
        THIS.nDone   = THIS.nDone + 1
        THIS.cState  = m.tcState
        THIS.cResult = m.tcResult
    ENDPROC
ENDDEFINE
