* ============================================================================
* Sample 01: Zero-API Quick Start & Native FoxPro SET Commands
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\01_quickstart_set_commands.prg
* Silent output capture:
*   DO samples\01_quickstart_set_commands.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcVer, lcRes, lcState
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcVer = FOXP_VERSION()

* Query & toggle core runtime modes with standard VFP SET commands via runtime compiler:
lcState = EXECSCRIPT( ;
    'LOCAL lcDef, llUOff, llLOff' + CHR(13)+CHR(10) + ;
    'lcDef = SET("UNICODE") + "|" + SET("LARGEDBF") + "|" + SET("PROTECTION")' + CHR(13)+CHR(10) + ;
    'SET UNICODE OFF' + CHR(13)+CHR(10) + ;
    'llUOff = (SET("UNICODE") == "OFF" AND !UNICODE_STATUS())' + CHR(13)+CHR(10) + ;
    'SET UNICODE ON' + CHR(13)+CHR(10) + ;
    'SET LARGEDBF OFF' + CHR(13)+CHR(10) + ;
    'llLOff = (SET("LARGEDBF") == "OFF" AND !LARGEDBF_STATUS())' + CHR(13)+CHR(10) + ;
    'SET LARGEDBF ON' + CHR(13)+CHR(10) + ;
    'RETURN m.lcDef + "|" + TRANSFORM(m.llUOff) + "|" + TRANSFORM(m.llLOff) + "|" + SET("UNICODE") + "|" + SET("LARGEDBF")')

lcRes = "Version: " + m.lcVer + CHR(13)+CHR(10) + ;
        "State: " + m.lcState + CHR(13)+CHR(10) + ;
        "OS()=" + OS() + " | Real Windows: " + FOXP_OS()
tcOutput = m.lcRes

IF !m.tlSilent
    MESSAGEBOX(m.lcRes, 64, "Sample 01: FoxPlus Quick Start")
ENDIF

tlPassed = (m.lcState == "ON|ON|ON|.T.|.T.|ON|ON")
RETURN m.tlPassed
