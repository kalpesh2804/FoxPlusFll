* ============================================================================
* Sample 13: IEEE-754 Precision Math, SYS(50xx) / FOXP_CONFIG() & U8_INSET()
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\13_runtime_sys5xxx_and_math.prg
* Silent output capture:
*   DO samples\13_runtime_sys5xxx_and_math.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcSet, lnI, lcUtcSys, lcUtcCfg, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcSet = ""
FOR lnI = 1 TO 600
    lcSet = m.lcSet + IIF(m.lnI > 1, ",", "") + "ITEM_" + TRANSFORM(m.lnI)
ENDFOR

lcUtcSys = FOXP_SYS(5075)
lcUtcCfg = FOXP_CONFIG("utcTime")

llOk = (FOXP_ROUND(267.5 / 100, 2) == 2.68 AND ;
        FOXP_INT(0.29 / 0.01) == 29 AND ;
        FOXP_FLOOR(0.29 / 0.01) == 29 AND ;
        FOXP_CEIL(0.29 / 0.01) == 29 AND ;
        ABS(FOXP_DIV(267.5, 100, 3) - 2.675) < 0.0001 AND ;
        ALLTRIM(FOXP_STR(267.5 / 100, 6, 2)) == "2.68" AND ;
        U8_INSET("ITEM_599", m.lcSet) AND !U8_INSET("ITEM_999", m.lcSet) AND ;
        !EMPTY(m.lcUtcSys) AND !EMPTY(m.lcUtcCfg) AND FOXP_SYS(9000 + 1) == "" AND FOXP_GETDPI(0) >= 96)

tcOutput = "FOXP_ROUND(267.5/100,2)=" + TRANSFORM(FOXP_ROUND(267.5 / 100, 2)) + ;
           " | FOXP_INT(0.29/0.01)=" + TRANSFORM(FOXP_INT(0.29 / 0.01)) + ;
           " | FOXP_DIV=" + TRANSFORM(FOXP_DIV(267.5, 100, 3)) + ;
           " | UTC=" + m.lcUtcSys + " | DPI=" + TRANSFORM(FOXP_GETDPI(0))

IF !m.tlSilent
    MESSAGEBOX("FOXP_ROUND(267.5/100, 2) = " + TRANSFORM(FOXP_ROUND(267.5 / 100, 2)) + CHR(13)+CHR(10) + ;
               "FOXP_INT(0.29/0.01) = " + TRANSFORM(FOXP_INT(0.29 / 0.01)) + CHR(13)+CHR(10) + ;
               "Real OS: " + FOXP_OS() + CHR(13)+CHR(10) + ;
               "UTC Time (SYS 5075 / utcTime): " + m.lcUtcSys, 64, "Sample 13: Precision Math & FoxPlus Config")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
