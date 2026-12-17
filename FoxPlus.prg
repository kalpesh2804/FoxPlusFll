* ============================================================================
* FoxPlus.prg — Zero-Touch Unicode UI & Limitations Layer for VFP 9 SP2
* ============================================================================
* DROP-IN USAGE FOR ANY EXISTING VFP 9 PROJECT:
*   Add ONE line near the top of your main startup PRG:
*       DO FoxPlus.prg
*
*   What becomes enabled automatically across your existing project:
*   1. Native Label, Grid, Header, CommandButton, CheckBox, OptionButton,
*      Page, ComboBox, Form Caption, and MESSAGEBOX() render UTF-8 Unicode.
*   2. Every existing character-type TextBox and EditBox on every Form (even
*      existing .SCX forms opened via DO FORM) automatically upgrades to a
*      true Win32 Unicode editor on focus — supporting Hindi, Gujarati, CJK,
*      Arabic, Cyrillic, Emoji, IME, Clipboard, and DBF ControlSource sync,
*      while leaving Date, Numeric, and Currency TextBoxes untouched!
*   3. VFP 9's SYS(3050) buffer memory bug on modern 16-64 GB RAM PCs is fixed.
*   4. Optional High-DPI mode, >2 GB 64-bit File I/O (LF_*), UTF-8 String &
*      Long-Path File functions (U8_*), >16 MB StringBuilder (SB_*), and
*      TLS 1.2/1.3 HTTPS (HTTP_REQUEST) are loaded and ready.
* ============================================================================
LPARAMETERS tlEnableHighDpi, tlDisableAutoFormWatch

#DEFINE WM_FOXPLUS_NOTIFY    0x8255   && WM_APP (0x8000) + 0x255
#DEFINE WM_FOXPLUS_TASKDONE  0x8256   && WM_APP (0x8000) + 0x256

LOCAL lcThisDir, lcFllPath, lcPrgPath
lcPrgPath = SYS(16)
IF AT(" ", lcPrgPath) > 0 AND UPPER(LEFT(lcPrgPath, 9)) == "PROCEDURE"
    lcPrgPath = SUBSTR(lcPrgPath, AT(" ", lcPrgPath, 2) + 1)
ENDIF
lcThisDir = ADDBS(JUSTPATH(lcPrgPath))
lcFllPath = lcThisDir + "FoxPlus.fll"
IF !FILE(lcFllPath)
    lcFllPath = FULLPATH("FoxPlus.fll")
ENDIF

IF !FILE(lcFllPath)
    ERROR "FoxPlus.fll not found at: " + lcFllPath
    RETURN .F.
ENDIF

* Make sure this PRG stays in SET PROCEDURE so helper functions & classes remain accessible
IF !(UPPER(JUSTFNAME(lcPrgPath)) $ UPPER(SET("PROCEDURE")))
    SET PROCEDURE TO (lcPrgPath) ADDITIVE
ENDIF

* Load FoxPlus.fll additively (preserving any existing FLLs in the project)
IF !(UPPER("FoxPlus.fll") $ UPPER(SET("LIBRARY")))
    SET LIBRARY TO (lcFllPath) ADDITIVE
ENDIF

* Optional High-DPI crisp rendering on Windows 10/11
IF m.tlEnableHighDpi
    FOXP_HIGHDPI(2)
ENDIF

* Install in-process IAT GDI/Window/Message UTF-8 hooks (Unicode ON by default; toggle anytime via SET_UNICODE("OFF") / SET_UNICODE("ON"))
FOXP_INIT(.T.)

* Fix VFP 9's SYS(3050) excessive memory grab / OOM error on 16GB-64GB RAM machines
FoxPlus_OptimizeMemory()

* Start global manager on _SCREEN (FoxPlus.fll's native C++ engine handles
* automatic Form/Control/GIF/Flush tracking with zero VFP Timer overhead!)
IF TYPE("_SCREEN.oFoxPlus") != "O" OR ISNULL(_SCREEN.oFoxPlus)
    _SCREEN.AddProperty("oFoxPlus", CREATEOBJECT("FoxPlusManager", .F.))
ELSE
    _SCREEN.oFoxPlus.SetAutoWatch(.F.)
ENDIF

RETURN .T.


* ----------------------------------------------------------------------------
* Public Helper Procedures for Existing Projects
* ----------------------------------------------------------------------------

FUNCTION FoxPlus_OptimizeMemory(tnFgMaxMB, tnBgMaxMB)
    LOCAL lnFgBytes, lnBgBytes
    lnFgBytes = EVL(m.tnFgMaxMB, 256) * 1024 * 1024
    lnBgBytes = EVL(m.tnBgMaxMB,  64) * 1024 * 1024
    * Cap VFP foreground/background buffer pools safely within 32-bit address space
    IF VAL(SYS(3050, 1)) > m.lnFgBytes OR VAL(SYS(3050, 1)) <= 0
        SYS(3050, 1, m.lnFgBytes)
    ENDIF
    IF VAL(SYS(3050, 2)) > m.lnBgBytes OR VAL(SYS(3050, 2)) <= 0
        SYS(3050, 2, m.lnBgBytes)
    ENDIF
    RETURN SYS(3050, 1)
ENDFUNC

FUNCTION FoxPlus_BindForm(toForm)
    IF VARTYPE(m.toForm) != "O" OR ISNULL(m.toForm)
        RETURN .F.
    ENDIF
    IF TYPE("_SCREEN.oFoxPlus") != "O" OR ISNULL(_SCREEN.oFoxPlus)
        _SCREEN.AddProperty("oFoxPlus", CREATEOBJECT("FoxPlusManager", .T.))
    ENDIF
    RETURN _SCREEN.oFoxPlus.BindForm(m.toForm)
ENDFUNC

FUNCTION FoxPlus_BindControl(toCtrl)
    IF VARTYPE(m.toCtrl) != "O" OR ISNULL(m.toCtrl)
        RETURN .F.
    ENDIF
    IF TYPE("_SCREEN.oFoxPlus") != "O" OR ISNULL(_SCREEN.oFoxPlus)
        _SCREEN.AddProperty("oFoxPlus", CREATEOBJECT("FoxPlusManager", .T.))
    ENDIF
    RETURN _SCREEN.oFoxPlus.BindControl(m.toCtrl)
ENDFUNC

FUNCTION FoxPlus_Shutdown()
    U8_EDITHIDE()
    IF TYPE("_SCREEN.oFoxPlus") == "O" AND !ISNULL(_SCREEN.oFoxPlus)
        _SCREEN.oFoxPlus.Cleanup()
        _SCREEN.oFoxPlus = .NULL.
    ENDIF
    FOXP_UNINIT()
    RETURN .T.
ENDFUNC

* ----------------------------------------------------------------------------
* Multi-Threading Helpers: Parallel VFP Worker & Async Task Callbacks
* ----------------------------------------------------------------------------

FUNCTION FoxPlus_RegisterTaskCallback(tnTaskId, toCallbackObj, tcMethodName)
    IF m.tnTaskId <= 0 OR VARTYPE(m.toCallbackObj) != "O" OR ISNULL(m.toCallbackObj)
        RETURN .F.
    ENDIF
    IF TYPE("_SCREEN.oFoxPlus") != "O" OR ISNULL(_SCREEN.oFoxPlus)
        _SCREEN.AddProperty("oFoxPlus", CREATEOBJECT("FoxPlusManager", .T.))
    ENDIF
    RETURN _SCREEN.oFoxPlus.RegisterMtCallback(m.tnTaskId, m.toCallbackObj, EVL(m.tcMethodName, "OnTaskDone"))
ENDFUNC

* Launches arbitrary 32-Bit xBase code in a parallel headless vfp9.exe OS process
* on a background C++ thread. Supports BOTH (oCallbackObj, cFinishMethod, cProgressMethod)
* AND ("FinishFuncName", "ProgressFuncName")!
FUNCTION FoxPlus_RunVfpAsync(tcVfpCode, tvCallbackObjOrFunc, tcFinishMethod, tcProgressMethod, tnTimeoutMs)
    LOCAL lcTmpDir, lcJobId, lcPrg, lcFpw, lcFll, lcWrapper, lcCmd, lnTaskId, lnWaitMax
    lnWaitMax = IIF(VARTYPE(m.tcProgressMethod) == "N", m.tcProgressMethod, EVL(m.tnTimeoutMs, 60000))
    lcTmpDir  = ADDBS(SYS(2023))
    lcJobId   = "foxpmt_" + SYS(2015) + "_" + TRANSFORM(SECONDS() * 1000, "@L 99999999")
    lcPrg     = m.lcTmpDir + m.lcJobId + ".prg"
    lcFpw     = m.lcTmpDir + m.lcJobId + ".fpw"
    lcFll     = FULLPATH("FoxPlus.fll")
    IF !FILE(m.lcFll)
        lcFll = ADDBS(JUSTPATH(SYS(16))) + "FoxPlus.fll"
    ENDIF

    STRTOFILE("SCREEN=OFF" + CHR(13)+CHR(10) + ;
              "RESOURCE=OFF" + CHR(13)+CHR(10) + ;
              "CATMAN=OFF" + CHR(13)+CHR(10) + ;
              'COMMAND=DO "' + m.lcPrg + '"' + CHR(13)+CHR(10), m.lcFpw, 0)

    TEXT TO lcWrapper NOSHOW TEXTMERGE
