* ============================================================================
* Sample 28: App-Bound EXE Runtime & Developer Licensing (LICENSE_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\28_licensing_and_app_binding.prg
* Silent output capture:
*   DO samples\28_licensing_and_app_binding.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcMid, lcLic, lcPrg, lcPjx, lcExe, lcVerJson, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

* 1) Inspect current hardware Machine ID & license status
lcMid = LICENSE_MACHINEID()
lcLic = LICENSE_STATUS()

* 2) Build a protected EXE -> embeds RT_RCDATA #9243 App-Bound Runtime Token automatically!
lcPrg = ADDBS(SYS(2023)) + "foxp_appbound_" + SYS(2015) + ".prg"
lcPjx = FORCEEXT(m.lcPrg, "pjx")
lcExe = FORCEEXT(m.lcPrg, "exe")
STRTOFILE("QUIT" + CHR(13)+CHR(10), m.lcPrg, 0)

= EXECSCRIPT("SET PROTECTION ON")
BUILD PROJECT (m.lcPjx) FROM (m.lcPrg)
BUILD EXE (m.lcExe) FROM (m.lcPjx)

lcVerJson = VerifyProtection(m.lcExe, "", .T.)

llOk = (LEN(m.lcMid) == 39 AND '"licensed":true' $ m.lcLic AND ;
        '"sealed":true' $ m.lcVerJson AND '"encrypted":true' $ m.lcVerJson AND ;
        '"appBoundToken":true' $ m.lcVerJson)

tcOutput = "MachineID=" + m.lcMid + CHR(13)+CHR(10) + "License=" + m.lcLic + CHR(13)+CHR(10) + "EXE=" + m.lcVerJson

IF !m.tlSilent
    MESSAGEBOX("Machine ID: " + m.lcMid + CHR(13)+CHR(10) + ;
               "License Status: " + m.lcLic + CHR(13)+CHR(10) + ;
               "Protected EXE: " + m.lcVerJson, 64, "Sample 28: Licensing & App-Bound EXEs")
ENDIF

ERASE (m.lcPrg)
ERASE (m.lcPjx)
ERASE (FORCEEXT(m.lcPjx, "pjt"))
ERASE (m.lcExe)
tlPassed = m.llOk
RETURN m.llOk
