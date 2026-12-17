* ============================================================================
* Sample 17: 64-Bit Companion Sidecar RAM (>4 GB) & Key-Value Store (MEMX_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\17_sidecar_64bit_memory_kv.prg
* Silent output capture:
*   DO samples\17_sidecar_64bit_memory_kv.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lnH, lnOff, lcSample, lcRead, lcFile, lcStat, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

= MEMX_START()
lnH      = MEMX_ALLOC(6442450944)  && Reserve 6.0 GB in x64 RAM (beyond 32-bit VFP 4 GB wall!)
lnOff    = 5905580032              && Write at 5.50 GB offset
lcSample = "MEMX_64BIT|" + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16) + "|" + CHR(0) + CHR(255)
= MEMX_WRITE(m.lnH, m.lnOff, m.lcSample)
lcRead = MEMX_READ(m.lnH, m.lnOff, LEN(m.lcSample))

* Direct sidecar RAM -> disk export without passing through VFP RAM
lcFile = ADDBS(SYS(2023)) + "foxp_memx_" + SYS(2015) + ".bin"
= MEMX_TOFILE(m.lnH, m.lcFile, m.lnOff, LEN(m.lcSample))

* Fast 64-bit Key-Value Map
= MEMX_CLEAR()
= MEMX_SET("session_key", "UTF8_" + STRCONV("E4B8ADE69687", 16))
lcStat = MEMX_STATUS()

tcOutput = "Alloc=6.0GB (" + TRANSFORM(MEMX_SIZE(m.lnH)) + " bytes) | KV=" + MEMX_GET("session_key") + ;
           CHR(13)+CHR(10) + m.lcStat

llOk = (m.lnH > 0 AND MEMX_SIZE(m.lnH) == 6442450944 AND m.lcRead == m.lcSample AND ;
        FILETOSTR(m.lcFile) == m.lcSample AND MEMX_GET("session_key") == ("UTF8_" + STRCONV("E4B8ADE69687", 16)) AND ;
        '"is64Bit":true' $ m.lcStat AND MEMX_FREE(m.lnH))

IF !m.tlSilent
    MESSAGEBOX(m.lcStat, 64, "Sample 17: 64-Bit Sidecar Memory (MEMX_*)")
ENDIF

ERASE (m.lcFile)
= MEMX_STOP()
tlPassed = m.llOk
RETURN m.llOk