SET TALK OFF
SET SAFETY OFF
SET TABLEVALIDATE TO 3
SET LIBRARY TO "<<m.lcFll>>" ADDITIVE
LOCAL lvWorkerRet
lvWorkerRet = WorkerPayload()
IF VARTYPE(m.lvWorkerRet) == "C" AND !EMPTY(m.lvWorkerRet)
    MT_WRITESTDOUT(m.lvWorkerRet)
ENDIF
SET LIBRARY TO
ERASE "<<m.lcFpw>>"
QUIT

PROCEDURE WorkerReturn(tcOut)
    MT_WRITESTDOUT(TRANSFORM(m.tcOut))
ENDPROC

FUNCTION WorkerPayload()
<<m.tcVfpCode>>
ENDFUNC
    ENDTEXT

    STRTOFILE(m.lcWrapper, m.lcPrg, 0)
    lcCmd = '"' + _VFP.FullName + '" -C"' + m.lcFpw + '"'
    IF VARTYPE(m.tvCallbackObjOrFunc) == "O" AND !ISNULL(m.tvCallbackObjOrFunc)
        lnTaskId = MT_EXEC(m.lcCmd, FULLPATH(""), m.lnWaitMax, ;
            m.tvCallbackObjOrFunc, EVL(m.tcFinishMethod, "OnTaskDone"), ;
            IIF(VARTYPE(m.tcProgressMethod) == "C", m.tcProgressMethod, ""))
    ELSE
        IF VARTYPE(m.tvCallbackObjOrFunc) == "C" AND !EMPTY(m.tvCallbackObjOrFunc)
            lnTaskId = MT_EXEC(m.lcCmd, FULLPATH(""), m.lnWaitMax, ;
                m.tvCallbackObjOrFunc, IIF(VARTYPE(m.tcFinishMethod) == "C", m.tcFinishMethod, ""))
        ELSE
            lnTaskId = MT_EXEC(m.lcCmd, FULLPATH(""), m.lnWaitMax, 0)
        ENDIF
    ENDIF
    RETURN m.lnTaskId
ENDFUNC

* ----------------------------------------------------------------------------
* DBF Corruption Protection & Auto-Healing Table Open Wrapper
* ----------------------------------------------------------------------------

FUNCTION FoxPlus_SetAutoFlush(tnIntervalMs)
    IF TYPE("_SCREEN.oFoxPlus") == "O" AND !ISNULL(_SCREEN.oFoxPlus)
        RETURN _SCREEN.oFoxPlus.SetDbfAutoFlush(EVL(m.tnIntervalMs, 3000))
    ENDIF
    RETURN .F.
ENDFUNC

* Opens a DBF safely; if corrupted (Error 15 / 41 / 2091), automatically repairs
* DBF + FPT headers at the binary Win32 level (creating .bak backup) and re-opens!
FUNCTION FoxPlus_SafeUse(tcDbfPath, tcAlias, tlExclusive, tlNoBackup, tcOutRepairLog)
    LOCAL lcFullDbf, lcAlias, llOpened, lnErr, lcFixJson
    lcFullDbf = FULLPATH(m.tcDbfPath)
    IF EMPTY(JUSTEXT(m.lcFullDbf))
        lcFullDbf = m.lcFullDbf + ".dbf"
    ENDIF
    lcAlias = EVL(m.tcAlias, JUSTSTEM(m.lcFullDbf))
    IF USED(m.lcAlias)
        USE IN (m.lcAlias)
    ENDIF

    llOpened = .F.
    lnErr    = 0
    TRY
        IF m.tlExclusive
            USE (m.lcFullDbf) IN 0 EXCLUSIVE ALIAS (m.lcAlias)
        ELSE
            USE (m.lcFullDbf) IN 0 SHARED ALIAS (m.lcAlias)
        ENDIF
        llOpened = USED(m.lcAlias)
    CATCH TO loEx
        lnErr = loEx.ErrorNo
    ENDTRY

    * Error 15 (Not a table), 41 (Memo file missing/invalid), 2091 (Table corrupted)
    IF !m.llOpened AND INLIST(m.lnErr, 15, 41, 2091)
        lcFixJson = DBF_REPAIR(m.lcFullDbf, !m.tlNoBackup)
        tcOutRepairLog = m.lcFixJson
        TRY
            IF m.tlExclusive
                USE (m.lcFullDbf) IN 0 EXCLUSIVE ALIAS (m.lcAlias)
            ELSE
                USE (m.lcFullDbf) IN 0 SHARED ALIAS (m.lcAlias)
            ENDIF
            llOpened = USED(m.lcAlias)
        CATCH
            llOpened = .F.
        ENDTRY
    ENDIF
    RETURN m.llOpened
ENDFUNC

* ----------------------------------------------------------------------------
* Unicode FRX Reporting Helpers (Works with ReportBehavior 80 & 90)
* ----------------------------------------------------------------------------

* Renders any existing .FRX report (containing UTF-8 fields/captions) to PNG image(s).
* If tnPageNo is omitted or 0, exports page 1 to tcOutPngPath (and page 2..N if multi-page).
FUNCTION FoxPlus_ReportToPng(tcFrxPath, tcOutPngPath, tnPageNo, tcAlias)
    LOCAL lnOldRb, lnOldSel, loListener, lnTotalPages, lnPage, lcOutFile
    lnOldSel = SELECT()
    IF !EMPTY(m.tcAlias) AND USED(m.tcAlias)
        SELECT (m.tcAlias)
    ENDIF
    lnOldRb = SET("REPORTBEHAVIOR")
    SET REPORTBEHAVIOR 90

    loListener = CREATEOBJECT("UnicodeReportListener")
    loListener.ListenerType     = 3   && Paginated cached GDI+ pages
    loListener.QuietMode        = .T.
    loListener.PreviewContainer = CREATEOBJECT("FoxPlusSilentPreview") && Prevent modal Preview UI block!

    REPORT FORM (m.tcFrxPath) OBJECT m.loListener NOCONSOLE
    lnTotalPages = m.loListener.PageTotal

    IF m.lnTotalPages > 0
        IF EVL(m.tnPageNo, 0) > 0
            IF m.tnPageNo <= m.lnTotalPages
                m.loListener.OutputPage(m.tnPageNo, m.tcOutPngPath, 104) && 104 = PNG
            ENDIF
        ELSE
            FOR lnPage = 1 TO m.lnTotalPages
                IF m.lnPage == 1
                    lcOutFile = m.tcOutPngPath
                ELSE
                    lcOutFile = FORCEEXT(ADDBS(JUSTPATH(m.tcOutPngPath)) + JUSTSTEM(m.tcOutPngPath) + "_p" + TRANSFORM(m.lnPage), JUSTEXT(m.tcOutPngPath))
                ENDIF
                m.loListener.OutputPage(m.lnPage, m.lcOutFile, 104)
            ENDFOR
        ENDIF
    ENDIF

    SET REPORTBEHAVIOR (m.lnOldRb)
    SELECT (m.lnOldSel)
    RETURN m.lnTotalPages
ENDFUNC

* Exports all pages of any .FRX report directly to a UTF-8 PDF file via FoxPlus_ReportToPng + PDF_FROM_IMAGE
FUNCTION FoxPlus_ReportToPdf(tcFrxPath, tcOutPdfPath, tcAlias, tnPageW, tnPageH)
    LOCAL lcBasePng, lnPages, lcList, lnI, lcPgFile, lnRes, lcStem, lcDir
    lcBasePng = ADDBS(SYS(2023)) + "foxp_r2p_" + SYS(2015) + ".png"
    lnPages   = FoxPlus_ReportToPng(m.tcFrxPath, m.lcBasePng, 0, m.tcAlias)
    IF m.lnPages <= 0 OR !FILE(m.lcBasePng)
        RETURN -1
    ENDIF
    lcDir  = ADDBS(JUSTPATH(m.lcBasePng))
    lcStem = JUSTSTEM(m.lcBasePng)
    lcList = m.lcBasePng
    FOR lnI = 2 TO m.lnPages
        lcPgFile = m.lcDir + m.lcStem + "_p" + TRANSFORM(m.lnI) + ".png"
        IF FILE(m.lcPgFile)
            lcList = m.lcList + "|" + m.lcPgFile
        ENDIF
    ENDFOR
    lnRes = PDF_FROM_IMAGE(m.lcList, m.tcOutPdfPath, EVL(m.tnPageW, 595), EVL(m.tnPageH, 842))
    ERASE (m.lcBasePng)
    FOR lnI = 2 TO m.lnPages
        ERASE (m.lcDir + m.lcStem + "_p" + TRANSFORM(m.lnI) + ".png")
    ENDFOR
    RETURN m.lnRes
