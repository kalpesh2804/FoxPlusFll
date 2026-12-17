* ============================================================================
* Sample 23: Native >16 MB VFP Strings (SYS(5020) / FOXP_CONFIG) & SB_*
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\23_native_strings_over_16mb.prg
* Silent output capture:
*   DO samples\23_native_strings_over_16mb.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcCapBefore, lcCapNamed, lcBig, lcFile, lcBack, lnSb, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

* Default string cap is lifted automatically on load from 16 MB to 128 MB (134,217,728)
lcCapBefore = FOXP_SYS(5020)
lcCapNamed  = FOXP_CONFIG("maxStringBytes")

lcBig  = REPLICATE("FOXPLUS_16MB_", 1500000) + "|TAIL|"   && 21,000,006 bytes (>16 MB!)
lcFile = ADDBS(SYS(2023)) + "foxp_bigstr_" + SYS(2015) + ".tmp"
= STRTOFILE(m.lcBig, m.lcFile, 0)
lcBack = FILETOSTR(m.lcFile)
ERASE (m.lcFile)

* Also demo StringBuilder heap chunks (SB_*)
lnSb = SB_CREATE(4 * 1024 * 1024)
= SB_APPEND(m.lnSb, REPLICATE("A", 1000000))
= SB_APPEND(m.lnSb, REPLICATE("B", 1000000))

llOk = (VAL(m.lcCapBefore) >= 134217728 AND m.lcCapNamed == m.lcCapBefore AND ;
        LEN(m.lcBig) == 21000006 AND ;
        LEN(m.lcBack) == 21000006 AND SUBSTR(m.lcBack, 21000001, 6) == "|TAIL|" AND ;
        SB_LEN(m.lnSb) == 2000000 AND SB_GET(m.lnSb, 999998, 4) == "AABB")
= SB_FREE(m.lnSb)
tcOutput = "NativeStringLen=" + TRANSFORM(LEN(m.lcBig)) + " (>16MB) | SYS(5020)=" + m.lcCapBefore + ;
           " | SB_LEN=2000000 | Slice=" + IIF(m.llOk, "AABB", "ERR")

IF !m.tlSilent
    MESSAGEBOX("Native string len=" + TRANSFORM(LEN(m.lcBig)) + " (>16 MB) | SYS(5020)=" + m.lcCapBefore, 64, "Sample 23: >16 MB Strings")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
