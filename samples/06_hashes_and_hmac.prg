* ============================================================================
* Sample 06: Hashes (MD5, SHA-1/256/384/512, SHA-3, CRC32) & HMAC
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\06_hashes_and_hmac.prg
* Silent output capture:
*   DO samples\06_hashes_and_hmac.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcFile, lcSha256, lcSha3, lcCrc, lcFileSha, lcHmac, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcSha256 = HASH_STR("abc", "SHA256")
lcSha3   = HASH_STR("abc", "SHA3-256")
lcCrc    = HASH_STR("123456789", "CRC32")
lcHmac   = HMAC_STR("order_id=101", "secret_key", "SHA256")

lcFile = ADDBS(SYS(2023)) + "foxp_hash_" + SYS(2015) + ".dat"
STRTOFILE("abc", m.lcFile, 0)
lcFileSha = HASH_FILE(m.lcFile, "SHA256")
ERASE (m.lcFile)

llOk = (m.lcSha256 == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" AND ;
        m.lcSha3   == "3a985da74fe225b2045c172d6bd390bd855f086e3e9d525b46bfe24511431532" AND ;
        m.lcCrc    == "cbf43926" AND m.lcFileSha == m.lcSha256 AND LEN(m.lcHmac) == 64)

tcOutput = "SHA-256('abc'): " + m.lcSha256 + CHR(13)+CHR(10) + ;
           "SHA3-256('abc'): " + m.lcSha3 + CHR(13)+CHR(10) + ;
           "CRC32('123456789'): " + m.lcCrc + CHR(13)+CHR(10) + ;
           "HMAC-SHA256: " + m.lcHmac

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 06: Hashes & HMAC")
ENDIF

tlPassed = m.llOk
RETURN m.llOk
