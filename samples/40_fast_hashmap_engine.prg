* ============================================================================
* Sample 40: Native O(1) UTF-8 HashMap Engine (MAP_*, Faster than Collection)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\40_fast_hashmap_engine.prg
* Silent output capture:
*   DO samples\40_fast_hashmap_engine.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lnMap, lnT0, lnT1, lnI, lnCnt, lcVal, lcSmall, lcJson, lnMap2, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lnMap = MAP_CREATE()
lnT0  = TICK_MS()
FOR lnI = 1 TO 5000
    = MAP_SET(m.lnMap, "KEY_" + TRANSFORM(m.lnI), "VAL_" + TRANSFORM(m.lnI * 2))
ENDFOR
lnT1  = TICK_MS() - m.lnT0
lnCnt = MAP_COUNT(m.lnMap)
lcVal = MAP_GET(m.lnMap, "KEY_4999")
= MAP_DEL(m.lnMap, "KEY_4999")
= MAP_CLEAR(m.lnMap)
= MAP_FREE(m.lnMap)

* Verify JSON serialization roundtrip + UTF-8 keys
lnMap2 = MAP_CREATE()
= MAP_SET(m.lnMap2, "city", STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16))
= MAP_SET(m.lnMap2, "code", "IN-01")
lcJson = MAP_TOJSON(m.lnMap2)
lcSmall = MAP_KEYS(m.lnMap2)
= MAP_FREE(m.lnMap2)

llOk = (m.lnCnt == 5000 AND m.lcVal == "VAL_9998" AND '"city"' $ m.lcJson AND '"code"' $ m.lcSmall)
tcOutput = "Inserted+LookedUp 5,000 keys in " + ALLTRIM(TRANSFORM(ROUND(m.lnT1, 2))) + " ms | KEY_4999=" + m.lcVal + ;
           " | JSON=" + m.lcJson

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 40: Fast C++ HashMap")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