ENDFUNC

* Creates a ready-to-run VFP 9 .FRX report from any open cursor/table styled with Segoe UI
FUNCTION FoxPlus_CreateSampleFrx(tcFrxPath, tcAlias, tcUnicodeTitle)
    LOCAL lnOldSel
    lnOldSel = SELECT()
    SELECT (m.tcAlias)
    CREATE REPORT (m.tcFrxPath) FROM (m.tcAlias) COLUMN WIDTH 256

    * Upgrade generated FRX font to Segoe UI so complex Indic/CJK/Arabic scripts shape cleanly
    USE (FORCEEXT(m.tcFrxPath, "frx")) IN 0 EXCLUSIVE ALIAS _tmp_frx_edit
    SELECT _tmp_frx_edit
    REPLACE ALL fontface WITH "Segoe UI", fontsize WITH 10 FOR !EMPTY(fontface)
    IF !EMPTY(m.tcUnicodeTitle)
        * Update first label or add Unicode report header expression if present
        LOCATE FOR objtype == 5
        IF FOUND("_tmp_frx_edit")
            REPLACE expr WITH '"' + m.tcUnicodeTitle + '"'
        ENDIF
    ENDIF
    USE IN _tmp_frx_edit
    SELECT (m.lnOldSel)
    RETURN FILE(FORCEEXT(m.tcFrxPath, "frx"))
ENDFUNC

* ----------------------------------------------------------------------------
* Animated GIF Helpers for Standard VFP Image (Picture) & CommandButton
* ----------------------------------------------------------------------------

* Attaches a smooth GDI+ multi-frame Animated GIF to ANY VFP Image, CommandButton,
* or Container control without disk temp files or flicker!
* tnAlign (for CommandButton): 0 = Left of Caption (default), 1 = Centered, 2 = Right
FUNCTION FoxPlus_SetAnimGif(toCtrl, tcGifPath, tnIconSize, tnAlign)
    IF VARTYPE(m.toCtrl) != "O" OR ISNULL(m.toCtrl) OR EMPTY(m.tcGifPath)
        RETURN 0
    ENDIF
    IF TYPE("_SCREEN.oFoxPlus") != "O" OR ISNULL(_SCREEN.oFoxPlus)
        _SCREEN.AddProperty("oFoxPlus", CREATEOBJECT("FoxPlusManager", .T.))
    ENDIF
    RETURN _SCREEN.oFoxPlus.AttachGifToControl(m.toCtrl, m.tcGifPath, EVL(m.tnIconSize, 0), EVL(m.tnAlign, 0))
ENDFUNC

FUNCTION FoxPlus_PlayAnimGif(toCtrl, tlPlay)
    IF VARTYPE(m.toCtrl) == "O" AND !ISNULL(m.toCtrl) AND PEMSTATUS(m.toCtrl, "_nGifSlotId", 5) AND m.toCtrl._nGifSlotId > 0
        RETURN GIF_PLAY(m.toCtrl._nGifSlotId, m.tlPlay)
    ENDIF
    RETURN .F.
ENDFUNC

* ----------------------------------------------------------------------------
* Compiler & Capacity Limit Helpers (>26 Params, >8KB Exec, 65KB PRG Auditor)
* ----------------------------------------------------------------------------

FUNCTION FoxPlus_Params()
    RETURN CREATEOBJECT("FoxPlusParamBag")
ENDFUNC

FUNCTION FoxPlus_ExecLargeCode(tcUtf8Code)
    * EXECSCRIPT executes unlimited multi-line FoxPro code without the 8,192-char `&` macro limit
    RETURN EXECSCRIPT(m.tcUtf8Code)
ENDFUNC

FUNCTION FoxPlus_AuditPrgLimits(tcPrgPath)
    IF !U8_FILE(m.tcPrgPath)
        RETURN '{"valid":false,"oversizedCount":0}'
    ENDIF
    LOCAL lcSrc, laLines[1], lnLines, lnI, lcLine, lcUpper, lcCurProc, lnProcBytes, lnOversized, lcWarnings
    lcSrc       = U8_FILETOSTR(m.tcPrgPath)
    lnLines     = ALINES(laLines, m.lcSrc)
    lcCurProc   = "(top-level)"
    lnProcBytes = 0
    lnOversized = 0
    lcWarnings  = ""

    FOR lnI = 1 TO m.lnLines
        lcLine  = laLines[m.lnI]
        lcUpper = UPPER(ALLTRIM(m.lcLine))
        IF LEFT(m.lcUpper, 10) == "PROCEDURE " OR LEFT(m.lcUpper, 9) == "FUNCTION "
            IF m.lnProcBytes > 60000
                lnOversized = m.lnOversized + 1
                lcWarnings  = m.lcWarnings + m.lcCurProc + "(" + TRANSFORM(m.lnProcBytes) + "B);"
            ENDIF
            lcCurProc   = ALLTRIM(SUBSTR(ALLTRIM(m.lcLine), AT(" ", ALLTRIM(m.lcLine)) + 1))
            lnProcBytes = 0
        ENDIF
        lnProcBytes = m.lnProcBytes + LEN(m.lcLine) + 2
    ENDFOR
    IF m.lnProcBytes > 60000
        lnOversized = m.lnOversized + 1
        lcWarnings  = m.lcWarnings + m.lcCurProc + "(" + TRANSFORM(m.lnProcBytes) + "B);"
    ENDIF

    RETURN '{"valid":true,"totalBytes":' + TRANSFORM(LEN(m.lcSrc)) + ;
           ',"oversizedProcedures":' + TRANSFORM(m.lnOversized) + ;
           ',"warnings":"' + m.lcWarnings + '"}'
ENDFUNC


