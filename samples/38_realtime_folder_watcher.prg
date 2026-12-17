* ============================================================================
* Sample 38: Real-Time Folder Watcher (WATCH_START / WATCH_POLL / WATCH_STOP)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\38_realtime_folder_watcher.prg
* Silent output capture:
*   DO samples\38_realtime_folder_watcher.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
DECLARE Sleep IN kernel32 INTEGER dwMilliseconds
LOCAL lcFll, lcDir, lcF1, lnW, lcEvents, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcDir = ADDBS(SYS(2023)) + "foxp_watch_" + SYS(2015)
MD (m.lcDir)
lcF1 = ADDBS(m.lcDir) + "arrival_" + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16) + ".txt"

lnW = WATCH_START(m.lcDir, .T.)
Sleep(40)
STRTOFILE("v1", m.lcF1, 0)
Sleep(40)
STRTOFILE("v2 modified", m.lcF1, 0)
Sleep(40)
ERASE (m.lcF1)
Sleep(80)
lcEvents = WATCH_POLL(m.lnW)
= WATCH_STOP(m.lnW)

TRY
    RD (m.lcDir)
CATCH
ENDTRY

llOk = (m.lnW > 0 AND '"ADDED"' $ m.lcEvents AND '"REMOVED"' $ m.lcEvents)
tcOutput = "WatchHandle=" + TRANSFORM(m.lnW) + " | Events=" + m.lcEvents

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 38: Real-Time Folder Watcher")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
