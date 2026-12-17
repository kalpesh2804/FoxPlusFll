* ============================================================================
* Sample 15: Digital File & EXE Signing (PFX & Windows Store PKCS#7 / Authenticode)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\15_code_signing_pfx_and_store.prg
* Silent output capture:
*   DO samples\15_code_signing_pfx_and_store.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPfx, lcCertJson, loCert, lcThumb, lcDoc, lcExe
LOCAL lcSignDoc, lcSignExe, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPfx      = ADDBS(SYS(2023)) + "foxp_smp_cert_" + SYS(2015) + ".pfx"
lcCertJson = CERT_CREATE_SELFSIGNED("FoxPlus Sample Signer", m.lcPfx, "SignPass#2026", .T.)
loCert     = JSON(m.lcCertJson)
lcThumb    = IIF(VARTYPE(m.loCert) == "O", m.loCert.thumbprint, "")

lcDoc = ADDBS(SYS(2023)) + "foxp_smp_doc_" + SYS(2015) + ".txt"
lcExe = ADDBS(SYS(2023)) + "foxp_smp_app_" + SYS(2015) + ".exe"
STRTOFILE("Signed Document Payload", m.lcDoc, 0)
COPY FILE (m.lcFll) TO (m.lcExe)

lcSignExe = SIGN_FILE(m.lcExe, m.lcPfx, "SignPass#2026", "", "SHA256", "Sample Signed PE")
lcSignDoc = SIGN_FILE(m.lcDoc, m.lcThumb, "CurrentUser", "", "SHA256")

llOk = (!EMPTY(m.lcThumb) AND '"signed":true' $ m.lcSignExe AND '"integrityValid":true' $ SIGN_VERIFY(m.lcExe, .F.) AND ;
        '"mode":"PKCS7_DETACHED"' $ m.lcSignDoc AND '"integrityValid":true' $ SIGN_VERIFY(m.lcDoc, .F.))

tcOutput = "EXE=" + m.lcSignExe + CHR(13)+CHR(10) + "PKCS7=" + m.lcSignDoc

IF !m.tlSilent
    MESSAGEBOX("EXE & Detached PKCS#7 Signing verified!" + CHR(13)+CHR(10) + m.lcSignExe, 64, "Sample 15: Code Signing")
ENDIF

IF !EMPTY(m.lcThumb)
    = CERT_DELETE(m.lcThumb)
ENDIF
ERASE (m.lcPfx)
ERASE (m.lcDoc)
ERASE (m.lcDoc + ".p7s")
ERASE (m.lcExe)
tlPassed = m.llOk
RETURN m.llOk