* ============================================================================
* Class: FoxPlusManager — Automatic Form & Control Unicode Enhancer
* ============================================================================
DEFINE CLASS FoxPlusManager AS Custom
    oTimer        = .NULL.
    oFlushTimer   = .NULL.
    oMtCallbacks  = .NULL.
    oActiveCtrl   = .NULL.
    lInSync       = .F.

    PROCEDURE Init(tlAutoWatch)
        THIS.oMtCallbacks = CREATEOBJECT("Collection")
        IF _SCREEN.HWnd != 0
            BINDEVENT(_SCREEN.HWnd, WM_FOXPLUS_TASKDONE, THIS, "OnMtTaskDone")
        ENDIF
        IF m.tlAutoWatch
            THIS.SetAutoWatch(.T.)
            THIS.ScanOpenForms()
        ENDIF
    ENDPROC

    PROCEDURE SetDbfAutoFlush(tnIntervalMs)
        IF m.tnIntervalMs > 0
            IF ISNULL(THIS.oFlushTimer)
                THIS.oFlushTimer = CREATEOBJECT("FoxPlusDbfFlushTimer")
            ENDIF
            THIS.oFlushTimer.Interval = m.tnIntervalMs
            THIS.oFlushTimer.Enabled  = .T.
        ELSE
            IF !ISNULL(THIS.oFlushTimer)
                THIS.oFlushTimer.Enabled = .F.
            ENDIF
        ENDIF
        RETURN .T.
    ENDPROC

    FUNCTION RegisterMtCallback(tnTaskId, toObj, tcMethod)
        LOCAL loEntry, lcKey
        lcKey = "T" + TRANSFORM(m.tnTaskId)
        loEntry = CREATEOBJECT("Empty")
        ADDPROPERTY(loEntry, "oTarget", m.toObj)
        ADDPROPERTY(loEntry, "cMethod", m.tcMethod)
        TRY
            THIS.oMtCallbacks.Remove(m.lcKey)
        CATCH
        ENDTRY
        THIS.oMtCallbacks.Add(m.loEntry, m.lcKey)
        RETURN .T.
    ENDFUNC

    PROCEDURE OnMtTaskDone(thWnd, tnMsg, twParam, tlParam)
        LOCAL lnTaskId, lcKey, lnIdx, loEntry, lcStatus, lcResult
        lnTaskId = m.twParam
        lcKey    = "T" + TRANSFORM(m.lnTaskId)
        lnIdx    = THIS.oMtCallbacks.GetKey(m.lcKey)
        IF m.lnIdx > 0
            loEntry = THIS.oMtCallbacks.Item(m.lnIdx)
            THIS.oMtCallbacks.Remove(m.lnIdx)
            IF VARTYPE(m.loEntry.oTarget) == "O" AND !ISNULL(m.loEntry.oTarget)
                lcStatus = MT_STATUS(m.lnTaskId)
                lcResult = MT_RESULT(m.lnTaskId)
                EVALUATE("m.loEntry.oTarget." + m.loEntry.cMethod + "(m.lnTaskId, m.lcStatus, m.lcResult)")
            ENDIF
        ENDIF
        RETURN 0
    ENDPROC

    PROCEDURE SetAutoWatch(tlEnable)
        IF m.tlEnable
            IF ISNULL(THIS.oTimer)
                THIS.oTimer = CREATEOBJECT("FoxPlusFormWatchTimer", THIS)
            ENDIF
            THIS.oTimer.Enabled = .T.
        ELSE
            IF !ISNULL(THIS.oTimer)
                THIS.oTimer.Enabled = .F.
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE Cleanup()
        IF !ISNULL(THIS.oTimer)
            THIS.oTimer.Enabled = .F.
            THIS.oTimer.oOwner  = .NULL.
            THIS.oTimer = .NULL.
        ENDIF
        IF !ISNULL(THIS.oFlushTimer)
            THIS.oFlushTimer.Enabled = .F.
            THIS.oFlushTimer = .NULL.
        ENDIF
        IF !ISNULL(THIS.oMtCallbacks)
            THIS.oMtCallbacks.Remove(-1)
            THIS.oMtCallbacks = .NULL.
        ENDIF
        THIS.oActiveCtrl = .NULL.
        UNBINDEVENTS(THIS)
    ENDPROC

    PROCEDURE ScanOpenForms()
        LOCAL lnI, loForm
        FOR lnI = 1 TO _SCREEN.FormCount
            loForm = _SCREEN.Forms(m.lnI)
            IF VARTYPE(m.loForm) == "O" AND !ISNULL(m.loForm) AND m.loForm.BaseClass == "Form"
                IF !PEMSTATUS(m.loForm, "_u8FormBound", 5)
                    THIS.BindForm(m.loForm)
                ENDIF
            ENDIF
        ENDFOR
    ENDPROC

    FUNCTION BindForm(toForm)
        IF VARTYPE(m.toForm) != "O" OR ISNULL(m.toForm)
            RETURN .F.
        ENDIF
        IF !PEMSTATUS(m.toForm, "_u8FormBound", 5)
            m.toForm.AddProperty("_u8FormBound", .T.)
            IF PEMSTATUS(m.toForm, "HWnd", 5) AND m.toForm.HWnd != 0
                BINDEVENT(m.toForm.HWnd, WM_FOXPLUS_NOTIFY, THIS, "OnEditNotify")
            ENDIF
            BINDEVENT(m.toForm, "Resize", THIS, "OnFormLayout", 1)
        ENDIF

        THIS.BindContainerRecursive(m.toForm)

        * If the form already has an active character TextBox/EditBox focused, attach immediately
        IF m.toForm.Visible AND TYPE("m.toForm.ActiveControl") == "O" AND !ISNULL(m.toForm.ActiveControl)
            IF INLIST(PROPER(m.toForm.ActiveControl.BaseClass), "Textbox", "Editbox")
                THIS.AttachOverlayToControl(m.toForm.ActiveControl)
            ENDIF
        ENDIF
        RETURN .T.
    ENDFUNC

    PROCEDURE BindContainerRecursive(toParent)
        LOCAL lnI, loChild, lcBase
        IF VARTYPE(m.toParent) != "O" OR ISNULL(m.toParent)
            RETURN
        ENDIF

        lcBase = PROPER(m.toParent.BaseClass)
        DO CASE
            CASE INLIST(m.lcBase, "Form", "Container", "Page")
                IF PEMSTATUS(m.toParent, "ControlCount", 5)
                    FOR lnI = 1 TO m.toParent.ControlCount
                        loChild = m.toParent.Controls(m.lnI)
                        THIS.BindContainerRecursive(m.loChild)
                    ENDFOR
                ENDIF

            CASE m.lcBase == "Pageframe"
                FOR lnI = 1 TO m.toParent.PageCount
                    THIS.BindContainerRecursive(m.toParent.Pages(m.lnI))
                ENDFOR

            CASE m.lcBase == "Grid"
                FOR lnI = 1 TO m.toParent.ColumnCount
                    THIS.BindContainerRecursive(m.toParent.Columns(m.lnI))
                ENDFOR

            CASE m.lcBase == "Column"
                FOR lnI = 1 TO m.toParent.ControlCount
                    loChild = m.toParent.Controls(m.lnI)
                    IF INLIST(PROPER(m.loChild.BaseClass), "Textbox", "Editbox")
                        THIS.BindControl(m.loChild)
                    ENDIF
                ENDFOR

            CASE INLIST(m.lcBase, "Textbox", "Editbox")
                THIS.BindControl(m.toParent)

            CASE INLIST(m.lcBase, "Image", "Commandbutton")
                THIS.AutoBindGifControl(m.toParent)
        ENDCASE
    ENDPROC

    PROCEDURE AutoBindGifControl(toCtrl)
        IF VARTYPE(m.toCtrl) != "O" OR ISNULL(m.toCtrl)
            RETURN
        ENDIF
        IF PEMSTATUS(m.toCtrl, "_nGifSlotId", 5) AND m.toCtrl._nGifSlotId > 0
            RETURN
        ENDIF
        IF PEMSTATUS(m.toCtrl, "Picture", 5) AND !EMPTY(m.toCtrl.Picture)
            LOCAL lcPic, lcInfo
            lcPic = FULLPATH(m.toCtrl.Picture)
            IF LOWER(JUSTEXT(m.lcPic)) == "gif" AND U8_FILE(m.lcPic)
                lcInfo = GIF_INFO(m.lcPic)
                IF '"animated":true' $ m.lcInfo
                    THIS.AttachGifToControl(m.toCtrl, m.lcPic, 0, 0)
                ENDIF
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE CalcGifRectForControl(toCtrl, tnPressShift, rnLeft, rnTop, rnW, rnH)
        LOCAL lcBase, lnCL, lnCT, lnCW, lnCH, lnSz, lnAlign
        lcBase = PROPER(m.toCtrl.BaseClass)
        lnCT   = OBJTOCLIENT(m.toCtrl, 1)
        lnCL   = OBJTOCLIENT(m.toCtrl, 2)
        lnCW   = OBJTOCLIENT(m.toCtrl, 3)
        lnCH   = OBJTOCLIENT(m.toCtrl, 4)

        IF m.lcBase == "Commandbutton"
            lnSz    = IIF(PEMSTATUS(m.toCtrl, "_nGifIconSize", 5) AND m.toCtrl._nGifIconSize > 0, ;
                          m.toCtrl._nGifIconSize, MAX(14, MIN(m.lnCH - 8, 24)))
            lnAlign = IIF(PEMSTATUS(m.toCtrl, "_nGifAlign", 5), m.toCtrl._nGifAlign, 0)
            DO CASE
                CASE m.lnAlign == 1 OR EMPTY(ALLTRIM(m.toCtrl.Caption))
                    rnLeft = m.lnCL + INT((m.lnCW - m.lnSz) / 2) + m.tnPressShift
                CASE m.lnAlign == 2
                    rnLeft = m.lnCL + m.lnCW - m.lnSz - 8 + m.tnPressShift
                OTHERWISE
                    rnLeft = m.lnCL + 8 + m.tnPressShift
            ENDCASE
            rnTop = m.lnCT + INT((m.lnCH - m.lnSz) / 2) + m.tnPressShift
            rnW   = m.lnSz
            rnH   = m.lnSz
        ELSE
            rnLeft = m.lnCL
            rnTop  = m.lnCT
            rnW    = m.lnCW
            rnH    = m.lnCH
        ENDIF
    ENDPROC

    FUNCTION AttachGifToControl(toCtrl, tcGifPath, tnIconSize, tnAlign)
        LOCAL loForm, lcFullGif, lcBase, lnStretch, lnL, lnT, lnW, lnH, lnSlot
        loForm = THIS.GetTopForm(m.toCtrl)
        IF ISNULL(m.loForm) OR !PEMSTATUS(m.loForm, "HWnd", 5) OR m.loForm.HWnd == 0
            RETURN 0
        ENDIF
        lcFullGif = IIF(U8_FILE(m.tcGifPath), m.tcGifPath, FULLPATH(m.tcGifPath))
        IF !U8_FILE(m.lcFullGif)
            RETURN 0
        ENDIF

        * Detach previous GIF slot on this control if re-assigning
        IF PEMSTATUS(m.toCtrl, "_nGifSlotId", 5) AND m.toCtrl._nGifSlotId > 0
            GIF_DETACH(m.toCtrl._nGifSlotId)
            m.toCtrl._nGifSlotId = 0
        ELSE
            m.toCtrl.AddProperty("_nGifSlotId",   0)
            m.toCtrl.AddProperty("_cGifPath",     "")
            m.toCtrl.AddProperty("_nGifIconSize", 0)
            m.toCtrl.AddProperty("_nGifAlign",    0)
            BINDEVENT(m.toCtrl, "Left",    THIS, "OnGifCtrlMoved",   1)
            BINDEVENT(m.toCtrl, "Top",     THIS, "OnGifCtrlMoved",   1)
            BINDEVENT(m.toCtrl, "Width",   THIS, "OnGifCtrlMoved",   1)
            BINDEVENT(m.toCtrl, "Height",  THIS, "OnGifCtrlMoved",   1)
            BINDEVENT(m.toCtrl, "Visible", THIS, "OnGifCtrlMoved",   1)
            BINDEVENT(m.toCtrl, "Destroy", THIS, "OnGifCtrlDestroy", 0)
            IF PROPER(m.toCtrl.BaseClass) == "Commandbutton"
                BINDEVENT(m.toCtrl, "MouseDown", THIS, "OnGifBtnDown", 1)
                BINDEVENT(m.toCtrl, "MouseUp",   THIS, "OnGifBtnUp",   1)
            ENDIF
        ENDIF

        m.toCtrl._cGifPath     = m.lcFullGif
        m.toCtrl._nGifIconSize = EVL(m.tnIconSize, 0)
        m.toCtrl._nGifAlign    = EVL(m.tnAlign, 0)

        lcBase = PROPER(m.toCtrl.BaseClass)
        IF m.lcBase == "Image"
            lnStretch = m.toCtrl.Stretch
            m.toCtrl.Picture   = ""
            m.toCtrl.BackStyle = 0
        ELSE
            lnStretch = 1 && Isometric inside CommandButton / Container
            IF PEMSTATUS(m.toCtrl, "Picture", 5) AND !EMPTY(m.toCtrl.Picture)
                m.toCtrl.Picture = ""
            ENDIF
            IF m.lcBase == "Commandbutton" AND m.toCtrl._nGifAlign == 0 AND ;
               !EMPTY(m.toCtrl.Caption) AND LEFT(m.toCtrl.Caption, 3) != "   "
                m.toCtrl.Caption = "     " + LTRIM(m.toCtrl.Caption)
            ENDIF
        ENDIF

        STORE 0 TO lnL, lnT, lnW, lnH
        THIS.CalcGifRectForControl(m.toCtrl, 0, @lnL, @lnT, @lnW, @lnH)
        lnSlot = GIF_ATTACH(m.loForm.HWnd, m.lcFullGif, m.lnL, m.lnT, m.lnW, m.lnH, m.lnStretch)
        m.toCtrl._nGifSlotId = m.lnSlot
        RETURN m.lnSlot
    ENDFUNC

    PROCEDURE OnGifCtrlMoved()
        LOCAL laEv[1], loCtrl, lnL, lnT, lnW, lnH
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            loCtrl = laEv[1]
            IF PEMSTATUS(m.loCtrl, "_nGifSlotId", 5) AND m.loCtrl._nGifSlotId > 0
                STORE 0 TO lnL, lnT, lnW, lnH
                THIS.CalcGifRectForControl(m.loCtrl, 0, @lnL, @lnT, @lnW, @lnH)
                GIF_MOVE(m.loCtrl._nGifSlotId, m.lnL, m.lnT, m.lnW, m.lnH, m.loCtrl.Visible)
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnGifBtnDown(tnButton, tnShift, tnX, tnY)
        LOCAL laEv[1], loCtrl, lnL, lnT, lnW, lnH
        IF m.tnButton == 1 AND AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            loCtrl = laEv[1]
            IF PEMSTATUS(m.loCtrl, "_nGifSlotId", 5) AND m.loCtrl._nGifSlotId > 0
                STORE 0 TO lnL, lnT, lnW, lnH
                THIS.CalcGifRectForControl(m.loCtrl, 1, @lnL, @lnT, @lnW, @lnH)
                GIF_MOVE(m.loCtrl._nGifSlotId, m.lnL, m.lnT, m.lnW, m.lnH, m.loCtrl.Visible)
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnGifBtnUp(tnButton, tnShift, tnX, tnY)
        LOCAL laEv[1], loCtrl, lnL, lnT, lnW, lnH
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            loCtrl = laEv[1]
            IF PEMSTATUS(m.loCtrl, "_nGifSlotId", 5) AND m.loCtrl._nGifSlotId > 0
                STORE 0 TO lnL, lnT, lnW, lnH
                THIS.CalcGifRectForControl(m.loCtrl, 0, @lnL, @lnT, @lnW, @lnH)
                GIF_MOVE(m.loCtrl._nGifSlotId, m.lnL, m.lnT, m.lnW, m.lnH, m.loCtrl.Visible)
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnGifCtrlDestroy()
        LOCAL laEv[1], loCtrl
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            loCtrl = laEv[1]
            IF PEMSTATUS(m.loCtrl, "_nGifSlotId", 5) AND m.loCtrl._nGifSlotId > 0
                GIF_DETACH(m.loCtrl._nGifSlotId)
                m.loCtrl._nGifSlotId = 0
            ENDIF
        ENDIF
    ENDPROC

    FUNCTION BindControl(toCtrl)
        IF VARTYPE(m.toCtrl) != "O" OR ISNULL(m.toCtrl)
            RETURN .F.
        ENDIF
        IF PEMSTATUS(m.toCtrl, "u8Disable", 5) AND m.toCtrl.u8Disable
            RETURN .F.
        ENDIF
        IF PEMSTATUS(m.toCtrl, "_u8Bound", 5) AND m.toCtrl._u8Bound
            RETURN .T.
        ENDIF

        m.toCtrl.AddProperty("_u8Bound", .T.)
        BINDEVENT(m.toCtrl, "GotFocus",           THIS, "OnCtrlGotFocus",  1)
        BINDEVENT(m.toCtrl, "LostFocus",          THIS, "OnCtrlLostFocus", 0)
        BINDEVENT(m.toCtrl, "Click",              THIS, "OnCtrlClick",     1)
        BINDEVENT(m.toCtrl, "ProgrammaticChange", THIS, "OnCtrlProgChange", 1)
        BINDEVENT(m.toCtrl, "Refresh",            THIS, "OnCtrlRefresh",   1)
        RETURN .T.
    ENDFUNC

    FUNCTION GetTopForm(toCtrl)
        LOCAL loCur
        loCur = m.toCtrl
        DO WHILE VARTYPE(m.loCur) == "O" AND !ISNULL(m.loCur)
            IF PROPER(m.loCur.BaseClass) == "Form"
                RETURN m.loCur
            ENDIF
            IF PEMSTATUS(m.loCur, "Parent", 5)
                loCur = m.loCur.Parent
            ELSE
                EXIT
            ENDIF
        ENDDO
        RETURN .NULL.
    ENDFUNC

    FUNCTION GetControlMaxBytes(toCtrl)
        LOCAL lcCS, lcType, lnDot, lcAlias, lcField, lnMax
        lnMax = 0
        IF PEMSTATUS(m.toCtrl, "ControlSource", 5) AND !EMPTY(m.toCtrl.ControlSource)
            lcCS = ALLTRIM(m.toCtrl.ControlSource)
            lcType = TYPE(m.lcCS)
            IF m.lcType == "C"
                lnDot = AT(".", m.lcCS)
                IF m.lnDot > 0
                    lcAlias = LEFT(m.lcCS, m.lnDot - 1)
                    lcField = SUBSTR(m.lcCS, m.lnDot + 1)
                    IF USED(m.lcAlias)
                        * Memo fields have FSIZE() == 4 in standard DBF header; only cap C(n)/V(n)
                        LOCAL laFlds[1], lnRow, lnFCount
                        lnFCount = AFIELDS(laFlds, m.lcAlias)
                        lnRow = ASCAN(laFlds, UPPER(m.lcField), -1, -1, 1, 15)
                        IF m.lnRow > 0
                            IF INLIST(laFlds[m.lnRow, 2], "C", "V", "Q")
                                lnMax = laFlds[m.lnRow, 3]
                            ENDIF
                        ENDIF
                    ENDIF
                ENDIF
            ENDIF
        ENDIF
        RETURN m.lnMax
    ENDFUNC

    PROCEDURE SyncControlSource(toCtrl, tcNewUtf8)
        IF VARTYPE(m.toCtrl) != "O" OR ISNULL(m.toCtrl)
            RETURN
        ENDIF
        IF PEMSTATUS(m.toCtrl, "ReadOnly", 5) AND m.toCtrl.ReadOnly
            RETURN
        ENDIF

        LOCAL lcCS, lnDot, lcAlias, lcField, lcVal, lnMaxBytes
        IF PCOUNT() >= 2 AND VARTYPE(m.tcNewUtf8) == "C"
            lcVal = m.tcNewUtf8
        ELSE
            IF U8_EDITACTIVE() != 0
                lcVal = U8_EDITGETTEXT(U8_EDITACTIVE())
            ELSE
                IF VARTYPE(m.toCtrl.Value) != "C"
                    RETURN
                ENDIF
                lcVal = m.toCtrl.Value
            ENDIF
        ENDIF

        lnMaxBytes = THIS.GetControlMaxBytes(m.toCtrl)
        IF m.lnMaxBytes > 0 AND LEN(m.lcVal) > m.lnMaxBytes
            lcVal = U8_TRUNCBYTES(m.lcVal, m.lnMaxBytes)
        ENDIF

        * 1. Write to underlying ControlSource (table/cursor/variable) FIRST
        IF PEMSTATUS(m.toCtrl, "ControlSource", 5) AND !EMPTY(m.toCtrl.ControlSource)
            lcCS = ALLTRIM(m.toCtrl.ControlSource)
            lnDot = AT(".", m.lcCS)
            TRY
                IF m.lnDot > 0
                    lcAlias = LEFT(m.lcCS, m.lnDot - 1)
                    lcField = SUBSTR(m.lcCS, m.lnDot + 1)
                    IF USED(m.lcAlias) AND !ISREADONLY(m.lcAlias) AND !EOF(m.lcAlias)
                        REPLACE (m.lcField) WITH m.lcVal IN (m.lcAlias)
                    ENDIF
                ELSE
                    STORE m.lcVal TO (m.lcCS)
                ENDIF
            CATCH
            ENDTRY
        ENDIF

        * 2. Update the VFP Control's .Value display buffer
        TRY
            m.toCtrl.Value = m.lcVal
        CATCH
        ENDTRY
    ENDPROC

    PROCEDURE AttachOverlayToControl(toCtrl)
        IF VARTYPE(m.toCtrl) != "O" OR ISNULL(m.toCtrl)
            RETURN
        ENDIF
        * Only enhance Character/Memo controls — leave Date, Numeric, Currency, Logical untouched!
        IF VARTYPE(m.toCtrl.Value) != "C"
            IF U8_EDITACTIVE() != 0
                IF !ISNULL(THIS.oActiveCtrl)
                    THIS.SyncControlSource(THIS.oActiveCtrl, U8_EDITGETTEXT(U8_EDITACTIVE()))
                ENDIF
                U8_EDITHIDE()
                THIS.oActiveCtrl = .NULL.
            ENDIF
            RETURN
        ENDIF
        IF !m.toCtrl.Enabled
            RETURN
        ENDIF
        * Grid column TextBoxes: skip overlay if inside a Grid cell whose coordinates aren't directly mapped,
        * unless standalone or valid client rect
        LOCAL loForm, lnTop, lnLeft, lnWidth, lnHeight, lnBorder, lnMaxBytes, lnFlags
        loForm = THIS.GetTopForm(m.toCtrl)
        IF ISNULL(m.loForm) OR !PEMSTATUS(m.loForm, "HWnd", 5) OR m.loForm.HWnd == 0
            RETURN
        ENDIF

        IF PROPER(m.toCtrl.Parent.BaseClass) == "Column"
            * Grid active cell coordinates: OBJTOCLIENT on Column TextBox in VFP 9
            lnTop    = OBJTOCLIENT(m.toCtrl, 1)
            lnLeft   = OBJTOCLIENT(m.toCtrl, 2)
            lnWidth  = OBJTOCLIENT(m.toCtrl, 3)
            lnHeight = OBJTOCLIENT(m.toCtrl, 4)
            IF m.lnWidth <= 4 OR m.lnHeight <= 4
                RETURN
            ENDIF
            lnBorder = 0
        ELSE
            IF !m.toCtrl.Visible
                RETURN
            ENDIF
            lnTop    = OBJTOCLIENT(m.toCtrl, 1)
            lnLeft   = OBJTOCLIENT(m.toCtrl, 2)
            lnWidth  = OBJTOCLIENT(m.toCtrl, 3)
            lnHeight = OBJTOCLIENT(m.toCtrl, 4)
            lnBorder = IIF(PEMSTATUS(m.toCtrl, "BorderStyle", 5) AND m.toCtrl.BorderStyle == 0, 0, 2)
        ENDIF

        lnMaxBytes = THIS.GetControlMaxBytes(m.toCtrl)
        lnFlags    = IIF(PEMSTATUS(m.toCtrl, "SelectOnEntry", 5) AND m.toCtrl.SelectOnEntry, 1, 0)

        LOCAL lcInitVal
        IF PEMSTATUS(m.toCtrl, "ControlSource", 5) AND !EMPTY(m.toCtrl.ControlSource) AND TYPE(m.toCtrl.ControlSource) == "C"
            lcInitVal = EVALUATE(m.toCtrl.ControlSource)
        ELSE
            lcInitVal = m.toCtrl.Value
        ENDIF

        THIS.oActiveCtrl = m.toCtrl
        U8_EDITATTACH( ;
            m.loForm.HWnd, ;
            m.toCtrl, ;
            m.lnLeft   + m.lnBorder, ;
            m.lnTop    + m.lnBorder, ;
            m.lnWidth  - (m.lnBorder * 2), ;
            m.lnHeight - (m.lnBorder * 2), ;
            m.lnMaxBytes, ;
            m.lnFlags, ;
            m.lcInitVal)
    ENDPROC

    PROCEDURE OnCtrlGotFocus()
        LOCAL laEv[1]
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            THIS.AttachOverlayToControl(laEv[1])
        ENDIF
    ENDPROC

    PROCEDURE OnCtrlClick()
        LOCAL laEv[1]
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            IF U8_EDITACTIVE() == 0
                THIS.AttachOverlayToControl(laEv[1])
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnCtrlLostFocus()
        LOCAL laEv[1], lcLiveVal
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            IF !ISNULL(THIS.oActiveCtrl) AND COMPOBJ(laEv[1], THIS.oActiveCtrl) AND U8_EDITACTIVE() != 0
                THIS.lInSync = .T.
                TRY
                    lcLiveVal = U8_EDITGETTEXT(U8_EDITACTIVE())
                    THIS.SyncControlSource(laEv[1], m.lcLiveVal)
                    U8_EDITHIDE()
                    THIS.oActiveCtrl = .NULL.
                FINALLY
                    THIS.lInSync = .F.
                ENDTRY
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnCtrlProgChange()
        IF THIS.lInSync
            RETURN
        ENDIF
        LOCAL laEv[1]
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            IF !ISNULL(THIS.oActiveCtrl) AND COMPOBJ(laEv[1], THIS.oActiveCtrl) AND U8_EDITACTIVE() != 0
                U8_EDITSETTEXT(RTRIM(laEv[1].Value))
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnCtrlRefresh()
        IF THIS.lInSync
            RETURN
        ENDIF
        LOCAL laEv[1]
        IF AEVENTS(laEv, 0) > 0 AND VARTYPE(laEv[1]) == "O"
            IF !ISNULL(THIS.oActiveCtrl) AND COMPOBJ(laEv[1], THIS.oActiveCtrl) AND U8_EDITACTIVE() != 0
                U8_EDITSETTEXT(RTRIM(laEv[1].Value))
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE OnFormLayout()
        IF !ISNULL(THIS.oActiveCtrl) AND U8_EDITACTIVE() != 0
            LOCAL lnBorder, lnLeft, lnTop, lnW, lnH
            lnBorder = IIF(PEMSTATUS(THIS.oActiveCtrl, "BorderStyle", 5) AND THIS.oActiveCtrl.BorderStyle == 0, 0, 2)
            lnTop  = OBJTOCLIENT(THIS.oActiveCtrl, 1) + m.lnBorder
            lnLeft = OBJTOCLIENT(THIS.oActiveCtrl, 2) + m.lnBorder
            lnW    = OBJTOCLIENT(THIS.oActiveCtrl, 3) - (m.lnBorder * 2)
            lnH    = OBJTOCLIENT(THIS.oActiveCtrl, 4) - (m.lnBorder * 2)
            U8_EDITMOVE(U8_EDITACTIVE(), m.lnLeft, m.lnTop, m.lnW, m.lnH)
        ENDIF
    ENDPROC

    PROCEDURE OnEditNotify(thWnd, tnMsg, twParam, tlParam)
        IF THIS.lInSync OR ISNULL(THIS.oActiveCtrl)
            RETURN 0
        ENDIF
        THIS.lInSync = .T.
        TRY
            THIS.SyncControlSource(THIS.oActiveCtrl)
            IF m.twParam == 1 AND PEMSTATUS(THIS.oActiveCtrl, "InteractiveChange", 5)
                THIS.oActiveCtrl.InteractiveChange()
            ENDIF
        CATCH
        FINALLY
            THIS.lInSync = .F.
        ENDTRY
        RETURN 0
    ENDPROC
