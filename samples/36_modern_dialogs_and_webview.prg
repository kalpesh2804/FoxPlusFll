* ============================================================================
* Sample 36: Modern Explorer Dialogs (DLG_*) & Embedded WebView Host (WEBVIEW_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\36_modern_dialogs_and_webview.prg
* Silent output capture:
*   DO samples\36_modern_dialogs_and_webview.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
DECLARE Sleep IN kernel32 INTEGER dwMilliseconds
LOCAL lcFll, lcInfo, loForm, lnWv, lcJsRes, lcPicked, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcInfo = WEBVIEW_INFO()

loForm = CREATEOBJECT("Form")
loForm.Width   = 460
loForm.Height  = 240
loForm.Caption = "Sample 36: Embedded WebView Host"
IF m.tlSilent
    loForm.Left = -2000
    loForm.Top  = -2000
ENDIF
loForm.Show()

lnWv = WEBVIEW_CREATE(loForm.HWnd, 10, 10, 440, 200)
lcJsRes = ""
IF m.lnWv > 0
    = WEBVIEW_SETHTML(m.lnWv, "<html><body><h3 id='h'>FoxPlus WebView</h3><script>window.val=21*2;</script></body></html>")
    Sleep(80)
    DOEVENTS
    lcJsRes = WEBVIEW_EXECJS(m.lnWv, "String(21 * 2) + ' ' + document.getElementById('h').innerHTML")
    = WEBVIEW_MOVE(m.lnWv, 12, 12, 420, 190, .T.)
    = WEBVIEW_DESTROY(m.lnWv)
ENDIF
loForm.Release()

lcPicked = ""
IF !m.tlSilent
    lcPicked = DLG_OPENFILE("Select a PRG file (Multi-Select)", "FoxPro PRG|*.prg|All Files|*.*", FULLPATH("samples"), .T.)
ENDIF

llOk = ('"oleHostReady":true' $ m.lcInfo AND m.lnWv > 0 AND "42 FoxPlus WebView" $ m.lcJsRes)
tcOutput = "Info=" + m.lcInfo + " | EXECJS=" + m.lcJsRes + IIF(!EMPTY(m.lcPicked), " | Picked=" + m.lcPicked, "")

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 36: Dialogs & WebView")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
