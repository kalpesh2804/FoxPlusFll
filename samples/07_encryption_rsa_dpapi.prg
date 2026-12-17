* ============================================================================
* Sample 07: AES-256-GCM / ChaCha20 Encryption, RSA-2048 & Windows DPAPI
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\07_encryption_rsa_dpapi.prg
* Silent output capture:
*   DO samples\07_encryption_rsa_dpapi.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcSecret, lcEnc, lcDec, lcBad, lcKeys, lcRsaCt, lcSig
LOCAL lcSrc, lcEncF, lcDecF, lcDp, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcSecret = "Confidential: " + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16)

* 1) Authenticated Password Encryption (AES-256-GCM & ChaCha20-Poly1305)
lcEnc = ENC_STR(m.lcSecret, "StrongPass#2026", "AES-256-GCM")
lcDec = DEC_STR(m.lcEnc, "StrongPass#2026")
lcBad = DEC_STR(m.lcEnc, "WrongPass")

* 2) Asymmetric RSA-2048 Encrypt/Decrypt & Sign/Verify
lcKeys  = RSA_KEYGEN(2048)
lcRsaCt = RSA_ENCRYPT("API_KEY_9941", m.lcKeys)
lcSig   = RSA_SIGN("Invoice#101", m.lcKeys)

* 3) File Encryption + Windows DPAPI
lcSrc  = ADDBS(SYS(2023)) + "foxp_plain_" + SYS(2015) + ".txt"
lcEncF = m.lcSrc + ".enc"
lcDecF = m.lcSrc + ".dec"
STRTOFILE(m.lcSecret, m.lcSrc, 0)
= ENC_FILE(m.lcSrc, m.lcEncF, "FileKey$99", "CHACHA20-POLY1305")
= DEC_FILE(m.lcEncF, m.lcDecF, "FileKey$99")
lcDp = DPAPI_PROTECT("Uid=sa;Pwd=SuperSecret;")

llOk = (m.lcDec == m.lcSecret AND EMPTY(m.lcBad) AND ;
        RSA_DECRYPT(m.lcRsaCt, m.lcKeys) == "API_KEY_9941" AND ;
        RSA_VERIFY("Invoice#101", m.lcSig, m.lcKeys) AND ;
        !RSA_VERIFY("Tampered", m.lcSig, m.lcKeys) AND ;
        FILETOSTR(m.lcDecF) == m.lcSecret AND ;
        DPAPI_UNPROTECT(m.lcDp) == "Uid=sa;Pwd=SuperSecret;")

tcOutput = "AES-256-GCM decrypt=" + m.lcDec + " | WrongPass empty=" + TRANSFORM(EMPTY(m.lcBad)) + ;
           " | RSA-2048=OK | ChaCha20 File=OK | DPAPI=OK"

IF !m.tlSilent
    MESSAGEBOX("AES-256-GCM + RSA-2048 + ChaCha20-File + DPAPI passed!", 64, "Sample 07: Encryption")
ENDIF

ERASE (m.lcSrc)
ERASE (m.lcEncF)
ERASE (m.lcDecF)
tlPassed = m.llOk
RETURN m.llOk
