* ============================================================================
* Sample 14: Anti-Hook Guard, SET PROTECTION ON/OFF & BUILD EXE Sealing
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\14_antihook_and_exe_protection.prg
* Silent output capture:
*   DO samples\14_antihook_and_exe_protection.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrg, lcPjx, lcExe, lcVerJson, lcProt, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPrg = ADDBS(SYS(2023)) + "foxp_prot_" + SYS(2015) + ".prg"
lcPjx = FORCEEXT(m.lcPrg, "pjx")
lcExe = FORCEEXT(m.lcPrg, "exe")
STRTOFILE("QUIT" + CHR(13)+CHR(10), m.lcPrg, 0)

= EXECSCRIPT("SET PROTECTION ON")
BUILD PROJECT (m.lcPjx) FROM (m.lcPrg)
BUILD EXE (m.lcExe) FROM (m.lcPjx)

lcProt    = PROTECT_STATUS()
lcVerJson = VerifyProtection(m.lcExe, "", .T.)

llOk = (FOXP_SYS(5003) == "1" AND VerifyProtection(m.lcExe) AND ;
        '"status":"VERIFIED"' $ m.lcVerJson AND '"encrypted":true' $ m.lcVerJson AND ;
        '"iatLockedReadOnly":true' $ m.lcProt)

tcOutput = m.lcVerJson

IF !m.tlSilent
    MESSAGEBOX("Sealed EXE Verification:" + CHR(13)+CHR(10) + m.lcVerJson, 64, "Sample 14: Anti-Hook & Protection")
ENDIF

ERASE (m.lcPrg)
ERASE (m.lcPjx)
ERASE (FORCEEXT(m.lcPjx, "pjt"))
ERASE (m.lcExe)
tlPassed = m.llOk
RETURN m.llOk
