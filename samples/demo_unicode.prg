* ============================================================================
* demo_unicode.prg — Interactive VFP 9 Unicode & Limitations Fix Showcase
* ============================================================================
* Run directly in 32-Bit xBase:
*   DO C:\FoxPlus\demo_unicode.prg
*
* Notice that EVERY control on this Form is a STANDARD 32-Bit xBase
* TextBox, EditBox, Label, Grid, and CommandButton — enhanced automatically
* by the single startup line `DO FoxPlus.prg`!
* ============================================================================

LOCAL lcDir
lcDir = ADDBS(JUSTPATH(SYS(16)))
SET DEFAULT TO (m.lcDir)

* ONE LINE enables Unicode UI + VFP 9 limitation fixes across all forms:
DO (m.lcDir + "FoxPlus.prg")

* Generate a sample 8-frame transparent Animated GIF spinner for Image & CommandButton demo!
PUBLIC gcDemoSpinnerGif
gcDemoSpinnerGif = m.lcDir + "demo_spinner.gif"
IF !FILE(m.gcDemoSpinnerGif)
    GIF_SPINNER(m.gcDemoSpinnerGif, 28)
ENDIF

* Prepare a sample UTF-8 DBF table using Binary (NOCPTRANS) fields
LOCAL lcDbf
lcDbf = m.lcDir + "unicode_contacts.dbf"
IF USED("unicode_contacts")
    USE IN unicode_contacts
ENDIF

IF !FILE(m.lcDbf)
    CREATE TABLE (m.lcDbf) FREE ( ;
        id         I, ;
        lang_name  C(40)  NOCPTRANS, ;
        full_name  C(120) NOCPTRANS, ;
        city       C(80)  NOCPTRANS, ;
        amount     N(12,2), ;
        notes      M      NOCPTRANS ;
    )

    * Seed multilingual Unicode records (UTF-8)
    INSERT INTO unicode_contacts VALUES (1, ;
        "Hindi (हिन्दी)", ;
        "राजेश शर्मा (Rajesh Sharma)", ;
        "मुंबई, भारत", ;
        12500.50, ;
        "नमस्ते! यह स्टैंडर्ड VFP 9 TextBox, EditBox और Grid में यूनिकोड है।")

    INSERT INTO unicode_contacts VALUES (2, ;
        "Gujarati (ગુજરાતી)", ;
        "કલ્પેશ પટેલ (Kalpesh Patel)", ;
        "અમદાવાદ, ગુજરાત", ;
        28900.75, ;
        "કેમ છો! હવે જૂના VFP 9 પ્રોજેક્ટમાં ગુજરાતી અને અન્ય ભાષા સરળતાથી લખી શકાય છે.")

    INSERT INTO unicode_contacts VALUES (3, ;
        "Chinese / Japanese", ;
        "张伟 / 田中太郎", ;
        "北京 / 東京", ;
        45000.00, ;
        "你好世界！日本語と中国語と絵文字 🚀✨ が VFP 9 でそのまま動きます。")

    INSERT INTO unicode_contacts VALUES (4, ;
        "Arabic / Russian", ;
        "محمد العلي / Иван Петров", ;
        "دبي / Москва", ;
        19750.00, ;
        "مرحبا بالعالم — Привет, мир! Mixed RTL + Cyrillic + English in one record.")

    GO TOP IN unicode_contacts
ELSE
    USE (m.lcDbf) IN 0 SHARED ALIAS unicode_contacts
    GO TOP IN unicode_contacts
ENDIF

PUBLIC goUnicodeDemoForm
goUnicodeDemoForm = CREATEOBJECT("ExistingStyleUnicodeForm")
goUnicodeDemoForm.Show(1)

IF USED("unicode_contacts")
    USE IN unicode_contacts
ENDIF
RETURN


