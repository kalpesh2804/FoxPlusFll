* ============================================================================
* Sample 21: 64-Bit WinForms UI Control Hosting inside VFP Form (UIX_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\21_sidecar_64bit_winforms_ui.prg
* Silent output capture:
*   DO samples\21_sidecar_64bit_winforms_ui.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, loForm, loTb, lnHwnd, lcInfo, lcEvents, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

loForm = CREATEOBJECT("Form")
loForm.Width   = 440
loForm.Height  = 160
loForm.Caption = "Sample 21: 64-Bit WinForms Control Host"
IF m.tlSilent
    loForm.Left = -2000
    loForm.Top  = -2000
ENDIF
loForm.Show()

loTb = UIX_CREATE(m.loForm.HWnd, "", "System.Windows.Forms.TextBox", 16, 16, 260, 28)
IF VARTYPE(m.loTb) == "O"
    = UIX_ON(m.loTb, "TextChanged", "tb_txt")
    m.loTb.Text = "WinForms_64_" + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16)
    = UIX_MOVE(m.loTb, 16, 20, 380, 30, .T.)
ENDIF
lnHwnd   = IIF(VARTYPE(m.loTb) == "O", UIX_HWND(m.loTb), 0)
lcInfo   = IIF(VARTYPE(m.loTb) == "O", UIX_INFO(m.loTb), "{}")
lcEvents = UIX_POLLEVENTS()

tcOutput = "Hosted x64 HWND=" + TRANSFORM(m.lnHwnd) + " | Info=" + m.lcInfo + " | Events=" + m.lcEvents

llOk = (VARTYPE(m.loTb) == "O" AND m.lnHwnd > 0 AND '"is64Bit":true' $ m.lcInfo AND ;
        '"width":380' $ m.lcInfo AND '"TextChanged"' $ m.lcEvents AND UIX_DESTROY(m.loTb))

IF !m.tlSilent
    MESSAGEBOX("Hosted x64 HWND=" + TRANSFORM(m.lnHwnd) + CHR(13)+CHR(10) + m.lcEvents, 64, "Sample 21: 64-Bit UI Host")
ENDIF

loTb = .NULL.
loForm.Release()
= MEMX_STOP()
tlPassed = m.llOk
RETURN m.llOk
