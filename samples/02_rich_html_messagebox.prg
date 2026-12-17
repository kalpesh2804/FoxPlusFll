* ============================================================================
* Sample 02: Screen-Centered Rich HTML MESSAGEBOX()
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\02_rich_html_messagebox.prg
* Silent output capture:
*   DO samples\02_rich_html_messagebox.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcHtml, lnAns1, lnAns2
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcHtml = "<b>Invoice #INV-2026-089</b> is ready to post!<br><br>" + ;
         "• Customer: <b>" + STRCONV("E0A4B0E0A4BEE0A49CE0A587E0A4B6", 16) + " (" + ;
         STRCONV("E0AAAEE0AB81E0AA9CE0AAB0E0AAAEE0AAAE", 16) + " • " + ;
         STRCONV("E4B8ADE69687", 16) + ")</b><br>" + ;
         "• Status: <i>Verified</i> &amp; <u>Digitally Signed</u><br>" + ;
         "• Total Due: <color=#D93025><b>₹ 48,500.00</b></color>"

IF m.tlSilent
    FOXP_SYS(5011, 80)  && Auto-dismiss timeout in ms for automated headless runs
ENDIF

lnAns1 = MESSAGEBOX(m.lcHtml, IIF(m.tlSilent, 64, 4 + 32), "Rich HTML MESSAGEBOX()")
lnAns2 = MESSAGEBOX("<b>Closes by itself</b> after 1.5 seconds", 64, "Timeout", 1500)

IF m.tlSilent
    FOXP_SYS(5011, 0)
ENDIF

tcOutput = "MESSAGEBOX() ret=" + TRANSFORM(m.lnAns1) + " | with timeout ret=" + TRANSFORM(m.lnAns2) + ;
           " | RichCount=" + FOXP_SYS(5012)
tlPassed = (IIF(m.tlSilent, m.lnAns1 == -1 AND m.lnAns2 == -1, m.lnAns1 > 0 AND m.lnAns2 != 0))
RETURN m.tlPassed