DEFINE CLASS ExistingStyleUnicodeForm AS Form
    Width       = 900
    Height      = 625
    AutoCenter  = .T.
    FontName    = "Segoe UI"
    FontSize    = 10
    BackColor   = RGB(246, 248, 252)
    Caption     = "VFP 9 SP2 + FoxPlus 0.1 — Unicode UI • FRX Reports • Multi-Threading • DBF Guard (हिन्दी • ગુજરાતી • 中文)"

    ADD OBJECT imgSpinner AS Image WITH ;
        Left = 18, Top = 12, Width = 32, Height = 32, Stretch = 1, ;
        Picture = (m.gcDemoSpinnerGif)

    ADD OBJECT lblBanner AS Label WITH ;
        Left = 58, Top = 14, AutoSize = .T., FontSize = 12, FontBold = .T., ;
        BackStyle = 0, ForeColor = RGB(22, 58, 112), ;
        Caption = "Standard VFP 9 Controls + Animated GIF: नमस्ते • નમસ્તે • 你好 • مرحبا • Привет"

    ADD OBJECT lblSub AS Label WITH ;
        Left = 58, Top = 40, AutoSize = .T., FontSize = 9, ;
        BackStyle = 0, ForeColor = RGB(85, 95, 110), ;
        Caption = "Click any TextBox/EditBox to type Unicode, or observe the live Animated GIF Image (top-left) and Animated GIF Button below!"

    * --- Standard VFP 9 Labels & TextBoxes bound directly to DBF ControlSource ---
    ADD OBJECT lblLang AS Label WITH ;
        Left = 18, Top = 76, AutoSize = .T., BackStyle = 0, ;
        Caption = "Language / भाषा:"

    ADD OBJECT txtLang AS TextBox WITH ;
        Left = 165, Top = 72, Width = 240, Height = 28, ;
        FontName = "Segoe UI", FontSize = 10, ;
        ControlSource = "unicode_contacts.lang_name"

    ADD OBJECT lblAmount AS Label WITH ;
        Left = 435, Top = 76, AutoSize = .T., BackStyle = 0, ;
        Caption = "Numeric Amount (Native Mask Kept):"

    ADD OBJECT txtAmount AS TextBox WITH ;
        Left = 675, Top = 72, Width = 160, Height = 28, ;
        FontName = "Segoe UI", FontSize = 10, Alignment = 1, ;
        InputMask = "99,99,999.99", ;
        ControlSource = "unicode_contacts.amount"

    ADD OBJECT lblName AS Label WITH ;
        Left = 18, Top = 114, AutoSize = .T., BackStyle = 0, ;
        Caption = "Full Name / नाम / નામ:"

    ADD OBJECT txtName AS TextBox WITH ;
        Left = 165, Top = 110, Width = 670, Height = 28, ;
        FontName = "Segoe UI", FontSize = 10, ;
        ControlSource = "unicode_contacts.full_name"

    ADD OBJECT lblCity AS Label WITH ;
        Left = 18, Top = 152, AutoSize = .T., BackStyle = 0, ;
        Caption = "City / शहर / શહેર:"

    ADD OBJECT txtCity AS TextBox WITH ;
        Left = 165, Top = 148, Width = 670, Height = 28, ;
        FontName = "Segoe UI", FontSize = 10, ;
        ControlSource = "unicode_contacts.city"

    ADD OBJECT lblNotes AS Label WITH ;
        Left = 18, Top = 190, AutoSize = .T., BackStyle = 0, ;
        Caption = "Unicode Notes (EditBox):"

    ADD OBJECT edtNotes AS EditBox WITH ;
        Left = 165, Top = 188, Width = 670, Height = 82, ;
        FontName = "Segoe UI", FontSize = 10, ;
        ControlSource = "unicode_contacts.notes"

    * --- Standard VFP 9 Grid displaying live UTF-8 DBF records ---
    ADD OBJECT grdContacts AS Grid WITH ;
        Left = 18, Top = 284, Width = 817, Height = 220, ;
        RecordSource = "unicode_contacts", ;
        ColumnCount = 4, ;
        RowHeight = 26, ;
        DeleteMark = .F., ;
        FontName = "Segoe UI", FontSize = 10

    * --- Action Buttons (Row 1 & Row 2) ---
    ADD OBJECT cmdAdd AS CommandButton WITH ;
        Left = 18, Top = 516, Width = 160, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, ;
        Caption = "+ Add Record (नया)"

    ADD OBJECT cmdReport AS CommandButton WITH ;
        Left = 186, Top = 516, Width = 215, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, FontBold = .T., ;
        Caption = "Preview Unicode FRX Report"

    ADD OBJECT cmdMultiThread AS CommandButton WITH ;
        Left = 409, Top = 516, Width = 215, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, FontBold = .T., ;
        Picture = (m.gcDemoSpinnerGif), ;
        Caption = "Parallel Multi-Thread Jobs"

    ADD OBJECT cmdDbfGuard AS CommandButton WITH ;
        Left = 632, Top = 516, Width = 203, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, FontBold = .T., ;
        Caption = "Test DBF Corrupt & Repair"

    ADD OBJECT cmdCopy AS CommandButton WITH ;
        Left = 18, Top = 558, Width = 155, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, ;
        Caption = "Copy (CF_UNICODE)"

    ADD OBJECT cmdMsg AS CommandButton WITH ;
        Left = 180, Top = 558, Width = 190, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, FontBold = .T., ;
        Caption = "Rich HTML MESSAGEBOX()"

    ADD OBJECT cmdZipCrypto AS CommandButton WITH ;
        Left = 377, Top = 558, Width = 185, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, FontBold = .T., ;
        Caption = "ZIP(Pwd) • JSON • Crypto"

    ADD OBJECT cmdLargeFile AS CommandButton WITH ;
        Left = 569, Top = 558, Width = 162, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, ;
        Caption = "Test >2 GB Engine"

    ADD OBJECT cmdClose AS CommandButton WITH ;
        Left = 738, Top = 558, Width = 97, Height = 34, ;
        FontName = "Segoe UI", FontSize = 9, Cancel = .T., ;
        Caption = "Close"

    PROCEDURE Init()
        WITH THIS.grdContacts
            .Columns(1).ControlSource = "unicode_contacts.lang_name"
            .Columns(1).Width = 150
            .Columns(1).Header1.Caption = "Language / भाषा"
            .Columns(1).Header1.FontName = "Segoe UI"

            .Columns(2).ControlSource = "unicode_contacts.full_name"
            .Columns(2).Width = 280
            .Columns(2).Header1.Caption = "Full Name / नाम / નામ"
            .Columns(2).Header1.FontName = "Segoe UI"

            .Columns(3).ControlSource = "unicode_contacts.city"
            .Columns(3).Width = 220
            .Columns(3).Header1.Caption = "City / शहर / 城市"
            .Columns(3).Header1.FontName = "Segoe UI"

            .Columns(4).ControlSource = "unicode_contacts.amount"
            .Columns(4).Width = 120
            .Columns(4).Header1.Caption = "Amount"
            .Columns(4).Header1.FontName = "Segoe UI"
        ENDWITH

        * Bind form immediately on Init (also happens automatically via watcher)
        FoxPlus_BindForm(THIS)
    ENDPROC

    PROCEDURE grdContacts.AfterRowColChange(nColIndex)
        U8_EDITHIDE()
        THISFORM.Refresh()
    ENDPROC

    PROCEDURE cmdAdd.Click()
        U8_EDITHIDE()
        LOCAL lnNextId
        CALCULATE MAX(id) TO lnNextId IN unicode_contacts
        INSERT INTO unicode_contacts VALUES ( ;
            m.lnNextId + 1, ;
            "Mixed Unicode", ;
            "नया नाम / નવું નામ / New User", ;
            "पुणे / સુરત / Tokyo", ;
            1000.00, ;
            "Type any Unicode language here...")
        THISFORM.Refresh()
        THISFORM.txtName.SetFocus()
    ENDPROC

    PROCEDURE cmdCopy.Click()
        U8_EDITSYNC()
        LOCAL lcName
        lcName = RTRIM(unicode_contacts.full_name)
        U8_SETCLIP(m.lcName)
        MESSAGEBOX("Copied to Windows Unicode Clipboard:" + CHR(13) + CHR(10) + ;
                   m.lcName + CHR(13) + CHR(10) + ;
                   "Codepoints (U8_LEN): " + TRANSFORM(U8_LEN(m.lcName)) + ;
                   "  |  UTF-8 Bytes (LEN): " + TRANSFORM(LEN(m.lcName)), ;
                   64, "Unicode Clipboard — क्लिपबोर्ड")
    ENDPROC

    PROCEDURE cmdMsg.Click()
        U8_EDITSYNC()
        * Standard VFP MESSAGEBOX() renders <b>bold</b>, <i>italic</i>, <u>underline</u>, <color> & UTF-8 automatically!
        MESSAGEBOX( ;
            "<b>Rich HTML Formatting in Native VFP MESSAGEBOX()!</b><br><br>" + ;
            "• <b>Bold</b>, <i>Italic</i>, <u>Underline</u>, <s>Strike</s> & <color=#0066CC><b>Custom Color</b></color><br>" + ;
            "• <b>Full Name:</b> " + RTRIM(unicode_contacts.full_name) + "<br>" + ;
            "• <i>City:</i> <u>" + RTRIM(unicode_contacts.city) + "</u><br>" + ;
            "• <b>Notes:</b> " + unicode_contacts.notes + "<br><br>" + ;
            "<color=#555555>OS: " + FOXP_OS() + "</color>", ;
            64, "Enhanced Rich MESSAGEBOX() — यूनिकोड संवाद")
    ENDPROC

    PROCEDURE cmdZipCrypto.Click()
        U8_EDITSYNC()
        LOCAL lcPlain, lcSha256, lcSha3, lcAesCt, lcAesDec, lcRsaKeys, lcSig, llSigOk, lcZipStr, loJson, lcJsonOut
        lcPlain   = RTRIM(unicode_contacts.full_name) + " — " + RTRIM(unicode_contacts.city)
        lcSha256  = HASH_STR(m.lcPlain, "SHA256")
        lcSha3    = HASH_STR(m.lcPlain, "SHA3-256")
        lcAesCt   = ENC_STR(m.lcPlain, "MySecretKey#2026", "AES-256-GCM")
        lcAesDec  = DEC_STR(m.lcAesCt, "MySecretKey#2026")
        lcRsaKeys = RSA_KEYGEN(2048)
        lcSig     = RSA_SIGN(m.lcPlain, m.lcRsaKeys)
        llSigOk   = RSA_VERIFY(m.lcPlain, m.lcSig, m.lcRsaKeys)
        lcZipStr  = ZIP_STR(REPLICATE(m.lcPlain, 20))
        loJson    = JSON('{"contact":"' + RTRIM(unicode_contacts.full_name) + '","amount":' + TRANSFORM(unicode_contacts.amount) + ',"verified":true}')
        lcJsonOut = JSON(m.loJson)

        MESSAGEBOX( ;
            "<b>ZIP, JSON, SHA-3 & Cryptography Verification:</b><br><br>" + ;
            "• <b>Input:</b> " + m.lcPlain + "<br>" + ;
            "• <b>JSON Roundtrip:</b> <code>" + m.lcJsonOut + "</code><br>" + ;
            "• <b>SHA-256:</b> <i>" + LEFT(m.lcSha256, 32) + "...</i><br>" + ;
            "• <b>SHA3-256:</b> <i>" + LEFT(m.lcSha3, 32) + "...</i><br>" + ;
            "• <b>AES-256-GCM Decrypted:</b> <color=green><b>" + m.lcAesDec + "</b></color><br>" + ;
            "• <b>RSA-2048 Digital Signature Verified:</b> " + IIF(m.llSigOk, "<color=green><b>TRUE</b></color>", "FALSE") + "<br>" + ;
            "• <b>Deflate Compressed 20x Repeat:</b> " + TRANSFORM(LEN(m.lcPlain)*20) + " B -> <b>" + TRANSFORM(LEN(m.lcZipStr)) + " B</b>", ;
            64, "ZIP • JSON • SHA-3 • AES-256-GCM • RSA-2048")
    ENDPROC

    PROCEDURE cmdLargeFile.Click()
        LOCAL lcTmp, lh, lnTargetOffset, lnNewPos, lcPayload, lcReadBack, lnSize
        lcTmp = ADDBS(SYS(2023)) + "foxplus_sparse_3gb.bin"
        lh = LF_OPEN(m.lcTmp, 3, .T.)  && Create sparse file (uses ~0 KB disk!)
        lnTargetOffset = 3221225472    && 3.0 GB (well past VFP's 2 GB wall!)
        lnNewPos = LF_SEEK(m.lh, m.lnTargetOffset, 0)
        lcPayload = "FoxPlus >2GB Verified: नमस्ते • ગુજરાતી • 中文!"
        LF_WRITE(m.lh, m.lcPayload)
        lnSize = LF_SIZE(m.lh)
        LF_SEEK(m.lh, m.lnTargetOffset, 0)
        lcReadBack = LF_READ(m.lh, LEN(m.lcPayload))
        LF_CLOSE(m.lh)
        U8_DELFILE(m.lcTmp)

        MESSAGEBOX( ;
            "64-Bit Large File Test (>2 GB Limit Broken!):" + CHR(13) + CHR(10) + ;
            "Seek Offset: " + TRANSFORM(m.lnNewPos, "9,999,999,999") + " bytes (3.00 GB)" + CHR(13) + CHR(10) + ;
            "Reported File Size: " + TRANSFORM(m.lnSize, "9,999,999,999") + " bytes" + CHR(13) + CHR(10) + ;
            "Read Back @ 3.00 GB: " + m.lcReadBack, ;
            64, "64-Bit File I/O Success")
    ENDPROC

    PROCEDURE cmdClose.Click()
        U8_EDITHIDE()
        THISFORM.Release()
    ENDPROC

    PROCEDURE cmdReport.Click()
        U8_EDITHIDE()
        LOCAL lcFrx, lnOldRb, lnRec
        lcFrx = ADDBS(SYS(2023)) + "foxplus_unicode_demo.frx"
        lnRec = RECNO("unicode_contacts")
        FoxPlus_CreateSampleFrx(m.lcFrx, "unicode_contacts", "यूनिकोड रिपोर्ट • યુનિકોડ રિપોર્ટ • 中文报表")
        lnOldRb = SET("REPORTBEHAVIOR")
        SET REPORTBEHAVIOR 90
        GO TOP IN unicode_contacts
        REPORT FORM (m.lcFrx) PREVIEW
        IF BETWEEN(m.lnRec, 1, RECCOUNT("unicode_contacts"))
            GO (m.lnRec) IN unicode_contacts
        ENDIF
        SET REPORTBEHAVIOR (m.lnOldRb)
        THISFORM.Refresh()
    ENDPROC

    PROCEDURE cmdMultiThread.Click()
        U8_EDITHIDE()
        LOCAL lnT1, lnT2, lnT3, lcSampleFile
        lcSampleFile = FULLPATH("FoxPlus.fll")
        * Launch 2 parallel VFP background workers + 1 native C++ SHA-256 hash thread simultaneously!
        lnT1 = FoxPlus_RunVfpAsync("LOCAL i, s" + CHR(13)+CHR(10) + "s = 0" + CHR(13)+CHR(10) + "FOR i = 1 TO 250000" + CHR(13)+CHR(10) + "  s = s + i" + CHR(13)+CHR(10) + "ENDFOR" + CHR(13)+CHR(10) + "RETURN 'Worker #1 Sum=' + TRANSFORM(s)")
        lnT2 = FoxPlus_RunVfpAsync("RETURN 'Worker #2 PID=' + TRANSFORM(_VFP.ProcessId) + ' • नमस्ते • 中文'")
        lnT3 = MT_HASHFILE(m.lcSampleFile)

        MT_WAIT(m.lnT1, 15000, .T.)
        MT_WAIT(m.lnT2, 15000, .T.)
        MT_WAIT(m.lnT3, 15000, .T.)

        MESSAGEBOX( ;
            "3 Background OS Threads Completed Without Freezing UI:" + CHR(13)+CHR(10)+CHR(13)+CHR(10) + ;
            "1) " + MT_RESULT(m.lnT1) + CHR(13)+CHR(10) + ;
            "2) " + MT_RESULT(m.lnT2) + CHR(13)+CHR(10) + ;
            "3) SHA-256(FoxPlus.fll): " + LEFT(MT_RESULT(m.lnT3), 32) + "...", ;
            64, "Multi-Threading Engine (MT_*)")
        MT_FREE(0)
    ENDPROC

    PROCEDURE cmdDbfGuard.Click()
        U8_EDITHIDE()
        LOCAL lcTestDbf, lhRaw, lcBeforeCheck, lcRepairLog, llHealed, lcRecovered
        lcTestDbf = ADDBS(SYS(2023)) + "corrupt_demo.dbf"
        IF USED("corrupt_demo")
            USE IN corrupt_demo
        ENDIF
        CREATE TABLE (m.lcTestDbf) FREE (id I, title C(60) NOCPTRANS, notes M NOCPTRANS)
        INSERT INTO corrupt_demo VALUES (1, "नमस्ते • ગુજરાતી", "Memo intact after crash repair!")
        USE IN corrupt_demo

        * Simulate power-loss corruption: clobber signature byte & header record count + append torn tail
        lhRaw = LF_OPEN(m.lcTestDbf, 2)
        LF_SEEK(m.lhRaw, 0, 0)
        LF_WRITE(m.lhRaw, CHR(0xFF))  && Invalid signature -> Error 15!
        LF_SEEK(m.lhRaw, 4, 0)
        LF_WRITE(m.lhRaw, BINTOC(9999, "4RS"))  && Wrong RecCount -> Error 2091!
        LF_SEEK(m.lhRaw, 0, 2)
        LF_WRITE(m.lhRaw, "TORN_CRASH_TAIL")
        LF_CLOSE(m.lhRaw)

        lcBeforeCheck = DBF_CHECK(m.lcTestDbf)
        lcRepairLog   = ""
        llHealed      = FoxPlus_SafeUse(m.lcTestDbf, "corrupt_demo", .F., .F., @lcRepairLog)
        lcRecovered   = IIF(m.llHealed, RTRIM(corrupt_demo.title) + " | " + corrupt_demo.notes, "FAILED")
        IF USED("corrupt_demo")
            USE IN corrupt_demo
        ENDIF

        MESSAGEBOX( ;
            "Before Repair (DBF_CHECK):" + CHR(13)+CHR(10) + m.lcBeforeCheck + CHR(13)+CHR(10)+CHR(13)+CHR(10) + ;
            "After FoxPlus_SafeUse() Auto-Heal:" + CHR(13)+CHR(10) + m.lcRepairLog + CHR(13)+CHR(10)+CHR(13)+CHR(10) + ;
            "Recovered Record: " + m.lcRecovered + CHR(13)+CHR(10)+CHR(13)+CHR(10) + ;
            "SMB2/3 Audit: " + DBF_SMBAUDIT(), ;
            64, "DBF Corruption Guard & Auto-Repair")
    ENDPROC
ENDDEFINE