ENDDEFINE


DEFINE CLASS FoxPlusFormWatchTimer AS Timer
    Interval = 150
    Enabled  = .T.
    oOwner   = .NULL.

    PROCEDURE Init(toOwner)
        THIS.oOwner = m.toOwner
    ENDPROC

    PROCEDURE Timer()
        IF VARTYPE(THIS.oOwner) == "O" AND !ISNULL(THIS.oOwner)
            THIS.oOwner.ScanOpenForms()
        ENDIF
    ENDPROC
ENDDEFINE


* ============================================================================
* Explicit Drop-In Control Subclasses (Optional for New Forms / VCX)
* ============================================================================
DEFINE CLASS UnicodeTextBox AS TextBox
    FontName = "Segoe UI"
    FontSize = 10
    Height   = 26
    Value    = ""

    PROCEDURE Init()
        FoxPlus_BindControl(THIS)
    ENDPROC

    FUNCTION GetUtf16()
        RETURN U8_TOUTF16(RTRIM(THIS.Value))
    ENDFUNC

    PROCEDURE SetUtf16(tcUtf16)
        THIS.Value = U8_FROMUTF16(m.tcUtf16)
    ENDPROC
ENDDEFINE


DEFINE CLASS UnicodeEditBox AS EditBox
    FontName = "Segoe UI"
    FontSize = 10
    Value    = ""

    PROCEDURE Init()
        FoxPlus_BindControl(THIS)
    ENDPROC

    FUNCTION GetUtf16()
        RETURN U8_TOUTF16(THIS.Value)
    ENDFUNC

    PROCEDURE SetUtf16(tcUtf16)
        THIS.Value = U8_FROMUTF16(m.tcUtf16)
    ENDPROC
