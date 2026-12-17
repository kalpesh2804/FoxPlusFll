* ============================================================================
* Sample 39: Windows Imaging Component (WIC) Info, Resize, Crop & Convert (IMG_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\39_image_processing_wic.prg
* Silent output capture:
*   DO samples\39_image_processing_wic.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcSrc, lcResz, lcCrop, lcJpg, lcInfoS, lcInfoR, lcInfoC, lcInfoJ, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcSrc  = ADDBS(SYS(2023)) + "foxp_imgsrc_" + SYS(2015) + ".png"
lcResz = ADDBS(SYS(2023)) + "foxp_imgrsz_" + SYS(2015) + ".png"
lcCrop = ADDBS(SYS(2023)) + "foxp_imgcrp_" + SYS(2015) + ".png"
lcJpg  = ADDBS(SYS(2023)) + "foxp_imgjpg_" + SYS(2015) + ".jpg"

= QR_GENERATE("IMG_WIC_PIPELINE_2026", m.lcSrc, 8, "M")
lcInfoS = IMG_INFO(m.lcSrc)

= IMG_RESIZE(m.lcSrc, m.lcResz, 120, 120, .T.)
lcInfoR = IMG_INFO(m.lcResz)

= IMG_CROP(m.lcResz, m.lcCrop, 10, 10, 60, 60)
lcInfoC = IMG_INFO(m.lcCrop)

= IMG_CONVERT(m.lcCrop, m.lcJpg)
lcInfoJ = IMG_INFO(m.lcJpg)

llOk = ('"valid":true' $ m.lcInfoS AND '"width":120' $ m.lcInfoR AND '"height":120' $ m.lcInfoR AND ;
        '"width":60' $ m.lcInfoC AND '"height":60' $ m.lcInfoC AND ;
        '"valid":true' $ m.lcInfoJ AND LEFT(FILETOSTR(m.lcJpg), 2) == CHR(0xFF) + CHR(0xD8))

tcOutput = "Src=" + m.lcInfoS + CHR(13)+CHR(10) + ;
           "Resized=" + m.lcInfoR + CHR(13)+CHR(10) + ;
           "Cropped=" + m.lcInfoC + CHR(13)+CHR(10) + ;
           "JPEG=" + m.lcInfoJ

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 39: WIC Image Processing")
ENDIF

ERASE (m.lcSrc)
ERASE (m.lcResz)
ERASE (m.lcCrop)
ERASE (m.lcJpg)
tlPassed = m.llOk
RETURN m.llOk
