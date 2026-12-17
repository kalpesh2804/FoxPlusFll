* ============================================================================
* Sample 31: Pure C++ / GDI+ PDF Creation, Merge, Split, Watermark & FRX->PDF
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\31_pdf_create_merge_split_watermark.prg
* Silent output capture:
*   DO samples\31_pdf_create_merge_split_watermark.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrg, lcPdf1, lcPdf2, lcMerged, lcSplit, lcWm, lcFrx, lcFrxPdf, lcQr
LOCAL lnPdf, lcInfoM, lcInfoS, lcInfoW, lnFrxPg, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPrg = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.prg")
IF FILE(m.lcPrg)
    SET PROCEDURE TO (m.lcPrg) ADDITIVE
ENDIF

lcQr     = ADDBS(SYS(2023)) + "foxp_pdfqr_" + SYS(2015) + ".png"
lcPdf1   = ADDBS(SYS(2023)) + "foxp_pdf1_" + SYS(2015) + ".pdf"
lcPdf2   = ADDBS(SYS(2023)) + "foxp_pdf2_" + SYS(2015) + ".pdf"
lcMerged = ADDBS(SYS(2023)) + "foxp_pdfm_" + SYS(2015) + ".pdf"
lcSplit  = ADDBS(SYS(2023)) + "foxp_pdfs_" + SYS(2015) + ".pdf"
lcWm     = ADDBS(SYS(2023)) + "foxp_pdfw_" + SYS(2015) + ".pdf"
lcFrx    = ADDBS(SYS(2023)) + "foxp_pdffrx_" + SYS(2015) + ".frx"
lcFrxPdf = ADDBS(SYS(2023)) + "foxp_pdffrx_" + SYS(2015) + ".pdf"

= QR_GENERATE("FOXPLUS_INVOICE_2026", m.lcQr, 4)

* 1) Multi-page PDF creation with ASCII + UTF-8 Indic text, shapes & embedded QR PNG
lnPdf = PDF_CREATE(595, 842)
= PDF_RECT(m.lnPdf, 40, 740, 515, 60, "#1D4ED8", "#EFF6FF", 1.5)
= PDF_TEXT(m.lnPdf, 56, 766, "FoxPlus Native Invoice PDF #2026-01", 18, "Helvetica", "#1E3A8A")
= PDF_TEXT(m.lnPdf, 56, 710, "Customer: " + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16), 14, "Segoe UI", "#111827")
= PDF_LINE(m.lnPdf, 40, 690, 555, 690, "#CBD5E1", 1)
= PDF_IMAGE(m.lnPdf, m.lcQr, 450, 570, 96, 96)
= PDF_ADDPAGE(m.lnPdf)
= PDF_TEXT(m.lnPdf, 56, 780, "Page 2 - Terms & Summary", 16, "Helvetica", "#0F172A")
= PDF_SAVE(m.lnPdf, m.lcPdf1)
= PDF_CLOSE(m.lnPdf)

* 2) Second single-page PDF -> Merge (3 pages) -> Split (pages 2..3) -> Watermark
lnPdf = PDF_CREATE(595, 842)
= PDF_TEXT(m.lnPdf, 56, 780, "Appendix Page 3", 16, "Helvetica", "#0F172A")
= PDF_SAVE(m.lnPdf, m.lcPdf2)
= PDF_CLOSE(m.lnPdf)

= PDF_MERGE(m.lcPdf1 + "|" + m.lcPdf2, m.lcMerged)
= PDF_SPLIT(m.lcMerged, 2, 3, m.lcSplit)
= PDF_WATERMARK(m.lcSplit, m.lcWm, "CONFIDENTIAL", 44, "#CC2222")

lcInfoM = PDF_INFO(m.lcMerged)
lcInfoS = PDF_INFO(m.lcSplit)
lcInfoW = PDF_INFO(m.lcWm)

* 3) FRX -> PDF helper in FoxPlus.prg
CREATE CURSOR curSmpPdfFrx (id I, party C(40) NOCPTRANS, notes M NOCPTRANS)
INSERT INTO curSmpPdfFrx VALUES (1, "Unicode " + STRCONV("E4B8ADE69687", 16), "FRX to PDF Export")
= FoxPlus_CreateSampleFrx(m.lcFrx, "curSmpPdfFrx", "PDF Report")
lnFrxPg = FoxPlus_ReportToPdf(m.lcFrx, m.lcFrxPdf, "curSmpPdfFrx")
USE IN SELECT("curSmpPdfFrx")

llOk = ('"pages":3' $ m.lcInfoM AND '"pages":2' $ m.lcInfoS AND '"valid":true' $ m.lcInfoW AND ;
        m.lnFrxPg >= 1 AND FILE(m.lcFrxPdf) AND LEFT(FILETOSTR(m.lcWm), 5) == "%PDF-")

tcOutput = "Merged=" + m.lcInfoM + CHR(13)+CHR(10) + "Split=" + m.lcInfoS + ;
           CHR(13)+CHR(10) + "Watermarked=" + m.lcInfoW + " | FRX_Pages=" + TRANSFORM(m.lnFrxPg)

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 31: PDF Engine")
ENDIF

ERASE (m.lcQr)
ERASE (m.lcPdf1)
ERASE (m.lcPdf2)
ERASE (m.lcMerged)
ERASE (m.lcSplit)
ERASE (m.lcWm)
ERASE (m.lcFrx)
ERASE (FORCEEXT(m.lcFrx, "frt"))
ERASE (m.lcFrxPdf)
tlPassed = m.llOk
RETURN m.llOk
