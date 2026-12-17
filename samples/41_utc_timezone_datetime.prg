* ============================================================================
* Sample 41: UTC Millisecond DateTime, ISO-8601 Timezones & Monotonic Timer
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\41_utc_timezone_datetime.prg
* Silent output capture:
*   DO samples\41_utc_timezone_datetime.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
DECLARE Sleep IN kernel32 INTEGER dwMilliseconds
LOCAL lcFll, lnNowMs, lcIsoUtc, lcIsoLoc, lcIsoIst, lnParsed, lnTzMin, lnT0, lnT1, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lnNowMs  = DT_NOWUTC_MS()
lcIsoUtc = DT_FORMAT_ISO(m.lnNowMs, .F.)
lcIsoLoc = DT_FORMAT_ISO(m.lnNowMs, .T.)
lcIsoIst = DT_TO_TZ(m.lnNowMs, 330)       && +05:30 IST
lnParsed = DT_PARSE_ISO(m.lcIsoIst)
lnTzMin  = DT_TZOFFSET()

lnT0 = TICK_MS()
Sleep(25)
lnT1 = TICK_MS()

llOk = (RIGHT(m.lcIsoUtc, 1) == "Z" AND "+05:30" $ m.lcIsoIst AND ;
        ABS(m.lnParsed - m.lnNowMs) <= 2 AND m.lnT1 > m.lnT0)

tcOutput = "UTC=" + m.lcIsoUtc + " | Local=" + m.lcIsoLoc + " (Offset=" + TRANSFORM(m.lnTzMin) + "m)" + ;
           CHR(13)+CHR(10) + "IST(+05:30)=" + m.lcIsoIst + " | TickDelta=" + ALLTRIM(TRANSFORM(ROUND(m.lnT1 - m.lnT0, 2))) + "ms"

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 41: UTC & Timezone DateTime")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
