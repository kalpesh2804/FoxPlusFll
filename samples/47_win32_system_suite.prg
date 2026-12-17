* ============================================================================
* Sample 47: Win32 System Suite (Registry, INI, Ping/Net, Process, Printer,
*            Services, File Version, Disk, Power, Monitors & Keyboard)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\47_win32_system_suite.prg
* Silent output capture:
*   DO samples\47_win32_system_suite.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcSubKey, llRegOk, lcIni, llIniOk, lcPing, lcAdapters
LOCAL lcRun, lcProcs, lcMtx1, lcMtx2, llMtx1, llMtx2, lcDefPrn, lcPrns, lcSvc, lcVer
LOCAL lcDisk, lcSys, lcPwr, lcMon, lcKbd, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

* 1) Registry & INI (UTF-8 safe, zero registry.vcx)
lcSubKey = "Software\FoxPlus\Sample47_" + SYS(2015)
= REG_SET("HKCU", m.lcSubKey, "AppTitle", "FoxPlus नमस्ते")
= REG_SET("HKCU", m.lcSubKey, "MaxUsers", 250)
llRegOk = (REG_GET("HKCU", m.lcSubKey, "AppTitle") == "FoxPlus नमस्ते" AND ;
           REG_GET("HKCU", m.lcSubKey, "MaxUsers") == 250 AND ;
           '"AppTitle"' $ REG_ENUM("HKCU", m.lcSubKey))
= REG_DEL("HKCU", m.lcSubKey)

lcIni = ADDBS(SYS(2023)) + "foxplus_s47_" + SYS(2015) + ".ini"
= INI_SET(m.lcIni, "Database", "Server", "127.0.0.1")
llIniOk = (INI_GET(m.lcIni, "Database", "Server") == "127.0.0.1" AND ;
           '"Database"' $ INI_SECTIONS(m.lcIni))
ERASE (m.lcIni)

* 2) Network: Loopback ICMP Ping & Adapter list
lcPing     = NET_PING("127.0.0.1", 1000, 1)
lcAdapters = NET_ADAPTERS()

* 3) Process execution (stdout capture), process list & single-instance mutex
lcRun   = PROC_RUN("cmd.exe", "/c echo FOXPLUS_WIN32_OK", "", .T., 5000)
lcProcs = PROC_LIST("vfp9")
lcMtx1  = "Global\FoxPlus_S47_" + SYS(2015)
llMtx1  = APP_MUTEX(m.lcMtx1)
= APP_MUTEX(m.lcMtx1, .T.)
lcMtx2  = "FoxPlus_S47_Unique_" + TRANSFORM(_VFP.ProcessId)
llMtx2  = APP_MUTEX(m.lcMtx2)
= APP_MUTEX(m.lcMtx2, .T.)

* 4) Printers, Services & Version Info
lcDefPrn = PRINTER_GETDEFAULT()
lcPrns   = PRINTER_LIST()
lcSvc    = SVC_STATUS("Spooler")
lcVer    = FILE_VERSIONINFO(m.lcFll)

* 5) Disk Space, System Info, Power, Monitors & Keyboard
lcDisk = SYS_DISKSPACE("C:\")
lcSys  = SYS_INFO()
lcPwr  = PWR_STATUS()
lcMon  = MON_LIST()
lcKbd  = KBD_GETLAYOUT()

llOk = (m.llRegOk AND m.llIniOk AND ;
        '"ok":true' $ m.lcPing AND ;
        '"exitCode":0' $ m.lcRun AND "FOXPLUS_WIN32_OK" $ m.lcRun AND ;
        "vfp9.exe" $ LOWER(m.lcProcs) AND ;
        m.llMtx1 AND m.llMtx2 AND ;
        !EMPTY(m.lcSvc) AND '"fileVersion"' $ m.lcVer AND ;
        '"freeBytes"' $ m.lcDisk AND '"cpuCores"' $ m.lcSys AND ;
        '"primary":true' $ m.lcMon AND '"klid"' $ m.lcKbd)

tcOutput = "Ping=" + m.lcPing + CHR(13)+CHR(10) + ;
           "ProcRun=" + m.lcRun + CHR(13)+CHR(10) + ;
           "DefaultPrinter=" + m.lcDefPrn + " | Spooler=" + m.lcSvc + CHR(13)+CHR(10) + ;
           "FllVer=" + m.lcVer + CHR(13)+CHR(10) + ;
           "DiskC=" + m.lcDisk + CHR(13)+CHR(10) + ;
           "Sys=" + m.lcSys + CHR(13)+CHR(10) + ;
           "Power=" + m.lcPwr + " | Kbd=" + m.lcKbd

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 47: Win32 System Suite")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
