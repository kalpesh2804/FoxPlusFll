* ============================================================================
* Sample 24: Base64 Encode, Decode, Validation & File Streaming (BASE64_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\24_base64_encode_decode_files.prg
* Silent output capture:
*   DO samples\24_base64_encode_decode_files.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcRaw, lcStd, lcUrl, lcSrc, lcB64F, lcDecF, lnEnc, lnDec, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcRaw = "FoxPlus? " + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16) + CHR(0) + CHR(255)
lcStd = BASE64_ENCODE(m.lcRaw)
lcUrl = BASE64_ENCODE(m.lcRaw, .T.)

lcSrc  = ADDBS(SYS(2023)) + "foxp_b64src_" + SYS(2015) + ".bin"
lcB64F = FORCEEXT(m.lcSrc, "b64")
lcDecF = FORCEEXT(m.lcSrc, "dec")
STRTOFILE(REPLICATE(m.lcRaw, 2000), m.lcSrc, 0)
lnEnc = BASE64_ENCFILE(m.lcSrc, m.lcB64F)
lnDec = BASE64_DECFILE(m.lcB64F, m.lcDecF, .T.)

llOk = (BASE64_ISVALID(m.lcStd) AND BASE64_ISVALID(m.lcUrl) AND !BASE64_ISVALID("bad!=") AND ;
        BASE64_DECODE(m.lcStd) == m.lcRaw AND BASE64_DECODE(m.lcUrl) == m.lcRaw AND ;
        m.lnEnc > 0 AND m.lnDec == LEN(REPLICATE(m.lcRaw, 2000)) AND ;
        HASH_FILE(m.lcDecF, "SHA256") == HASH_FILE(m.lcSrc, "SHA256"))

tcOutput = "Standard=" + m.lcStd + " | URLSafe=" + m.lcUrl + " | FileEncBytes=" + TRANSFORM(m.lnEnc) + ;
           " | FileDecBytes=" + TRANSFORM(m.lnDec)

IF !m.tlSilent
    MESSAGEBOX("Standard: " + m.lcStd + CHR(13)+CHR(10) + "URL-safe: " + m.lcUrl, 64, "Sample 24: Base64")
ENDIF

ERASE (m.lcSrc)
ERASE (m.lcB64F)
ERASE (m.lcDecF)
tlPassed = m.llOk
RETURN m.llOk
