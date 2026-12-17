* ============================================================================
* Sample 43: RFC 6238 2FA Authenticator (TOTP_*) & Windows Credential Vault (CRED_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\43_totp_2fa_and_credential_vault.prg
* Silent output capture:
*   DO samples\43_totp_2fa_and_credential_vault.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcRfcSec, lcRfcCode, lcSec, lcUri, lcLiveCode, llRfcOk, llLiveOk
LOCAL lcTarget, lcGot, llCredOk, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

* 1) RFC 4226 / RFC 6238 official SHA-1 test vector ("12345678901234567890" @ t=59s -> 287082)
lcRfcSec  = "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"
lcRfcCode = TOTP_CODE(m.lcRfcSec, 59, 30, 6, "SHA1")
llRfcOk   = (m.lcRfcCode == "287082" AND TOTP_VERIFY(m.lcRfcSec, "287082", 0, 59))

* 2) Live CSPRNG Secret + otpauth:// URI (QR-ready) + TOTP_VERIFY()
lcSec      = TOTP_SECRET(20)
lcUri      = TOTP_URI(m.lcSec, "kalpesh@company.com", "FoxPlusERP")
lcLiveCode = TOTP_CODE(m.lcSec)
llLiveOk   = TOTP_VERIFY(m.lcSec, m.lcLiveCode, 1)

* 3) Windows Credential Manager encrypted vault roundtrip
lcTarget = "FoxPlus_Sample43_VaultTest_" + SYS(2015)
= CRED_SET(m.lcTarget, "erp_service_acct", "Super$ecretToken#2026", 1)
lcGot    = CRED_GET(m.lcTarget)
= CRED_DEL(m.lcTarget)
llCredOk = ('"found":true' $ m.lcGot AND '"Super$ecretToken#2026"' $ m.lcGot)

llOk = (m.llRfcOk AND m.llLiveOk AND m.llCredOk)
tcOutput = "RFC6238(59s)=" + m.lcRfcCode + " | LiveCode=" + m.lcLiveCode + ;
           " | URI=" + LEFT(m.lcUri, 64) + "..." + CHR(13)+CHR(10) + "CRED_GET=" + m.lcGot

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 43: TOTP 2FA & Credential Vault")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
