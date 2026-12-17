* ============================================================================
* Sample 19: 64-Bit ODBC Bridge (ODBCX_*) for x64 Drivers from 32-bit VFP 9
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\19_sidecar_64bit_odbc.prg
* Silent output capture:
*   DO samples\19_sidecar_64bit_odbc.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcDrivers, lcDir, lcCsv, lnConn, lnRows, lcJson, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcJson = ""
lcDrivers = ODBCX_DRIVERS()
llOk      = (LEFT(m.lcDrivers, 1) == "[")

IF "Microsoft Access Text Driver" $ m.lcDrivers
    lcDir = ADDBS(SYS(2023)) + "foxp_odbc_" + SYS(2015)
    MD (m.lcDir)
    lcCsv = ADDBS(m.lcDir) + "items.csv"
    STRTOFILE("id,name,amt" + CHR(13)+CHR(10) + "1,Alpha,10.5" + CHR(13)+CHR(10) + "2,Beta,20.5" + CHR(13)+CHR(10), m.lcCsv, 0)

    lnConn = ODBCX_CONNECT("Driver={Microsoft Access Text Driver (*.txt, *.csv)};Dbq=" + m.lcDir + ";Extensions=asc,csv,tab,txt;")
    IF m.lnConn > 0
        lnRows = ODBCX_TOCURSOR(m.lnConn, "SELECT id, name, amt FROM items.csv ORDER BY id", "curSmpOdbc")
        lcJson = ODBCX_QUERYJSON(m.lnConn, "SELECT name FROM items.csv WHERE id = 2")
        llOk   = m.llOk AND (m.lnRows == 2 AND "Beta" $ m.lcJson AND RECCOUNT("curSmpOdbc") == 2)
        = ODBCX_DISCONNECT(m.lnConn)
        USE IN SELECT("curSmpOdbc")
    ELSE
        llOk = .F.
    ENDIF
    ERASE (m.lcCsv)
    TRY
        RD (m.lcDir)
    CATCH
    ENDTRY
ENDIF

tcOutput = "Drivers=" + LEFT(m.lcDrivers, 220) + IIF(!EMPTY(m.lcJson), CHR(13)+CHR(10) + "Query=" + m.lcJson, "")

IF !m.tlSilent
    MESSAGEBOX("64-bit ODBC Drivers:" + CHR(13)+CHR(10) + LEFT(m.lcDrivers, 500), 64, "Sample 19: 64-Bit ODBC (ODBCX_*)")
ENDIF

= MEMX_STOP()
tlPassed = m.llOk
RETURN m.llOk
