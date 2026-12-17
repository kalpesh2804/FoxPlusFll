* ============================================================================
* Sample 10: Animated GIFs inside Standard VFP Image & CommandButton
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\10_animated_gif_controls.prg
* Silent output capture:
*   DO samples\10_animated_gif_controls.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
DECLARE Sleep IN kernel32 INTEGER dwMilliseconds
LOCAL lcFll, lcGif, lcInfo, loForm, lnI, lcStats1, lcStats2, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcGif = ADDBS(SYS(2023)) + "foxp_spinner_" + SYS(2015) + ".gif"
= GIF_SPINNER(m.lcGif, 28)
lcInfo = GIF_INFO(m.lcGif)

loForm = CREATEOBJECT("Form")
loForm.Width   = 320
loForm.Height  = 150
loForm.Caption = "Sample 10: Animated GIF"
IF m.tlSilent
    loForm.Left = -2000
    loForm.Top  = -2000
ENDIF

loForm.AddObject("imgSpin", "Image")
loForm.imgSpin.Left    = 20
loForm.imgSpin.Top     = 20
loForm.imgSpin.Width   = 32
loForm.imgSpin.Height  = 32
loForm.imgSpin.Picture = m.lcGif
loForm.imgSpin.Visible = .T.

loForm.AddObject("cmdSave", "CommandButton")
loForm.cmdSave.Left    = 75
loForm.cmdSave.Top     = 20
loForm.cmdSave.Width   = 190
loForm.cmdSave.Height  = 40
loForm.cmdSave.Picture = m.lcGif
loForm.cmdSave.Caption = "Processing..."
loForm.cmdSave.Visible = .T.

loForm.Show()
FOR lnI = 1 TO 6
    Sleep(50)
    FOXP_SYS(5010)
    DOEVENTS
ENDFOR

lcStats1 = IIF(PEMSTATUS(loForm.imgSpin, "_nGifSlotId", 5), GIF_STATS(loForm.imgSpin._nGifSlotId), "{}")
lcStats2 = IIF(PEMSTATUS(loForm.cmdSave, "_nGifSlotId", 5), GIF_STATS(loForm.cmdSave._nGifSlotId), "{}")
llOk = ('"animated":true' $ m.lcInfo AND !('"framesAdvanced":0' $ m.lcStats1) AND !('"framesAdvanced":0' $ m.lcStats2))
tcOutput = "GIF_INFO=" + m.lcInfo + CHR(13)+CHR(10) + "Image=" + m.lcStats1 + CHR(13)+CHR(10) + "Button=" + m.lcStats2

IF !m.tlSilent
    MESSAGEBOX("Image GIF stats:" + CHR(13)+CHR(10) + m.lcStats1, 64, "Sample 10: Animated GIF")
ENDIF

loForm.imgSpin.Picture = ""
loForm.cmdSave.Picture = ""
loForm.Release()
loForm = .NULL.
= GIF_DETACH(0)
CLEAR RESOURCES (m.lcGif)
FOXP_SYS(5010)
DOEVENTS
TRY
    ERASE (m.lcGif)
CATCH
ENDTRY
tlPassed = m.llOk
RETURN m.llOk
