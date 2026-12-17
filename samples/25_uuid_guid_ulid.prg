* ============================================================================
* Sample 25: UUID (v4 / v7), GUID & Monotonic ULID (UUID_*, ULID*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\25_uuid_guid_ulid.prg
* Silent output capture:
*   DO samples\25_uuid_guid_ulid.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcU4, lcU7a, lcU7b, lcGuid, lcUlidA, lcUlidB, lnMs, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcU4    = UUID_V4()
lcU7a   = UUID_V7()
lcU7b   = UUID_V7()
lcGuid  = UUID_V4(.T., .F., .T.)  && Uppercase braced GUID
lcUlidA = ULID()
lcUlidB = ULID()
lnMs    = ULID_TIME(m.lcUlidB)

llOk = (UUID_ISVALID(m.lcU4) AND UUID_ISVALID(m.lcU7a) AND m.lcU7b > m.lcU7a AND ;
        UUID_TIME(m.lcU7b) > 1700000000000 AND LEFT(m.lcGuid, 1) == "{" AND UUID_ISVALID(m.lcGuid) AND ;
        ULID_ISVALID(m.lcUlidA) AND ULID_ISVALID(m.lcUlidB) AND m.lcUlidB > m.lcUlidA AND m.lnMs > 1700000000000)

tcOutput = "UUID_V4=" + m.lcU4 + " | UUID_V7=" + m.lcU7b + CHR(13)+CHR(10) + ;
           "GUID=" + m.lcGuid + " | ULID=" + m.lcUlidB + " (ms=" + TRANSFORM(m.lnMs) + ")"

IF !m.tlSilent
    MESSAGEBOX("UUID_V4 : " + m.lcU4 + CHR(13)+CHR(10) + ;
               "UUID_V7 : " + m.lcU7b + CHR(13)+CHR(10) + ;
               "GUID    : " + m.lcGuid + CHR(13)+CHR(10) + ;
               "ULID    : " + m.lcUlidB + " (ms=" + TRANSFORM(m.lnMs) + ")", 64, "Sample 25: UUID / GUID / ULID")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