ENDDEFINE


DEFINE CLASS UnicodeLabel AS Label
    FontName = "Segoe UI"
    FontSize = 10
    AutoSize = .T.
ENDDEFINE


DEFINE CLASS FoxPlusDbfFlushTimer AS Timer
    Interval = 3000
    Enabled  = .T.

    PROCEDURE Timer()
        TRY
            FLUSH
            DBF_FLUSHALL()
        CATCH
        ENDTRY
    ENDPROC
ENDDEFINE


DEFINE CLASS UnicodeReportListener AS ReportListener
    QuietMode = .T.
ENDDEFINE


DEFINE CLASS FoxPlusSilentPreview AS Custom
    PROCEDURE SetReport(toRef)
    ENDPROC
    PROCEDURE Show(tnStyle)
    ENDPROC
ENDDEFINE


DEFINE CLASS AnimatedImage AS Image
    BackStyle = 0
    Stretch   = 1
    cGifFile  = ""

    PROCEDURE Init()
        IF !EMPTY(THIS.cGifFile)
            FoxPlus_SetAnimGif(THIS, THIS.cGifFile)
        ELSE
            IF !EMPTY(THIS.Picture)
                FoxPlus_SetAnimGif(THIS, THIS.Picture)
            ENDIF
        ENDIF
    ENDPROC
