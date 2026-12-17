* ============================================================================
* Sample 34: Zero-Font QR Code (ISO 18004) & 1D Linear Barcode Generator
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\34_qr_and_barcodes.prg
* Silent output capture:
*   DO samples\34_qr_and_barcodes.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcQrPng, lcQrSvg, lcQrB64, lcC128, lcEan, lcInfoQ, lcInfoB, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcQrPng = ADDBS(SYS(2023)) + "foxp_qr_" + SYS(2015) + ".png"
lcQrSvg = ADDBS(SYS(2023)) + "foxp_qr_" + SYS(2015) + ".svg"
lcC128  = ADDBS(SYS(2023)) + "foxp_c128_" + SYS(2015) + ".png"
lcEan   = ADDBS(SYS(2023)) + "foxp_ean_" + SYS(2015) + ".svg"

= QR_GENERATE("upi://pay?pa=shop@upi&pn=" + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16) + "&am=499.00", m.lcQrPng, 6, "M", "#0F172A", "#FFFFFF")
= QR_GENERATE("https://foxplus.local/verify", m.lcQrSvg, 6, "H")
lcQrB64 = QR_BASE64("FOXPLUS_QR", 4, "M")

= BARCODE_GENERATE("INV-2026-0091", m.lcC128, "CODE128", 2, 70, .T.)
= BARCODE_GENERATE("890123456789", m.lcEan, "EAN13", 2, 70, .T.)

lcInfoQ = IMG_INFO(m.lcQrPng)
lcInfoB = IMG_INFO(m.lcC128)

llOk = ('"valid":true' $ m.lcInfoQ AND '"valid":true' $ m.lcInfoB AND ;
        "<svg " $ FILETOSTR(m.lcQrSvg) AND "<svg " $ FILETOSTR(m.lcEan) AND ;
        BASE64_ISVALID(m.lcQrB64) AND LEN(m.lcQrB64) > 100)

tcOutput = "QR_PNG=" + m.lcInfoQ + " | QR_BASE64_LEN=" + TRANSFORM(LEN(m.lcQrB64)) + CHR(13)+CHR(10) + ;
           "CODE128_PNG=" + m.lcInfoB + " | SVG_EAN13=OK"

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 34: QR & Barcodes")
ENDIF

ERASE (m.lcQrPng)
ERASE (m.lcQrSvg)
ERASE (m.lcC128)
ERASE (m.lcEan)
tlPassed = m.llOk
RETURN m.llOk
