* ============================================================================
* Sample 03: Default UTF-8 Unicode Strings, Live Form UI & Unicode File I/O
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\03_unicode_ui_and_files.prg
* Silent output capture:
*   DO samples\03_unicode_ui_and_files.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcHindi, lcGuj, lcChinese, lcMixed, lcFile, lcRead, lcSafe10, lcEditTxt
LOCAL loForm, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcHindi   = STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16)
lcGuj     = STRCONV("E0AAA8E0AAAEE0AAB8E0AB8DE0AAA4E0AB87", 16)
lcChinese = STRCONV("E4BDA0E5A5BDE4B896E7958C", 16)
lcMixed   = m.lcHindi + " • " + m.lcGuj + " • " + m.lcChinese

* 1) Codepoint-accurate UTF-8 string helpers
lcSafe10 = U8_TRUNCBYTES(m.lcHindi, 10)  && Never splits a 3-byte UTF-8 char!
llOk = (U8_ISVALID(m.lcMixed) AND U8_LEN(m.lcChinese) == 4 AND U8_SUBSTR(m.lcChinese, 2, 2) == STRCONV("E5A5BDE4B896", 16) AND LEN(m.lcSafe10) <= 10 AND U8_ISVALID(m.lcSafe10))

* 2) Native Unicode & >260-char path File I/O
lcFile = ADDBS(SYS(2023)) + "foxp_sample_" + m.lcHindi + "_" + m.lcChinese + ".txt"
= STRTOFILE(m.lcMixed, m.lcFile, 0)
lcRead = FILETOSTR(m.lcFile)
llOk = m.llOk AND FILE(m.lcFile) AND (m.lcRead == m.lcMixed)
ERASE (m.lcFile)

* 3) Standard VFP Form with zero-API Unicode controls
DECLARE Sleep IN kernel32 INTEGER dwMilliseconds
IF !_SCREEN.Visible
    _SCREEN.Visible = .T.
ENDIF
CREATE CURSOR curSmpU8 (cname C(80) NOCPTRANS)
INSERT INTO curSmpU8 VALUES (m.lcMixed)
loForm = CREATEOBJECT("Form")
loForm.Width   = 460
loForm.Height  = 160
loForm.Caption = "Unicode Form: " + m.lcMixed
IF m.tlSilent
    loForm.Left = -2000
    loForm.Top  = -2000
ENDIF
loForm.AddObject("lblTitle", "Label")
loForm.lblTitle.Left    = 16
loForm.lblTitle.Top     = 16
loForm.lblTitle.AutoSize = .T.
loForm.lblTitle.Caption = m.lcMixed
loForm.lblTitle.Visible = .T.
loForm.AddObject("txtName", "TextBox")
loForm.txtName.Left   = 16
loForm.txtName.Top    = 50
loForm.txtName.Width  = 410
loForm.txtName.Height = 28
loForm.txtName.ControlSource = "curSmpU8.cname"
loForm.txtName.Visible = .T.
loForm.Show()
loForm.txtName.SetFocus()
Sleep(80)
FOXP_SYS(5010)
DOEVENTS
lcEditTxt = ALLTRIM(U8_EDITGETTEXT())
llOk = m.llOk AND (U8_EDITACTIVE() != 0) AND (m.lcEditTxt == m.lcMixed)
tcOutput = "U8_LEN=" + TRANSFORM(U8_LEN(m.lcMixed)) + " | FileIO=OK | Form Active EDIT=" + m.lcEditTxt
IF !m.tlSilent
    MESSAGEBOX("Active Unicode EDIT text:" + CHR(13)+CHR(10) + m.lcEditTxt, 64, "Sample 03: Unicode UI")
ENDIF
= U8_EDITHIDE()
loForm.txtName.ControlSource = ""
loForm.Release()
loForm = .NULL.
FOXP_SYS(5010)
DOEVENTS
USE IN SELECT("curSmpU8")

tlPassed = m.llOk
RETURN m.llOk