ENDDEFINE


DEFINE CLASS AnimatedButton AS CommandButton
    FontName = "Segoe UI"
    FontSize = 9
    cGifFile = ""

    PROCEDURE Init()
        IF !EMPTY(THIS.cGifFile)
            FoxPlus_SetAnimGif(THIS, THIS.cGifFile, 0, 0)
        ELSE
            IF !EMPTY(THIS.Picture)
                FoxPlus_SetAnimGif(THIS, THIS.Picture, 0, 0)
            ENDIF
        ENDIF
    ENDPROC
ENDDEFINE


* ============================================================================
* Class: FoxPlusParamBag — Unlimited Named/Indexed Arguments (>26 LPARAMETERS)
* ============================================================================
DEFINE CLASS FoxPlusParamBag AS Custom
    oItems = .NULL.

    PROCEDURE Init()
        THIS.oItems = CREATEOBJECT("Collection")
    ENDPROC

    FUNCTION Set(tcName, tvValue)
        LOCAL lcKey
        lcKey = UPPER(ALLTRIM(m.tcName))
        TRY
            THIS.oItems.Remove(m.lcKey)
        CATCH
        ENDTRY
        THIS.oItems.Add(m.tvValue, m.lcKey)
        RETURN THIS
    ENDFUNC

    FUNCTION Get(tcName, tvDefault)
        LOCAL lcKey, lnIdx
        lcKey = UPPER(ALLTRIM(m.tcName))
        lnIdx = THIS.oItems.GetKey(m.lcKey)
        IF m.lnIdx > 0
            RETURN THIS.oItems.Item(m.lnIdx)
        ENDIF
        RETURN m.tvDefault
    ENDFUNC

    FUNCTION Count()
        RETURN THIS.oItems.Count
    ENDFUNC
ENDDEFINE


* ============================================================================
* Class: WideColumnGrid — Dynamic Column-Windowed Grid (>255 Columns Support!)
* ============================================================================
* Binds to any SQLX query/table with 300, 500, or 2,000+ columns and pages
* horizontally in windows of up to 200 columns inside a standard VFP 9 Grid!
DEFINE CLASS WideColumnGrid AS Container
    Width        = 700
    Height       = 300
    BackStyle    = 0
    BorderWidth  = 0
    nSqlXHandle  = 0
    cSqlQuery    = ""
    cCursorAlias = ""
    nTotalCols   = 0
    nStartCol    = 1
    nWindowSize  = 100

    ADD OBJECT cmdPrevCols AS CommandButton WITH ;
        Left = 0, Top = 0, Width = 110, Height = 28, ;
        FontName = "Segoe UI", FontSize = 9, Caption = "< Prev Columns"

    ADD OBJECT lblColRange AS Label WITH ;
        Left = 120, Top = 5, AutoSize = .T., BackStyle = 0, ;
        FontName = "Segoe UI", FontSize = 9, FontBold = .T., Caption = "Columns: 0 - 0"

    ADD OBJECT cmdNextCols AS CommandButton WITH ;
        Left = 320, Top = 0, Width = 110, Height = 28, ;
        FontName = "Segoe UI", FontSize = 9, Caption = "Next Columns >"

    ADD OBJECT grdView AS Grid WITH ;
        Left = 0, Top = 32, Width = 700, Height = 268, ;
        FontName = "Segoe UI", FontSize = 9, DeleteMark = .F.

    PROCEDURE Init()
        THIS.cCursorAlias = "_wgrid_" + SYS(2015)
        THIS.LayoutChildren()
    ENDPROC

    PROCEDURE Resize()
        THIS.LayoutChildren()
    ENDPROC

    PROCEDURE LayoutChildren()
        THIS.grdView.Width  = MAX(50, THIS.Width)
        THIS.grdView.Height = MAX(50, THIS.Height - 32)
        THIS.cmdNextCols.Left = MAX(240, THIS.Width - 110)
    ENDPROC

    FUNCTION BindSqlX(tnDbHandle, tcSqlQuery, tnWindowSize)
        THIS.nSqlXHandle  = m.tnDbHandle
        THIS.cSqlQuery    = m.tcSqlQuery
        THIS.nWindowSize  = MIN(250, MAX(1, EVL(m.tnWindowSize, 100)))
        THIS.nTotalCols   = SQLX_COLCOUNT(m.tnDbHandle, m.tcSqlQuery)
        THIS.nStartCol    = 1
        RETURN THIS.LoadColumnWindow(1)
    ENDFUNC

    FUNCTION LoadColumnWindow(tnStartCol)
        IF THIS.nSqlXHandle <= 0 OR EMPTY(THIS.cSqlQuery) OR THIS.nTotalCols <= 0
            RETURN 0
        ENDIF
        THIS.nStartCol = MAX(1, MIN(m.tnStartCol, THIS.nTotalCols))
        THIS.grdView.RecordSource = ""
        LOCAL lnRows, lnEndCol
        lnRows   = SQLX_TOCURSOR(THIS.nSqlXHandle, THIS.cSqlQuery, THIS.cCursorAlias, THIS.nStartCol, THIS.nWindowSize)
        lnEndCol = MIN(THIS.nTotalCols, THIS.nStartCol + THIS.nWindowSize - 1)
        THIS.grdView.RecordSource = THIS.cCursorAlias
        THIS.lblColRange.Caption  = "Columns " + TRANSFORM(THIS.nStartCol) + " - " + ;
                                    TRANSFORM(m.lnEndCol) + " of " + TRANSFORM(THIS.nTotalCols)
        RETURN m.lnRows
    ENDFUNC

    FUNCTION NextColumnPage()
        IF THIS.nStartCol + THIS.nWindowSize <= THIS.nTotalCols
            RETURN THIS.LoadColumnWindow(THIS.nStartCol + THIS.nWindowSize)
        ENDIF
        RETURN 0
    ENDFUNC

    FUNCTION PrevColumnPage()
        IF THIS.nStartCol > 1
            RETURN THIS.LoadColumnWindow(MAX(1, THIS.nStartCol - THIS.nWindowSize))
        ENDIF
        RETURN 0
    ENDFUNC

    PROCEDURE cmdNextCols.Click()
        THIS.Parent.NextColumnPage()
    ENDPROC

    PROCEDURE cmdPrevCols.Click()
        THIS.Parent.PrevColumnPage()
    ENDPROC

    PROCEDURE Destroy()
        THIS.grdView.RecordSource = ""
        IF !EMPTY(THIS.cCursorAlias) AND USED(THIS.cCursorAlias)
            USE IN (THIS.cCursorAlias)
        ENDIF
    ENDPROC
ENDDEFINE


* ============================================================================
* FoxPlusBigDbf — Auto-Sharded Unlimited Multi-Volume .DBF Engine (>2 GB / Billions of Rows!)
* ============================================================================
* Standard 32-bit VFP .DBF headers & .CDX/.FPT pointers use 32-bit offsets, so a
* single .DBF file cannot safely exceed 2 GB without 32-bit wrap-around corruption.
* `FoxPlusBigDbf` solves this for native .DBF workflows by automatically rolling
* over at a safe 1.80 GB boundary (`name_0001.dbf`, `name_0002.dbf`, ...) with
* `DBF_FLUSHALL()` write-through protection — scaling cleanly to billions of rows
* with ZERO corruption! (Or use `SQLX_*` for a single-file 281 TB ACID WAL database.)
* ============================================================================
FUNCTION FoxPlus_OpenBigDbf(tcFolder, tcBaseName, tcFieldsSpec, tnMaxPartBytes)
    RETURN CREATEOBJECT("FoxPlusBigDbf", m.tcFolder, m.tcBaseName, m.tcFieldsSpec, m.tnMaxPartBytes)
ENDFUNC

DEFINE CLASS FoxPlusBigDbf AS Custom
    cFolder       = ""
    cBaseName     = ""
    cFieldsSpec   = ""
    nMaxPartBytes = 1932735283  && Safe 1.80 GB per .DBF volume (well below 2 GB signed 32-bit wall!)
    nPartCount    = 0
    nActivePart   = 0
    cActiveAlias  = ""
    nRecordLen    = 0

    PROCEDURE Init(tcFolder, tcBaseName, tcFieldsSpec, tnMaxPartBytes)
        THIS.cFolder       = ADDBS(FULLPATH(m.tcFolder))
        THIS.cBaseName     = ALLTRIM(m.tcBaseName)
        THIS.cFieldsSpec   = ALLTRIM(EVL(m.tcFieldsSpec, ""))
        THIS.nMaxPartBytes = EVL(m.tnMaxPartBytes, 1932735283)
        IF !DIRECTORY(THIS.cFolder)
            MD (THIS.cFolder)
        ENDIF
        THIS.DiscoverOrCreateParts()
    ENDPROC

    FUNCTION GetPartPath(tnPartNo)
        RETURN THIS.cFolder + THIS.cBaseName + "_" + PADL(TRANSFORM(m.tnPartNo), 4, "0") + ".dbf"
    ENDFUNC

    PROCEDURE DiscoverOrCreateParts()
        LOCAL lnP
        THIS.nPartCount = 0
        FOR lnP = 1 TO 9999
            IF FILE(THIS.GetPartPath(m.lnP))
                THIS.nPartCount = m.lnP
            ELSE
                EXIT
            ENDIF
        ENDFOR
        IF THIS.nPartCount == 0 AND !EMPTY(THIS.cFieldsSpec)
            THIS.CreateNextPart()
        ELSE
            IF THIS.nPartCount > 0
                THIS.ActivatePart(THIS.nPartCount)
            ENDIF
        ENDIF
    ENDPROC

    FUNCTION CreateNextPart()
        LOCAL lnNext, lcPath, lcAlias, lcCreateCmd
        lnNext  = THIS.nPartCount + 1
        lcPath  = THIS.GetPartPath(m.lnNext)
        lcAlias = "_bdbf_" + SYS(2015)
        IF !EMPTY(THIS.cActiveAlias) AND USED(THIS.cActiveAlias)
            USE IN (THIS.cActiveAlias)
        ENDIF
        lcCreateCmd = 'CREATE TABLE "' + m.lcPath + '" FREE (' + THIS.cFieldsSpec + ')'
        &lcCreateCmd
        USE IN (JUSTSTEM(m.lcPath))
        USE (m.lcPath) IN 0 SHARED ALIAS (m.lcAlias)
        THIS.nPartCount   = m.lnNext
        THIS.nActivePart  = m.lnNext
        THIS.cActiveAlias = m.lcAlias
        THIS.nRecordLen   = RECSIZE(m.lcAlias)
        RETURN m.lcAlias
    ENDFUNC

    FUNCTION ActivatePart(tnPartNo)
        IF m.tnPartNo == THIS.nActivePart AND !EMPTY(THIS.cActiveAlias) AND USED(THIS.cActiveAlias)
            RETURN THIS.cActiveAlias
        ENDIF
        IF !EMPTY(THIS.cActiveAlias) AND USED(THIS.cActiveAlias)
            USE IN (THIS.cActiveAlias)
        ENDIF
        LOCAL lcPath, lcAlias
        lcPath  = THIS.GetPartPath(m.tnPartNo)
        lcAlias = "_bdbf_" + SYS(2015)
        USE (m.lcPath) IN 0 SHARED ALIAS (m.lcAlias)
        THIS.nActivePart  = m.tnPartNo
        THIS.cActiveAlias = m.lcAlias
        THIS.nRecordLen   = RECSIZE(m.lcAlias)
        RETURN m.lcAlias
    ENDFUNC

    * Appends a blank record, automatically rolling over to a new .DBF volume before reaching 1.80 GB!
    FUNCTION AppendBlank()
        THIS.ActivatePart(THIS.nPartCount)
        LOCAL lnEstBytes
        lnEstBytes = HEADER(THIS.cActiveAlias) + ((RECCOUNT(THIS.cActiveAlias) + 1) * THIS.nRecordLen)
        IF m.lnEstBytes >= THIS.nMaxPartBytes
            DBF_FLUSHALL()
            THIS.CreateNextPart()
        ENDIF
        APPEND BLANK IN (THIS.cActiveAlias)
        RETURN THIS.cActiveAlias
    ENDFUNC

    * Returns exact 64-bit total record count across all .DBF volumes!
    FUNCTION TotalRecords64()
        LOCAL lnTotal, lnP, lcPath, lh, lcHdr
        lnTotal = 0.0
        DBF_FLUSHALL()
        FOR lnP = 1 TO THIS.nPartCount
            IF m.lnP == THIS.nActivePart AND USED(THIS.cActiveAlias)
                lnTotal = m.lnTotal + RECCOUNT(THIS.cActiveAlias)
            ELSE
                lcPath = THIS.GetPartPath(m.lnP)
                lh     = LF_OPEN(m.lcPath, 0)
                IF m.lh > 0
                    lcHdr   = LF_READ(m.lh, 12)
                    lnTotal = m.lnTotal + CTOBIN(SUBSTR(m.lcHdr, 5, 4), "4RS")
                    LF_CLOSE(m.lh)
                ENDIF
            ENDIF
        ENDFOR
        RETURN m.lnTotal
    ENDFUNC

    PROCEDURE Close()
        DBF_FLUSHALL()
        IF !EMPTY(THIS.cActiveAlias) AND USED(THIS.cActiveAlias)
            USE IN (THIS.cActiveAlias)
        ENDIF
        THIS.cActiveAlias = ""
        THIS.nActivePart  = 0
    ENDPROC

    PROCEDURE Destroy()
        THIS.Close()
    ENDPROC
ENDDEFINE
