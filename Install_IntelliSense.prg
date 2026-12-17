* ============================================================================
* Install_IntelliSense.prg
* Registers all FoxPlus.fll (x86 + x64 companion) functions, FoxPlus.prg
* helpers, SET commands, and category dropdown menus into VFP 9 FoxCode.dbf.
*
* Usage:
*   DO Install_IntelliSense.prg                   && Install / refresh
*   DO Install_IntelliSense.prg WITH .T.          && Uninstall all FoxPlus entries
*   DO Install_IntelliSense.prg WITH .F., lcPath  && Target a specific FoxCode.dbf
* ============================================================================
LPARAMETERS tlUninstall, tcFoxCodePath

LOCAL lcFcPath, lcAppDataFc, lcDir, lcBakDbf, lcBakFpt, lcSrcFpt, lnBakOk
LOCAL lnOldArea, lcOldDeleted, llExcl, lcScript

IF VARTYPE(m.tcFoxCodePath) == "C" AND !EMPTY(m.tcFoxCodePath)
    lcFcPath = ALLTRIM(m.tcFoxCodePath)
ELSE
    lcAppDataFc = ADDBS(GETENV("APPDATA")) + "Microsoft\Visual FoxPro 9\FoxCode.dbf"
    IF TYPE("_FOXCODE") == "C" AND !EMPTY(_FOXCODE) AND FILE(_FOXCODE) AND ;
       UPPER(ADDBS(JUSTPATH(ALLTRIM(_FOXCODE)))) != UPPER(ADDBS(HOME()))
        lcFcPath = ALLTRIM(_FOXCODE)
    ELSE
        IF FILE(m.lcAppDataFc)
            lcFcPath = m.lcAppDataFc
        ELSE
            IF TYPE("_FOXCODE") == "C" AND !EMPTY(_FOXCODE) AND FILE(_FOXCODE)
                lcFcPath = ALLTRIM(_FOXCODE)
            ELSE
                lcFcPath = HOME() + "FoxCode.dbf"
            ENDIF
        ENDIF
    ENDIF
ENDIF

IF !FILE(m.lcFcPath)
    MESSAGEBOX("FoxCode.dbf not found at:" + CHR(13) + m.lcFcPath, 16, "FoxPlus IntelliSense")
    RETURN .F.
ENDIF

lcDir = ADDBS(JUSTPATH(FULLPATH(m.lcFcPath)))

IF !m.tlUninstall
    lcBakDbf = m.lcDir + "foxcode_backup_foxplus.dbf"
    IF !FILE(m.lcBakDbf)
        lnBakOk = 0
        TRY
            DECLARE INTEGER CopyFile IN kernel32 AS _foxp_IsCopyFile STRING lpExistingFileName, STRING lpNewFileName, INTEGER bFailIfExists
            lnBakOk = _foxp_IsCopyFile(m.lcFcPath, m.lcBakDbf, 0)
        CATCH
            lnBakOk = 0
        ENDTRY
        IF m.lnBakOk == 0
            TRY
                COPY FILE (m.lcFcPath) TO (m.lcBakDbf)
            CATCH
            ENDTRY
        ENDIF
        lcSrcFpt = FORCEEXT(m.lcFcPath, "fpt")
        lcBakFpt = FORCEEXT(m.lcBakDbf, "fpt")
        IF FILE(m.lcSrcFpt) AND !FILE(m.lcBakFpt)
            lnBakOk = 0
            TRY
                lnBakOk = _foxp_IsCopyFile(m.lcSrcFpt, m.lcBakFpt, 0)
            CATCH
                lnBakOk = 0
            ENDTRY
            IF m.lnBakOk == 0
                TRY
                    COPY FILE (m.lcSrcFpt) TO (m.lcBakFpt)
                CATCH
                ENDTRY
            ENDIF
        ENDIF
    ENDIF
ENDIF

lnOldArea    = SELECT()
lcOldDeleted = SET("DELETED")
SET DELETED ON

USE IN SELECT("__foxp_fc")
llExcl = .F.
TRY
    USE (m.lcFcPath) IN 0 ALIAS __foxp_fc EXCLUSIVE
    llExcl = .T.
CATCH
    TRY
        USE (m.lcFcPath) IN 0 ALIAS __foxp_fc SHARED AGAIN
    CATCH
    ENDTRY
ENDTRY

IF !USED("__foxp_fc")
    SET DELETED &lcOldDeleted
    SELECT (m.lnOldArea)
    MESSAGEBOX("Unable to open FoxCode.dbf (close exclusive locks and retry):" + CHR(13) + m.lcFcPath, 16, "FoxPlus IntelliSense")
    RETURN .F.
ENDIF

SELECT __foxp_fc
SET DELETED OFF
REPLACE ALL TYPE WITH "", ABBREV WITH "", EXPANDED WITH "", TIP WITH "", DATA WITH "", USER WITH "" ;
    FOR INLIST(ALLTRIM(UPPER(USER)), "FOXPLUS", "VFP9PLUS") OR ;
        ALLTRIM(UPPER(ABBREV)) == "VFP9PMENU" OR ;
        "VFP9PLUS" $ UPPER(TIP) OR "VFP9PLUS" $ UPPER(DATA)
DELETE ALL FOR EMPTY(TYPE) AND EMPTY(ABBREV) AND EMPTY(USER)
SET DELETED ON
IF m.llExcl
    TRY
        PACK
    CATCH
    ENDTRY
ENDIF

IF m.tlUninstall
    USE IN SELECT("__foxp_fc")
    SET DELETED &lcOldDeleted
    SELECT (m.lnOldArea)
    RETURN .T.
ENDIF

* ----------------------------------------------------------------------------
* 1. Native SET commands (TYPE = "C")
* ----------------------------------------------------------------------------
= AddFcCmd("Set Unicode",    "SET UNICODE ON | OFF  (FoxPlus default UTF-8 UI: ON)")
= AddFcCmd("Set LargeDbf",   "SET LARGEDBF ON | OFF  (FoxPlus native 4 GB .DBF/.FPT/.CDX: ON)")
= AddFcCmd("Set Protection", "SET PROTECTION ON | OFF  (FoxPlus IAT lock and auto-seal BUILD EXE, default: OFF)")
= AddFcCmd("UseX",           "USEX <cDbf> [IN 0] [ALIAS <cAlias>] [PAGE <n>] [RANGE <nStart>] | USEX IN <alias/SELECT()>")
= AddFcCmd("CloseX",         "CLOSEX [ALL | IN <alias/SELECT()>]  (Closes >4 GB .DBF session(s))")
= AddFcCmd("GoToX",          "GOTOX <nRec64 | TOP | BOTTOM> [IN <cAlias>]")
= AddFcCmd("GoX",            "GOX <nRec64 | TOP | BOTTOM> [IN <cAlias>]")
= AddFcCmd("GoTopX",         "GOTOPX [IN <cAlias>]")
= AddFcCmd("GoBottomX",      "GOBOTTOMX [IN <cAlias>]")
= AddFcCmd("SkipX",          "SKIPX [nSteps] [IN <cAlias>]")
= AddFcCmd("AppendX",        "APPENDX [BLANK] [IN <cAlias>]")
= AddFcCmd("ScanX",          "SCANX [IN <cAlias>]  ...  ENDSCANX  (Auto-pages >4 GB .DBF)")
= AddFcCmd("EndScanX",       "ENDSCANX  (Closes SCANX auto-paging loop)")
= AddFcCmd("CommitX",        "COMMITX [IN <cAlias>]  (Writes current cursor row to 64-bit .DBF offset)")
= AddFcCmd("SaveX",          "SAVEX [IN <cAlias>]  (Writes current cursor row to 64-bit .DBF offset)")
= AddFcCmd("DeleteX",        "DELETEX [IN <cAlias>]  (Marks current row deleted in >4 GB .DBF)")
= AddFcCmd("RecallX",        "RECALLX [IN <cAlias>]  (Restores current row in >4 GB .DBF)")
= AddFcCmd("BrowseX",        "BROWSEX [IN <cAlias>] [TITLE <cTitle>] [NOEDIT|NOMODIFY] [NOWAIT]  (Virtual 64-bit Browse with Status Bar)")

* ----------------------------------------------------------------------------
* 2. Shared IntelliSense Category Dropdown Script (TYPE = "S")
* ----------------------------------------------------------------------------
TEXT TO m.lcScript NOSHOW
LPARAMETERS oFoxcode
LOCAL lcKey, lcFc, lnOldSel, lcOldDel, lnCap, lnCnt, lcExp, lcTip, lcExpU, llMatch

lcKey = UPPER(ALLTRIM(m.oFoxcode.Abbrev))
IF EMPTY(m.lcKey)
    RETURN ""
ENDIF

lcFc = ""
IF TYPE("_FOXCODE") == "C" AND !EMPTY(_FOXCODE) AND FILE(_FOXCODE)
    lcFc = ALLTRIM(_FOXCODE)
ELSE
    lcFc = ADDBS(GETENV("APPDATA")) + "Microsoft\Visual FoxPro 9\FoxCode.dbf"
ENDIF
IF !FILE(m.lcFc)
    RETURN ""
ENDIF

lnOldSel = SELECT()
lcOldDel = SET("DELETED")
SET DELETED ON

USE IN SELECT("__foxp_is")
TRY
    USE (m.lcFc) IN 0 ALIAS __foxp_is SHARED NOUPDATE AGAIN
CATCH
ENDTRY
IF !USED("__foxp_is")
    SET DELETED &lcOldDel
    SELECT (m.lnOldSel)
    RETURN ""
ENDIF

SELECT __foxp_is
DIMENSION m.oFoxcode.Items[1, 2]
m.oFoxcode.Items[1, 1] = ""
m.oFoxcode.Items[1, 2] = ""
lnCap = RECCOUNT("__foxp_is")
IF m.lnCap < 1
    lnCap = 1
ENDIF

LOCAL ARRAY laRows[m.lnCap, 2]
lnCnt = 0

SCAN FOR TYPE == "F" AND ALLTRIM(UPPER(USER)) == "FOXPLUS"
    lcExp  = ALLTRIM(EXPANDED)
    lcExpU = UPPER(m.lcExp)
    llMatch = .F.
    DO CASE
    CASE m.lcKey == "FOXPLUS"
        llMatch = .T.
    CASE m.lcKey == "ZIP"
        llMatch = (LEFT(m.lcExpU, 4) == "ZIP_" OR LEFT(m.lcExpU, 6) == "UNZIP_")
    CASE m.lcKey == "HASH"
        llMatch = (LEFT(m.lcExpU, 5) == "HASH_" OR LEFT(m.lcExpU, 5) == "HMAC_")
    CASE m.lcKey == "CRYPTO"
        llMatch = (INLIST(LEFT(m.lcExpU, 4), "ENC_", "DEC_", "AES_", "RSA_") OR ;
                   LEFT(m.lcExpU, 7) == "CRYPTO_" OR LEFT(m.lcExpU, 6) == "DPAPI_" OR ;
                   LEFT(m.lcExpU, 10) == "DBF_CRYPT_" OR m.lcExpU == "SET_DBF_ENCRYPTION")
    CASE m.lcKey == "DBFCRYPT"
        llMatch = (LEFT(m.lcExpU, 10) == "DBF_CRYPT_" OR m.lcExpU == "SET_DBF_ENCRYPTION")
    CASE m.lcKey == "CODESIGN"
        llMatch = (LEFT(m.lcExpU, 5) == "CERT_" OR LEFT(m.lcExpU, 5) == "SIGN_")
    CASE m.lcKey == "DBFG"
        llMatch = (LEFT(m.lcExpU, 4) == "DBF_")
    CASE m.lcKey == "DBFX"
        llMatch = (LEFT(m.lcExpU, 5) == "DBFX_" OR ;
                   INLIST(m.lcExpU, "RECCOUNTX", "RECNOX", "EOFX", "BOFX"))
    CASE m.lcKey == "UUID"
        llMatch = (LEFT(m.lcExpU, 5) == "UUID_" OR ;
                   m.lcExpU == "ULID" OR LEFT(m.lcExpU, 5) == "ULID_")
    CASE m.lcKey == "FTP"
        llMatch = (LEFT(m.lcExpU, 4) == "FTP_" OR m.lcExpU == "SFTP_CONNECT")
    CASE m.lcKey == "DOTNET"
        llMatch = (LEFT(m.lcExpU, 7) == "DOTNET_" OR LEFT(m.lcExpU, 8) == "DOTNETX_")
    CASE m.lcKey == "PROTECT"
        llMatch = INLIST(m.lcExpU, "EXE_PROTECT", "VERIFYPROTECTION", ;
                         "SET_PROTECTION", "PROTECT_STATUS", "FOXP_BOOTAPP")
    CASE m.lcKey == "LICENSE"
        llMatch = (LEFT(m.lcExpU, 8) == "LICENSE_")
    OTHERWISE
        llMatch = (LEFT(m.lcExpU, LEN(m.lcKey) + 1) == (m.lcKey + "_"))
    ENDCASE

    IF m.llMatch
        lnCnt = m.lnCnt + 1
        laRows[m.lnCnt, 1] = m.lcExp
        lcTip = ALLTRIM(STRTRAN(STRTRAN(TIP, CHR(13), " "), CHR(10), " "))
        laRows[m.lnCnt, 2] = "(" + LEFT(m.lcTip, 120) + ")"
    ENDIF
ENDSCAN

USE IN SELECT("__foxp_is")
SET DELETED &lcOldDel
SELECT (m.lnOldSel)

IF m.lnCnt > 0
    DIMENSION laRows[m.lnCnt, 2]
    = ASORT(laRows, 1)
    DIMENSION m.oFoxcode.Items[m.lnCnt, 2]
    = ACOPY(laRows, m.oFoxcode.Items)
    m.oFoxcode.ValueType = "L"
ENDIF
RETURN ""
ENDTEXT

= AddFcScript("foxpmenu", m.lcScript)

* ----------------------------------------------------------------------------
* 3. Category Popup Triggers (TYPE = "U", non-colliding only)
* ----------------------------------------------------------------------------
= AddFcTrigger("FOXPLUS", "All FoxPlus Functions (371 entries)")
= AddFcTrigger("MEMX",     "Phase 1: 64-Bit RAM & KV Sidecar (MEMX_*)")
= AddFcTrigger("DBX",      "Phase 2: 64-Bit mmap SQLite3 (DBX_*)")
= AddFcTrigger("ODBCX",    "Phase 3A: 64-Bit ODBC Bridge (ODBCX_*)")
= AddFcTrigger("DOTNETX",  "Phase 3B: 64-Bit .NET CLR Host (DOTNETX_*)")
= AddFcTrigger("UIX",      "Phase 4: 64-Bit WinForms UI Control Host (UIX_*)")
= AddFcTrigger("DBFX",     "Phase 5: Clean-Room >4 GB .DBF Engine (DBFX_*)")
= AddFcTrigger("DOTNET",   "32-Bit & 64-Bit .NET CLR Bridge (DOTNET_*/DOTNETX_*)")
= AddFcTrigger("SQLX",     "Built-In SQLite3 Unlimited Table Engine (SQLX_*)")
= AddFcTrigger("FOXP",     "FoxPlus Core, Precision Math, DPI, LAA, FOXP_CONFIG & SYS(50xx)")
= AddFcTrigger("U8",       "UTF-8 Strings, Win32 Edit Controls, File/HTTP/Clipboard")
= AddFcTrigger("MT",       "Multi-Threading Engine (MT_*)")
= AddFcTrigger("ZIP",      "PKZIP / Deflate Archive Engine (ZIP_*/UNZIP_*)")
= AddFcTrigger("HASH",     "Hash & HMAC Engine (HASH_*/HMAC_*)")
= AddFcTrigger("CRYPTO",   "Encryption, AES, RSA & DPAPI Engine")
= AddFcTrigger("RSA",      "RSA Asymmetric Encrypt/Sign Engine (RSA_*)")
= AddFcTrigger("DBFG",     "DBF Corruption Guard, Flush & Repair (DBF_*)")
= AddFcTrigger("GIF",      "GDI+ Animated GIF Engine (GIF_*)")
= AddFcTrigger("CODESIGN", "Authenticode Signing & Cert Store (CERT_*/SIGN_*)")
= AddFcTrigger("LF",       "64-Bit >2 GB File I/O Engine (LF_*)")
= AddFcTrigger("SB",       "Native >16 MB StringBuilder (SB_*)")
= AddFcTrigger("PROTECT",  "Runtime Anti-Hook, IAT Lock & EXE Sealing")
= AddFcTrigger("BASE64",   "Base64 Encode / Decode / File Streaming (BASE64_*)")
= AddFcTrigger("UUID",     "UUID v4/v7, GUID & Monotonic ULID (UUID_*/ULID)")
= AddFcTrigger("FTP",      "FTP, FTPS/FTPES & SFTP Client Engine (FTP_*/SFTP_CONNECT)")
= AddFcTrigger("LICENSE",  "RSA-2048 Licensing & Machine ID (LICENSE_*)")
= AddFcTrigger("XLSX",     "Zero-Office Excel .XLSX Engine (XLSX_*)")
= AddFcTrigger("CSV",      "RFC-4180 UTF-8 CSV Engine (CSV_*)")
= AddFcTrigger("XML",      "UTF-8 XML Parser, XPath & JSON Bridge (XML_*)")
= AddFcTrigger("PDF",      "Pure C++ / GDI+ PDF Create/Merge/Split/Watermark (PDF_*)")
= AddFcTrigger("QR",       "Zero-Font ISO 18004 QR Code Generator (QR_*)")
= AddFcTrigger("BARCODE",  "Zero-Font Code128 / Code39 / EAN13 Generator (BARCODE_*)")
= AddFcTrigger("REGEX",    "Pure C++ UTF-8 Regex Engine (REGEX_*)")
= AddFcTrigger("MAIL",     "SMTP Schannel TLS & OAuth2 Email (MAIL_*)")
= AddFcTrigger("IMAP",     "Native Schannel TLS IMAP Client (IMAP_*)")
= AddFcTrigger("HTTP",     "Modern HTTP/HTTPS Request & Multipart Upload (HTTP_*)")
= AddFcTrigger("JWT",      "JSON Web Token HS256/RS256 Sign & Verify (JWT_*)")
= AddFcTrigger("WS",       "Native Inbox WinHTTP WebSocket Client (WS_*)")
= AddFcTrigger("HTTPSRV",  "Embedded Local HTTP / Webhook REST Server (HTTPSRV_*)")
= AddFcTrigger("DLG",      "Modern Vista/Win11 Explorer File & Folder Dialogs (DLG_*)")
= AddFcTrigger("WEBVIEW",  "Embedded Chromium / Edge WebView Host (WEBVIEW_*)")
= AddFcTrigger("RAWPRINT", "Direct USB/LAN ESC/POS & ZPL Spooler Printer (RAWPRINT_*)")
= AddFcTrigger("SERIAL",   "OCX-Free Win32 COM/Serial Port Engine (SERIAL_*)")
= AddFcTrigger("WATCH",    "Real-Time Folder Change Watcher (WATCH_*)")
= AddFcTrigger("IMG",      "Inbox WIC Image Info, Resize, Crop & Convert (IMG_*)")
= AddFcTrigger("MAP",      "O(1) Native UTF-8 HashMap Engine (MAP_*)")
= AddFcTrigger("DT",       "UTC Millisecond DateTime & Timezones (DT_*)")
= AddFcTrigger("TOTP",     "RFC 6238 2FA Authenticator Engine (TOTP_*)")
= AddFcTrigger("CRED",     "Windows Credential Manager Secure Vault (CRED_*)")
= AddFcTrigger("TERMS",    "Development-Mode Terms & Conditions Agreement (TERMS_*)")
= AddFcTrigger("DBFCRYPT", "Transparent Runtime DBF/FPT/CDX/IDX Encryption (DBF_CRYPT_*)")

* ----------------------------------------------------------------------------
* 4. All Exported FoxPlus.fll Functions (371 entries) + FoxPlus.prg Helpers
* ----------------------------------------------------------------------------

* --- Lifecycle, Licensing & Hooks (15) ---
= AddFcFunc("LICENSE_MACHINEID", "() --> Machine hardware ID formatted XXXX-XXXX-... (39 chars)")
= AddFcFunc("LICENSE_STATUS",    "() --> JSON license state (mode, reason, owner, allowBuildExe, machineId, expiry)")
= AddFcFunc("LICENSE_ACTIVATE",  "(cLicPathOrJson) --> .T. if RSA-2048 license verified & runtime activated")
= AddFcFunc("TERMS_STATUS",      "() --> JSON dev terms status (accepted, acceptedUtc, acceptedLocal, version, isDevIde)")
= AddFcFunc("TERMS_SHOW",        "([lForceShow]) --> .T. if Developer Terms & Disclaimer accepted")
= AddFcFunc("TERMS_RESET",       "() --> .T. (clear stored dev acceptance for re-testing first-load popup)")
= AddFcFunc("FOXP_VERSION",   "() --> Version JSON/string of loaded FoxPlus.fll")
= AddFcFunc("FOXP_INIT",      "([lEnableUnicode]) --> .T. if IAT Unicode/file/large-DBF hooks initialized")
= AddFcFunc("FOXP_SETHOOKS",  "(lEnable) --> .T. (enable/disable runtime IAT hooks)")
= AddFcFunc("SET_UNICODE",     "(['ON'|'OFF'|.T.|.F.|1|0]) --> Current or new Unicode UI state")
= AddFcFunc("UNICODE_STATUS",  "() --> .T. if UTF-8 Unicode UI hook is active")
= AddFcFunc("SET_LARGEDBF",    "(['ON'|'OFF'|.T.|.F.|1|0]) --> Current or new 4 GB native DBF state")
= AddFcFunc("LARGEDBF_STATUS", "() --> .T. if >2 GB (up to 4 GB) native DBF engine is active")
= AddFcFunc("FOXP_STATS",     "() --> JSON runtime statistics & hook diagnostics")
= AddFcFunc("FOXP_UNINIT",    "() --> .T. (unhook & clean up FoxPlus native resources)")

* --- Win32 Unicode Edit Overlay & Standalone Controls (11) ---
= AddFcFunc("U8_EDITATTACH",   "(nFormHwnd, oCtrl, nLeft, nTop, nWidth, nHeight [, nMaxBytes [, nFlags [, cText]]]) --> hWnd")
= AddFcFunc("U8_EDITSYNC",     "([nHwnd]) --> Current UTF-8 text synced from active overlay edit control")
= AddFcFunc("U8_EDITHIDE",     "() --> .T. (hide active Win32 Unicode overlay editor)")
= AddFcFunc("U8_EDITACTIVE",   "() --> hWnd of currently active Win32 Unicode edit control (or 0)")
= AddFcFunc("U8_EDITCREATE",   "(nFormHwnd, nLeft, nTop, nWidth, nHeight [, lMultiline [, cFontName [, nFontSize]]]) --> hWnd")
= AddFcFunc("U8_EDITSETTEXT",  "(nHwnd [, cUtf8Text]) --> .T. / .F.")
= AddFcFunc("U8_EDITGETTEXT",  "([nHwnd]) --> UTF-8 text from Win32 Unicode edit control")
= AddFcFunc("U8_EDITGETWIDE",  "([nHwnd]) --> Raw UTF-16LE bytes from Win32 Unicode edit control")
= AddFcFunc("U8_EDITMOVE",     "(nHwnd, nLeft, nTop, nWidth, nHeight) --> .T. / .F.")
= AddFcFunc("U8_EDITDESTROY",  "(nHwnd) --> .T. / .F.")
= AddFcFunc("U8_SENDCHARS",    "(nHwnd, cUtf8Chars [, lUsePostMessageQueue]) --> .T. / .F.")

* --- Codepoint-Accurate UTF-8 / UTF-16 String Suite (12) ---
= AddFcFunc("U8_ISVALID",      "(cText) --> .T. if cText is valid UTF-8")
= AddFcFunc("U8_HASUTF8",      "(cText) --> .T. if cText contains multi-byte UTF-8 sequences")
= AddFcFunc("U8_LEN",          "(cUtf8) --> Unicode codepoint count")
= AddFcFunc("U8_SUBSTR",       "(cUtf8, nStartPos [, nCodepoints]) --> UTF-8 substring")
= AddFcFunc("U8_LEFT",         "(cUtf8, nCodepoints) --> Left n codepoints in UTF-8")
= AddFcFunc("U8_RIGHT",        "(cUtf8, nCodepoints) --> Right n codepoints in UTF-8")
= AddFcFunc("U8_AT",           "(cSearchUtf8, cTargetUtf8 [, nOccurrence]) --> 1-based codepoint position")
= AddFcFunc("U8_UPPER",        "(cUtf8) --> Locale-aware Unicode uppercase UTF-8 string")
= AddFcFunc("U8_LOWER",        "(cUtf8) --> Locale-aware Unicode lowercase UTF-8 string")
= AddFcFunc("U8_TRUNCBYTES",   "(cUtf8, nMaxBytes) --> UTF-8 string truncated cleanly on codepoint boundary")
= AddFcFunc("U8_TOUTF16",      "(cUtf8 [, lAddBom]) --> Raw UTF-16LE bytes")
= AddFcFunc("U8_FROMUTF16",    "(cUtf16Bytes) --> UTF-8 string")

* --- Dialogs, Clipboard & Unicode/Long-Path File I/O (6) ---
= AddFcFunc("U8_SETCLIP",      "(cUtf8Text) --> .T. / .F.")
= AddFcFunc("U8_GETCLIP",      "() --> UTF-8 clipboard text")
= AddFcFunc("U8_FILE",         "(cUtf8Path) --> .T. if Unicode/long path exists")
= AddFcFunc("U8_STRTOFILE",    "(cData, cUtf8Path [, lAdditiveOrFlags]) --> Bytes written")
= AddFcFunc("U8_FILETOSTR",    "(cUtf8Path) --> File bytes (supports Unicode & >260-char paths)")
= AddFcFunc("U8_DELFILE",      "(cUtf8Path) --> .T. / .F.")

* --- 64-Bit Large File Engine >2 GB / >4 GB Streaming (7) ---
= AddFcFunc("LF_OPEN",         "(cUtf8Path [, nMode [, lSparse]]) --> hSlot (>0, supports Exabyte files)")
= AddFcFunc("LF_CLOSE",        "(hSlot) --> .T. / .F.")
= AddFcFunc("LF_SEEK",         "(hSlot, nOffset [, nOrigin]) --> New 64-bit byte offset (0=Begin,1=Cur,2=End)")
= AddFcFunc("LF_SIZE",         "(hSlot) --> 64-bit file size in bytes")
= AddFcFunc("LF_SETEND",       "(hSlot) --> .T. (truncates or extends file at current 64-bit offset)")
= AddFcFunc("LF_WRITE",        "(hSlot, cBytes) --> Bytes written")
= AddFcFunc("LF_READ",         "(hSlot, nBytes) --> Read byte string (max 16 MB per VFP chunk)")

* --- High-DPI, Memory, Native StringBuilder (>16 MB) & WinHTTP (10) ---
= AddFcFunc("FOXP_HIGHDPI",   "([nDpiMode]) --> Applied DPI awareness mode")
= AddFcFunc("FOXP_GETDPI",    "([nHwnd]) --> DPI value for window or screen (e.g. 96, 144)")
= AddFcFunc("FOXP_MEMINFO",   "() --> JSON process & OS physical/virtual RAM diagnostics")
= AddFcFunc("SB_CREATE",       "([nInitialCap]) --> Native >16 MB StringBuilder handle (>0)")
= AddFcFunc("SB_APPEND",       "(hSb, cData) --> New byte length (up to 1 GB in C++ heap)")
= AddFcFunc("SB_LEN",          "(hSb) --> Total byte length in StringBuilder")
= AddFcFunc("SB_GET",          "(hSb [, nOffset [, nMaxLen]]) --> Chunk string (max 16 MB per call)")
= AddFcFunc("SB_TOFILE",       "(hSb, cUtf8Path) --> Bytes written directly from native heap to disk")
= AddFcFunc("SB_FREE",         "(hSb) --> .T. / .F.")

* --- Multi-Threading Engine (15) ---
= AddFcFunc("MT_HTTP",         "(cMethod, cUrl [, cHeaders [, cBody [, vCallbackOrObj [, cFinishMethod [, cProgMethod [, nTimeoutMs]]]]]]) --> nTaskId")
= AddFcFunc("MT_EXEC",         "(cCmdLine [, cWorkDir [, nTimeoutMs [, vCallbackOrObj [, cFinishMethod [, cProgMethod [, nFlags]]]]]]) --> nTaskId")
= AddFcFunc("MT_COPYFILE",     "(cSrcUtf8, cDstUtf8 [, vCallbackOrObj [, cFinishMethod [, cProgMethod [, lFailIfExists]]]]) --> nTaskId")
= AddFcFunc("MT_HASHFILE",     "(cUtf8Path [, vCallbackOrObj [, cFinishMethod [, cProgMethod]]]) --> nTaskId (SHA-256)")
= AddFcFunc("MT_SETCALLBACK",  "(nTaskId, vObjOrFunc [, cFinishMethod [, cProgressMethod]]) --> .T. / .F.")
= AddFcFunc("MT_STATUS",       "(nTaskId) --> Task state ('queued','running','done','error','cancelled')")
= AddFcFunc("MT_PROGRESS",     "(nTaskId) --> Progress percentage (0..100)")
= AddFcFunc("MT_RESULT",       "(nTaskId) --> Result string from completed worker task")
= AddFcFunc("MT_EXITCODE",     "(nTaskId) --> Process exit code from MT_EXEC task")
= AddFcFunc("MT_ERROR",        "(nTaskId) --> Error message string (or '')")
= AddFcFunc("MT_WAIT",         "(nTaskId [, nTimeoutMs [, lPumpEvents]]) --> .T. when task completes")
= AddFcFunc("MT_CANCEL",       "(nTaskId) --> .T. if cancellation signaled")
= AddFcFunc("MT_FREE",         "([nTaskId]) --> .T. (frees task or all finished tasks)")
= AddFcFunc("MT_COUNT",        "() --> Active worker task count")
= AddFcFunc("MT_WRITESTDOUT",  "(cText) --> Bytes written to stdout")

* --- DBF Corruption Guard, Flush & Repair Engine (5) ---
= AddFcFunc("DBF_SETGUARD",    "([lEnable]) --> Current or new DBF guard status")
= AddFcFunc("DBF_FLUSHALL",    "() --> Flushed open DBF handle count")
= AddFcFunc("DBF_SMBAUDIT",    "() --> JSON audit of SMB/oplock cache risks on open tables")
= AddFcFunc("DBF_CHECK",       "(cDbfPath) --> JSON integrity check report for DBF header/records")
= AddFcFunc("DBF_REPAIR",      "(cDbfPath [, lNoBackup]) --> JSON header/record repair report")

* --- Transparent Runtime DBF/FPT/CDX/IDX AES-256-CTR Encryption (8) ---
= AddFcFunc("DBF_CRYPT_KEY",         "(cPassword [, cProjectFolder]) --> .T./.F. (derive PBKDF2 AES-256 key & set folder)")
= AddFcFunc("DBF_CRYPT_FOLDER",      "([cProjectFolder]) --> Active normalized project folder filter (; separated)")
= AddFcFunc("SET_DBF_ENCRYPTION",    "(cModeOrInt [, nOffAction [, cPwd [, cFolder]]]) --> 'OFF'/'ON'/'ALL'")
= AddFcFunc("DBF_CRYPT_STATUS",      "() --> Current DBF encryption mode ('OFF'/'ON'/'ALL')")
= AddFcFunc("DBF_CRYPT_ENCRYPT",     "(cFileOrFolder [, cPassword [, lRecursive]]) --> Newly encrypted file count or -1")
= AddFcFunc("DBF_CRYPT_DECRYPT",     "(cFileOrFolder [, cPassword [, lRecursive]]) --> Decrypted file count or -1")
= AddFcFunc("DBF_CRYPT_ISENCRYPTED", "(cFilePath) --> .T. if file is FXPE AES-256-CTR encrypted")
= AddFcFunc("DBF_CRYPT_LASTERROR",   "() --> Last DBF encryption error string")

* --- GDI+ Animated GIF Engine (7) ---
= AddFcFunc("GIF_INFO",        "(cGifUtf8Path) --> JSON frame/size/loop info")
= AddFcFunc("GIF_ATTACH",      "(nFormHwnd, cGifUtf8Path, nLeft, nTop, nWidth, nHeight [, nStretchMode]) --> nSlotId")
= AddFcFunc("GIF_MOVE",        "(nSlotId, nLeft, nTop, nWidth, nHeight [, lVisible]) --> .T. / .F.")
= AddFcFunc("GIF_PLAY",        "(nSlotId, lPlaying) --> .T. / .F.")
= AddFcFunc("GIF_DETACH",      "([nSlotId]) --> .T. (0 detaches all)")
= AddFcFunc("GIF_STATS",       "(nSlotId) --> JSON frame/paint diagnostics")
= AddFcFunc("GIF_SPINNER",     "(cOutGifPath [, nSizePx [, nRgbColor]]) --> .T. (generates spinner GIF)")

* --- SQLX Unlimited Table Engine (7) ---
= AddFcFunc("SQLX_OPEN",       "(cUtf8DbPath [, lEnableWal]) --> hDb (>0) or -1")
= AddFcFunc("SQLX_CLOSE",      "([hDb]) --> .T. (0 closes all)")
= AddFcFunc("SQLX_EXEC",       "(hDb, cUtf8Sql) --> Affected rows (>=0) or -1")
= AddFcFunc("SQLX_QUERYJSON",  "(hDb, cUtf8Sql) --> UTF-8 JSON array string")
= AddFcFunc("SQLX_TOCURSOR",   "(hDb, cUtf8Sql, cCursorAlias [, nStartCol1 [, nMaxCols]]) --> Row count or -1")
= AddFcFunc("SQLX_COLCOUNT",   "(hDb, cUtf8Sql) --> Total columns (>255 supported)")
= AddFcFunc("SQLX_ERRMSG",     "(hDb) --> Last SQLX error string")

* --- Precision Math, >255 INLIST, LAA & SYS(5001..5087) / FOXP_CONFIG Suite (15) ---
= AddFcFunc("U8_INSET",        "(cNeedle, cDelimitedList [, cDelim [, lIgnoreCase]]) --> .T. / .F. (>255 INLIST)")
= AddFcFunc("FOXP_LAA",       "(cExePath [, lEnable4GB]) --> .T. if LARGEADDRESSAWARE 4 GB PE flag set")
= AddFcFunc("FOXP_SYS",       "(nSysNum [, vNewVal]) --> Configure or query SYS(5001..5087) runtime setting")
= AddFcFunc("FOXP_CONFIG",    "(cKey [, vNewVal]) --> Configure or query named FoxPlus runtime setting")
= AddFcFunc("FOXP_ROUND",     "(nVal, nDecimals) --> IEEE-754 ROUND()")
= AddFcFunc("FOXP_INT",       "(nVal) --> IEEE-754 snapped INT()")
= AddFcFunc("FOXP_FLOOR",     "(nVal) --> IEEE-754 snapped FLOOR()")
= AddFcFunc("FOXP_CEIL",      "(nVal) --> IEEE-754 snapped CEILING()")
= AddFcFunc("FOXP_DIV",       "(nNum, nDen [, nDecimals]) --> Precision-snapped division")
= AddFcFunc("FOXP_STR",       "(nVal [, nLength [, nDecimals]]) --> Exact decimal STR()")
= AddFcFunc("FOXP_OS",        "() --> Real Windows 10/11 OS & build string")
= AddFcFunc("FOXP_AUTOIDX",   "([cAlias]) --> Companion index auto-attach status/result")
= AddFcFunc("FOXP_OPENFILES", "() --> JSON array of open VFP tables, indexes & LF_* handles")
= AddFcFunc("U8_GETENV",       "(cVarName) --> UTF-8 Windows environment variable value")
= AddFcFunc("U8_SETENV",       "(cVarName [, cVal]) --> .T. / .F.")

* --- Native PKZIP / Deflate Archive Engine (7) ---
= AddFcFunc("ZIP_CREATE",      "(cZipPath, cSource [, cPassword [, vProgObjOrFn [, cMethod [, lStoreOnly]]]]) --> .T. / .F.")
= AddFcFunc("ZIP_ADD",         "(cZipPath, cSourceFile [, cEntryName [, cPassword [, vProgObjOrFn [, cMethod]]]]) --> .T. / .F.")
= AddFcFunc("UNZIP_TO",        "(cZipPath, cDestDir [, cPassword [, vProgObjOrFn [, cMethod]]]) --> Extracted count or .T.")
= AddFcFunc("UNZIP_FILE",      "(cZipPath, cEntryName [, cPassword]) --> Extracted file bytes")
= AddFcFunc("ZIP_LIST",        "(cZipPath) --> JSON array of archive entries")
= AddFcFunc("ZIP_STR",         "(cData) --> Deflate-compressed binary string")
= AddFcFunc("UNZIP_STR",       "(cCompressed) --> Inflated original string")

* --- Cryptographic Hash, HMAC, AEAD, RSA & DPAPI Engine (17) ---
= AddFcFunc("HASH_STR",        "(cData [, cAlgo [, lRawBinary]]) --> Digest (MD5/SHA1/SHA256/SHA384/SHA512/SHA3-*/CRC32)")
= AddFcFunc("HASH_FILE",       "(cFilePath [, cAlgo [, lRawBinary]]) --> Streams >4 GB files cleanly")
= AddFcFunc("HMAC_STR",        "(cData, cKey [, cAlgo [, lRawBinary]]) --> Keyed HMAC digest")
= AddFcFunc("ENC_STR",         "(cPlain, cPassword [, cAlgo [, lRawBinary]]) --> Authenticated ciphertext")
= AddFcFunc("DEC_STR",         "(cCipher, cPassword [, lInputIsRaw]) --> Decrypted plaintext ('' if wrong key/tampered)")
= AddFcFunc("ENC_FILE",        "(cSrcPath, cDstPath, cPassword [, cAlgo]) --> .T. / .F. (streams large files)")
= AddFcFunc("DEC_FILE",        "(cSrcPath, cDstPath, cPassword) --> .T. / .F.")
= AddFcFunc("AES_RAW",         "(lEncrypt, cData, cKey16_24_32, cIv12_16 [, cMode]) --> Raw AES CBC/CTR/GCM")
= AddFcFunc("CRYPTO_PBKDF2",   "(cPassword, cSalt [, nIterations [, nKeyBytes [, lRawBinary]]]) --> Derived key")
= AddFcFunc("CRYPTO_RAND",     "(nBytes [, lHex]) --> CSPRNG bytes or hex string")
= AddFcFunc("RSA_KEYGEN",      "([nBits]) --> JSON {'publicKey':'...','privateKey':'...'}")
= AddFcFunc("RSA_ENCRYPT",     "(cPlain, cPublicKeyOrKeyJson) --> Base64 OAEP-SHA256 ciphertext")
= AddFcFunc("RSA_DECRYPT",     "(cBase64Cipher, cPrivateKeyOrKeyJson) --> Decrypted plaintext")
= AddFcFunc("RSA_SIGN",        "(cData, cPrivateKeyOrKeyJson) --> Base64 RSA-SHA256 signature")
= AddFcFunc("RSA_VERIFY",      "(cData, cBase64Sig, cPublicKeyOrKeyJson) --> .T. / .F.")
= AddFcFunc("DPAPI_PROTECT",   "(cPlain [, lMachineScope]) --> Windows DPAPI encrypted blob")
= AddFcFunc("DPAPI_UNPROTECT", "(cProtectedBlob) --> Decrypted plaintext")

* --- Bidirectional UTF-8 JSON Engine (5) ---
= AddFcFunc("JSON",            "(vJsonOrFileOrObj [, cOutFileOrPretty [, lPretty]]) --> VFP Object or JSON string")
= AddFcFunc("JSON_PARSE",      "(cJsonUtf8) --> VFP Empty/Collection object")
= AddFcFunc("JSON_STRINGIFY",  "(vVfpValue [, lPretty]) --> UTF-8 JSON string")
= AddFcFunc("JSON_READ",       "(cJsonFilePath) --> Parsed VFP Object")
= AddFcFunc("JSON_WRITE",      "(vVfpValue, cJsonFilePath [, lPretty]) --> Bytes written / .T.")

* --- Runtime Anti-Hook, IAT Lock & Prepared EXE Protection (5) ---
= AddFcFunc("EXE_PROTECT",       "(cExePath [, cSecretKey]) --> .T. / .F. (encrypt/seal prepared EXE)")
= AddFcFunc("VERIFYPROTECTION",  "([cExePath [, cSecretKey [, lReturnJson]]]) --> .T./.F. or JSON report", "M")
= AddFcFunc("SET_PROTECTION",    "(['ON'|'OFF'|.T.|.F.|1|0]) --> .T. / .F.")
= AddFcFunc("PROTECT_STATUS",    "() --> JSON anti-hook, IAT lock, debugger & EXE seal report")
= AddFcFunc("FOXP_BOOTAPP",     "(cExePath [, cSecretKey]) --> Virtual in-memory .APP path for protected EXE")

* --- Authenticode File/EXE Digital Signing & Windows Cert Store (5) ---
= AddFcFunc("CERT_LIST",              "([cStoreName [, cStoreLocation [, lCodeSignOnly]]]) --> UTF-8 JSON cert list")
= AddFcFunc("CERT_CREATE_SELFSIGNED", "(cSubjectCN [, cOutPfxPath [, cPfxPassword [, lAddToWinStore]]]) --> JSON result")
= AddFcFunc("CERT_DELETE",            "(cThumbprint) --> .T. / .F.")
= AddFcFunc("SIGN_FILE",              "(cTargetFile, cPfxOrCert [, cPwdOrLoc [, cTsUrl [, cHashAlgo [, cDesc]]]]) --> JSON")
= AddFcFunc("SIGN_VERIFY",            "(cFilePath [, lRequireTrustedRoot]) --> JSON signature verification")

* --- Direct 32-Bit In-Process .NET Framework CLR Bridge (4) ---
= AddFcFunc("DOTNET_CREATE",     "(cDllPath, cClassName [, arg1..arg8]) --> Live .NET VFP Object (no regasm)")
= AddFcFunc("DOTNET_TYPE",       "(cDllPath, cClassName) --> Static .NET Type VFP Object")
= AddFcFunc("DOTNET_LASTERROR",  "() --> Last 32-bit .NET CLR bridge error message")
= AddFcFunc("DOTNET_CLRVERSION", "() --> Active 32-bit CLR version string")

* --- Phase 1: 64-Bit Companion Sidecar Memory & KV Store (19) ---
= AddFcFunc("MEMX_START",      "([cSidecarExePath]) --> .T. if FoxPlus64.exe started cleanly")
= AddFcFunc("MEMX_STOP",       "() --> .T. (gracefully stops 64-bit sidecar process)")
= AddFcFunc("MEMX_STATUS",     "() --> JSON status (PID, allocCount, workingSetMB, osTotalPhysMB, osAvailPhysMB)")
= AddFcFunc("MEMX_ALLOC",      "(nBytes [, lCommitNow]) --> nHandle (>0, >4 GB supported) or 0")
= AddFcFunc("MEMX_FREE",       "([nHandle]) --> .T. / .F. (0/omitted frees all 64-bit blocks)")
= AddFcFunc("MEMX_RESIZE",     "(nHandle, nNewBytes) --> New 64-bit byte size or 0")
= AddFcFunc("MEMX_SIZE",       "(nHandle) --> Reserved 64-bit block size in bytes")
= AddFcFunc("MEMX_WRITE",      "(nHandle, nOffset, cData) --> Bytes written (supports >4 GB offset)")
= AddFcFunc("MEMX_READ",       "(nHandle, nOffset, nLen) --> Byte string (max 16 MB per VFP read)")
= AddFcFunc("MEMX_FILL",       "(nHandle, nOffset, nLen [, nByteVal]) --> Bytes filled")
= AddFcFunc("MEMX_TOFILE",     "(nHandle, cFilePath [, nOffset [, nLen]]) --> Bytes written straight from x64 RAM to disk")
= AddFcFunc("MEMX_FROMFILE",   "(nHandle, cFilePath [, nOffset [, nMaxLen]]) --> Bytes loaded straight from disk to x64 RAM")
= AddFcFunc("MEMX_SET",        "(cKey, cVal) --> Total key count in 64-bit sidecar KV map")
= AddFcFunc("MEMX_GET",        "(cKey [, cDefault]) --> Stored byte/UTF-8 string")
= AddFcFunc("MEMX_HAS",        "(cKey) --> .T. / .F.")
= AddFcFunc("MEMX_DEL",        "(cKey) --> .T. / .F.")
= AddFcFunc("MEMX_COUNT",      "() --> Total key count in 64-bit KV store")
= AddFcFunc("MEMX_CLEAR",      "() --> .T. (clears 64-bit KV map)")
= AddFcFunc("MEMX_LASTERROR",  "() --> Last Phase 1/2/3/4/5 sidecar error message")

* --- Phase 2: 64-Bit mmap SQLite3 Storage Engine (6) ---
= AddFcFunc("DBX_OPEN",        "(cDbPath [, nCacheMB [, nMmapGB]]) --> nHandle (>0) or 0 (WAL + mmap + RAM cache)")
= AddFcFunc("DBX_CLOSE",       "([nHandle]) --> .T. / .F. (0 closes all DBX connections)")
= AddFcFunc("DBX_EXEC",        "(nHandle, cSql) --> Affected changes (>=0) or -1")
= AddFcFunc("DBX_QUERYJSON",   "(nHandle, cSql) --> UTF-8 JSON array string")
= AddFcFunc("DBX_TOCURSOR",    "(nHandle, cSql, cAlias [, nStartCol1 [, nMaxCols]]) --> Streamed row count or -1")
= AddFcFunc("DBX_INFO",        "(nHandle) --> JSON SQLite version, WAL, mmapSizeBytes, cacheSizeValue & page metrics")

* --- Phase 3A: 64-Bit ODBC Bridge (6) ---
= AddFcFunc("ODBCX_DRIVERS",     "() --> JSON array of installed 64-bit ODBC drivers")
= AddFcFunc("ODBCX_CONNECT",     "(cConnStr) --> nConnHandle (>0) or 0 (uses 64-bit ODBC Driver Manager)")
= AddFcFunc("ODBCX_DISCONNECT",  "([nConnHandle]) --> .T. / .F.")
= AddFcFunc("ODBCX_EXEC",        "(nConnHandle, cSql) --> Affected rows (>=0) or -1")
= AddFcFunc("ODBCX_QUERYJSON",   "(nConnHandle, cSql) --> UTF-8 JSON array string")
= AddFcFunc("ODBCX_TOCURSOR",    "(nConnHandle, cSql, cAlias [, nStartCol1 [, nMaxCols]]) --> Streamed row count or -1")

* --- Phase 3B: 64-Bit .NET CLR Host Bridge (4) ---
= AddFcFunc("DOTNETX_CREATE",     "(cDllPath, cClassName [, arg1..arg8]) --> Live x64 .NET VFP Object")
= AddFcFunc("DOTNETX_TYPE",       "(cDllPath, cClassName) --> Static x64 .NET Type VFP Object")
= AddFcFunc("DOTNETX_MEMBERS",    "(oDotNetXObj) --> JSON member reflection info")
= AddFcFunc("DOTNETX_CLRVERSION", "() --> Active 64-bit CLR runtime version (e.g. 'v4.0.30319 (x64)')")

* --- Phase 4: 64-Bit WinForms UI Control Host (8) ---
= AddFcFunc("UIX_CREATE",         "(nParentHwnd, cDllPath, cClassName, nLeft, nTop, nWidth, nHeight) --> Live x64 UI Control Object")
= AddFcFunc("UIX_ATTACH",         "(nParentHwnd, oDotNetXCtrl, nLeft, nTop, nWidth, nHeight) --> nUiHandle (>0) or 0")
= AddFcFunc("UIX_MOVE",           "(vControlOrHandle, nLeft, nTop, nWidth, nHeight [, lVisible]) --> .T. / .F.")
= AddFcFunc("UIX_DESTROY",        "([vControlOrHandle]) --> .T. / .F. (0/omitted destroys all hosted 64-bit controls)")
= AddFcFunc("UIX_HWND",           "(vControlOrHandle) --> Win32 child HWND (>0) or 0")
= AddFcFunc("UIX_INFO",           "([vControlOrHandle]) --> JSON host & HWND diagnostics")
= AddFcFunc("UIX_ON",             "(vControlOrHandle, cEventName [, cTag]) --> .T. if event subscribed")
= AddFcFunc("UIX_POLLEVENTS",     "() --> JSON array of queued 64-bit WinForms control events")

* --- Phase 5: Clean-Room 64-Bit >4 GB .DBF / .FPT Engine (13) ---
= AddFcFunc("DBFX_CREATE",        "(cPath, cSchema [, lSparse]) --> .T. / .F.")
= AddFcFunc("DBFX_USE",           "(cPath [, cAlias [, nPageSize [, nStartRec [, lInZero]]]]) --> .T. / .F.")
= AddFcFunc("DBFX_CLOSE",         "([vAliasOrWorkArea]) --> .T. / .F. (supports USEX/CLOSEX IN SELECT(...) and 'ALL')")
= AddFcFunc("DBFX_GOTO",          "(nRec [, cAlias]) --> .T. / .F. (-1 = BOTTOM)")
= AddFcFunc("DBFX_SKIP",          "([nSteps [, cAlias]]) --> .T. / .F. (auto-pages across boundaries)")
= AddFcFunc("DBFX_NEXT",          "([cAlias]) --> .T. while rows remain (auto-pages SCANX)")
= AddFcFunc("DBFX_APPEND",        "([cAlias]) --> New 64-bit record number (>0)")
= AddFcFunc("DBFX_COMMIT",        "([cAlias]) --> 1 on success (saves cursor row to 64-bit offset)")
= AddFcFunc("DBFX_DELETE",        "([cAlias [, lRecall]]) --> .T. / .F.")
= AddFcFunc("DBFX_RECCOUNT",      "([cAlias]) --> 64-bit total record count")
= AddFcFunc("DBFX_RECNO",         "([cAlias]) --> Current 64-bit record number")
= AddFcFunc("DBFX_EOF",           "([cAlias]) --> .T. if past last record")
= AddFcFunc("DBFX_BOF",           "([cAlias]) --> .T. if before first record (or empty table)")
= AddFcFunc("DBFX_INFO",          "([cAlias]) --> JSON 64-bit DBF file & page diagnostics")
= AddFcFunc("DBFX_GENROWS",       "(cDbfPath, nRowCount [, nStartRec64 [, lAppend]]) --> Generated incremental rows or -1")
= AddFcFunc("DBFX_LOADPAGE",      "(nStartRec64, nTargetRec64 [, cAlias [, nPageRows]]) --> .T. (load 64-bit page window)")
= AddFcFunc("DBFX_BROWSE",        "([cAlias [, cTitle [, lReadOnly [, lNoWait]]]]) --> .T. (virtual 64-bit BrowseX window)")
= AddFcFunc("RecCountX",          "([cAlias]) --> Alias for DBFX_RECCOUNT(): 64-bit total record count", "M")
= AddFcFunc("RecordCountX",       "([cAlias]) --> Alias for DBFX_RECCOUNT(): 64-bit total record count", "M")
= AddFcFunc("RecNoX",             "([cAlias]) --> Alias for DBFX_RECNO(): current 64-bit record number", "M")
= AddFcFunc("EofX",               "([cAlias]) --> Alias for DBFX_EOF(): .T. if past last record", "M")
= AddFcFunc("BofX",               "([cAlias]) --> Alias for DBFX_BOF(): .T. if before first record", "M")

* --- Base64 Encode / Decode / File Streaming / Validation (5) ---
= AddFcFunc("BASE64_ENCODE",      "(cData [, lUrlSafe [, lNoPadding]]) --> Base64 string")
= AddFcFunc("BASE64_DECODE",      "(cBase64) --> Raw decoded bytes (supports standard, URL-safe, unpadded)")
= AddFcFunc("BASE64_ENCFILE",     "(cFilePath [, cOutB64File [, lUrlSafe]]) --> Base64 string or bytes written")
= AddFcFunc("BASE64_DECFILE",     "(cBase64OrInFile, cOutFile [, lInputIsFile]) --> Decoded bytes written or -1")
= AddFcFunc("BASE64_ISVALID",     "(cBase64) --> .T. if valid standard or URL-safe Base64")

* --- UUID (v4 / v7), GUID & Monotonic ULID (7) ---
= AddFcFunc("UUID_V4",            "([lUppercase [, lNoHyphens [, lBraces]]]) --> Random CSPRNG UUID v4 / GUID string")
= AddFcFunc("UUID_V7",            "([lUppercase [, lNoHyphens]]) --> Time-ordered monotonic UUID v7 (RFC 9562)")
= AddFcFunc("UUID_TIME",          "(cUuidV7) --> Unix epoch milliseconds extracted from UUID v7 (or -1)")
= AddFcFunc("UUID_ISVALID",       "(cUuid) --> .T. if valid UUID/GUID string (with or without braces/hyphens)")
= AddFcFunc("ULID",               "([nUnixMs]) --> 26-char strictly monotonic Crockford Base32 ULID")
= AddFcFunc("ULID_TIME",          "(cUlid) --> Unix epoch milliseconds extracted from ULID (or -1)")
= AddFcFunc("ULID_ISVALID",       "(cUlid) --> .T. if valid 26-char Crockford Base32 ULID")

* --- Native FTP (WinINet), FTPS / FTPES (curl.exe) & SFTP (OpenSSH) (13) ---
= AddFcFunc("FTP_CONNECT",        "(cHost, cUser, cPass [, nPort [, lPassive [, cProto [, cKey [, nTimeout]]]]]) --> nHandle")
= AddFcFunc("SFTP_CONNECT",       "(cHost, cUser, cPassOrKey [, nPort [, cKeyPath [, nTimeoutSec]]]) --> nHandle")
= AddFcFunc("FTP_DISCONNECT",     "([nHandle]) --> .T. / .F. (0/omitted closes all FTP/SFTP sessions)")
= AddFcFunc("FTP_PUT",            "(nHandle, cLocalFile, cRemotePath) --> .T. / .F.")
= AddFcFunc("FTP_GET",            "(nHandle, cRemotePath, cLocalFile) --> .T. / .F.")
= AddFcFunc("FTP_LIST",           "(nHandle [, cRemoteDir]) --> JSON array [{name, size, isDir, modified}]")
= AddFcFunc("FTP_DELETE",         "(nHandle, cRemotePath) --> .T. / .F.")
= AddFcFunc("FTP_MKDIR",          "(nHandle, cRemoteDir) --> .T. / .F.")
= AddFcFunc("FTP_RMDIR",          "(nHandle, cRemoteDir) --> .T. / .F.")
= AddFcFunc("FTP_RENAME",         "(nHandle, cOldRemote, cNewRemote) --> .T. / .F.")
= AddFcFunc("FTP_SIZE",           "(nHandle, cRemotePath) --> Remote file byte size or -1")
= AddFcFunc("FTP_INFO",           "([nHandle]) --> JSON transport diagnostics (WinINet, curl, sftp, session)")
= AddFcFunc("FTP_LASTERROR",      "() --> Last FTP / FTPS / SFTP error message")

* --- Zero-Office XLSX, CSV & XML/XPath Engine (10) ---
= AddFcFunc("XLSX_EXPORT",        "(cAlias, cOutFile [, cSheetName [, lHeaders]]) --> Exported rows or -1")
= AddFcFunc("XLSX_SHEETS",        "(cXlsxFile) --> JSON array of sheet names")
= AddFcFunc("XLSX_READJSON",      "(cXlsxFile [, vSheet [, lFirstRowHeaders]]) --> JSON array")
= AddFcFunc("XLSX_IMPORT",        "(cXlsxFile, cCursorAlias [, vSheet [, lHeaders]]) --> Imported rows or -1")
= AddFcFunc("CSV_EXPORT",         "(cAlias, cOutFile [, cDelim [, lHeaders [, lUtf8Bom]]]) --> Exported rows or -1")
= AddFcFunc("CSV_IMPORT",         "(cCsvFile, cCursorAlias [, cDelim [, lFirstRowHeaders]]) --> Imported rows or -1")
= AddFcFunc("XML_PARSE",          "(cXmlUtf8) --> JSON AST string")
= AddFcFunc("XML_XPATH",          "(cXmlUtf8, cXPath [, lFirstOnly]) --> JSON matches or first string")
= AddFcFunc("XML_TO_JSON",        "(cXmlUtf8 [, lPretty]) --> JSON string")
= AddFcFunc("JSON_TO_XML",        "(cJsonUtf8 [, cRootTag]) --> UTF-8 XML document")

* --- Pure C++ / GDI+ PDF Engine (14) ---
= AddFcFunc("PDF_CREATE",         "([nPageW [, nPageH]]) --> hPdf (>0, default A4 595x842)")
= AddFcFunc("PDF_ADDPAGE",        "(hPdf [, nW [, nH]]) --> 1-based page index")
= AddFcFunc("PDF_TEXT",           "(hPdf, nX, nY, cUtf8Text [, nFontSz [, cFont [, cHexColor]]]) --> .T./.F.")
= AddFcFunc("PDF_RECT",           "(hPdf, nX, nY, nW, nH [, cStrokeHex [, cFillHex [, nLineW]]]) --> .T./.F.")
= AddFcFunc("PDF_LINE",           "(hPdf, nX1, nY1, nX2, nY2 [, cHexColor [, nLineW]]) --> .T./.F.")
= AddFcFunc("PDF_IMAGE",          "(hPdf, cImgPath, nX, nY, nW, nH) --> .T./.F.")
= AddFcFunc("PDF_SAVE",           "(hPdf, cOutPdfPath) --> .T./.F.")
= AddFcFunc("PDF_CLOSE",          "([hPdf]) --> .T./.F. (0 closes all)")
= AddFcFunc("PDF_FROM_IMAGE",     "(cImgPaths, cOutPdf [, nW [, nH]]) --> Page count or -1")
= AddFcFunc("PDF_INFO",           "(cPdfPath) --> JSON {valid,version,pages,bytes}")
= AddFcFunc("PDF_MERGE",          "(cPdfPaths, cOutPdf) --> Total merged pages or -1")
= AddFcFunc("PDF_SPLIT",          "(cPdfPath, nStart, nEnd, cOutPdf) --> Extracted pages or -1")
= AddFcFunc("PDF_WATERMARK",      "(cInPdf, cOutPdf, cText [, nFontSz [, cHexColor]]) --> .T./.F.")
= AddFcFunc("FoxPlus_ReportToPdf", "(tcFrxPath, tcOutPdfPath [, tcAlias [, tnW [, tnH]]]) --> Page count or -1", "M")

* --- QR Code & 1D Linear Barcode Engine (3) ---
= AddFcFunc("QR_GENERATE",        "(cUtf8Text, cOutPath [, nModulePx [, cEcLevel [, cFgHex [, cBgHex]]]]) --> .T./.F.")
= AddFcFunc("QR_BASE64",          "(cUtf8Text [, nModulePx [, cEcLevel]]) --> Base64 PNG string")
= AddFcFunc("BARCODE_GENERATE",   "(cText, cOutPath [, cType [, nModulePx [, nHeightPx [, lShowText]]]]) --> .T./.F.")

* --- Future-Proof Pure C++ UTF-8 Regex Engine (5) ---
= AddFcFunc("REGEX_MATCH",        "(cText, cPattern [, cFlags]) --> .T./.F.")
= AddFcFunc("REGEX_FIND",         "(cText, cPattern [, cFlags]) --> JSON array [{match,pos,len,groups}]")
= AddFcFunc("REGEX_EXTRACT",      "(cText, cPattern [, nGroup [, cFlags]]) --> Matched string or group")
= AddFcFunc("REGEX_REPLACE",      "(cText, cPattern, cRepl [, cFlags]) --> Replaced string ($0..$9)")
= AddFcFunc("REGEX_SPLIT",        "(cText, cPattern [, cFlags]) --> JSON array of pieces")

* --- Email (SMTP/IMAP), HTTP/Upload, JWT, WebSocket & Embedded HTTP Server (20) ---
= AddFcFunc("MAIL_SEND",          "(cHost, nPort, cUser, cPass, cFrom, cTo, cSubj, cBody [, lHtml [, cAttach [, cTls [, cAuth]]]])")
= AddFcFunc("MAIL_LASTERROR",     "() --> Last SMTP or IMAP error string")
= AddFcFunc("IMAP_CONNECT",       "(cHost, nPort, cUser, cPass [, lUseSsl]) --> hImap")
= AddFcFunc("IMAP_CMD",           "(hImap, cCmd) --> JSON {ok,tag,status,lines}")
= AddFcFunc("IMAP_CLOSE",         "([hImap]) --> .T./.F.")
= AddFcFunc("HTTP_REQUEST",       "(cMethod, cUrl [, cHeaders [, cBody [, nTimeoutMs [, cOutFile]]]]) --> JSON response")
= AddFcFunc("HTTP_UPLOAD",        "(cUrl, cField, cLocalFile [, cExtraFieldsJson [, cHeaders [, nTimeoutMs]]]) --> JSON")
= AddFcFunc("JWT_SIGN",           "(cPayloadJson, cSecretOrPrivKey [, cAlgo]) --> JWT string (HS256..RS256)")
= AddFcFunc("JWT_VERIFY",         "(cToken, cSecretOrPubKey [, lCheckExp]) --> JSON {valid,expired,alg,payload}")
= AddFcFunc("JWT_DECODE",         "(cToken) --> JSON {header,payload}")
= AddFcFunc("WS_CONNECT",         "(cWsUrl [, cHeaders [, nTimeoutMs]]) --> hWs")
= AddFcFunc("WS_SEND",            "(hWs, cData [, lBinary]) --> .T./.F.")
= AddFcFunc("WS_RECV",            "(hWs) --> JSON {ok,type,data}")
= AddFcFunc("WS_CLOSE",           "([hWs]) --> .T./.F.")
= AddFcFunc("HTTPSRV_START",      "([nPort [, cBindIp]]) --> hSrv (0 = OS ephemeral port)")
= AddFcFunc("HTTPSRV_PORT",       "(hSrv) --> Bound TCP port")
= AddFcFunc("HTTPSRV_ROUTE",      "(hSrv, cMethod, cPath, cBody [, nStatus [, cContentType]]) --> .T./.F.")
= AddFcFunc("HTTPSRV_POLL",       "(hSrv [, nTimeoutMs]) --> JSON {reqId,method,path,query,headers,body}")
= AddFcFunc("HTTPSRV_RESPOND",    "(nReqId, nStatus, cBody [, cContentType [, cExtraHeaders]]) --> .T./.F.")
= AddFcFunc("HTTPSRV_STOP",       "([hSrv]) --> .T./.F.")

* --- Modern Dialogs, WebView, Raw Printer, Serial, Folder Watcher & WIC Images (25) ---
= AddFcFunc("DLG_OPENFILE",       "([cTitle [, cFilter [, cInitDir [, lMultiSelect]]]]) --> Path(s)")
= AddFcFunc("DLG_SAVEFILE",       "([cTitle [, cFilter [, cInitDir [, cDefaultName]]]]) --> Path")
= AddFcFunc("DLG_FOLDER",         "([cTitle [, cInitDir]]) --> Selected folder path")
= AddFcFunc("WEBVIEW_INFO",       "() --> JSON {webview2Installed, webview2Version, oleHostReady}")
= AddFcFunc("WEBVIEW_CREATE",     "(nParentHwnd, nLeft, nTop, nW, nH [, cUrl]) --> hWebView")
= AddFcFunc("WEBVIEW_NAVIGATE",   "(hWv, cUrl) --> .T./.F.")
= AddFcFunc("WEBVIEW_SETHTML",    "(hWv, cHtml) --> .T./.F.")
= AddFcFunc("WEBVIEW_EXECJS",     "(hWv, cJsCode) --> String return value")
= AddFcFunc("WEBVIEW_MOVE",       "(hWv, nLeft, nTop, nW, nH [, lVisible]) --> .T./.F.")
= AddFcFunc("WEBVIEW_DESTROY",    "([hWv]) --> .T./.F.")
= AddFcFunc("RAWPRINT_SEND",      "(cPrinterName, cRawBytes [, cDocName]) --> Bytes written or -1")
= AddFcFunc("RAWPRINT_LASTERROR", "() --> Last raw spooler error message")
= AddFcFunc("SERIAL_LIST",        "() --> JSON array of COM ports")
= AddFcFunc("SERIAL_OPEN",        "(cPort [, nBaud [, nDataBits [, cParity [, nStopBits [, nTimeoutMs]]]]]) --> hSerial")
= AddFcFunc("SERIAL_WRITE",       "(hSerial, cBytes) --> Bytes written or -1")
= AddFcFunc("SERIAL_READ",        "(hSerial [, nMaxBytes]) --> Read byte string")
= AddFcFunc("SERIAL_CLOSE",       "([hSerial]) --> .T./.F.")
= AddFcFunc("WATCH_START",        "(cFolderPath [, lSubtree [, nFilter]]) --> hWatch")
= AddFcFunc("WATCH_POLL",         "(hWatch) --> JSON array [{action,file}]")
= AddFcFunc("WATCH_STOP",         "([hWatch]) --> .T./.F.")
= AddFcFunc("IMG_INFO",           "(cPath) --> JSON {valid,width,height,frames,dpiX,dpiY,bytes}")
= AddFcFunc("IMG_RESIZE",         "(cInPath, cOutPath, nW, nH [, lKeepAspect]) --> .T./.F.")
= AddFcFunc("IMG_CONVERT",        "(cInPath, cOutPath) --> .T./.F.")
= AddFcFunc("IMG_CROP",           "(cInPath, cOutPath, nX, nY, nW, nH) --> .T./.F.")

* --- O(1) HashMap, UTC/Timezone DateTime, 2FA TOTP & Credential Vault (24) ---
= AddFcFunc("MAP_CREATE",         "() --> hMap")
= AddFcFunc("MAP_SET",            "(hMap, cKey, cVal) --> .T./.F.")
= AddFcFunc("MAP_GET",            "(hMap, cKey [, cDefault]) --> Value string")
= AddFcFunc("MAP_HAS",            "(hMap, cKey) --> .T./.F.")
= AddFcFunc("MAP_DEL",            "(hMap, cKey) --> .T./.F.")
= AddFcFunc("MAP_COUNT",          "(hMap) --> Key count")
= AddFcFunc("MAP_KEYS",           "(hMap) --> JSON array of keys")
= AddFcFunc("MAP_CLEAR",          "(hMap) --> .T./.F.")
= AddFcFunc("MAP_TOJSON",         "(hMap) --> JSON object string")
= AddFcFunc("MAP_FROMJSON",       "(hMap, cJsonObj) --> Loaded count")
= AddFcFunc("MAP_FREE",           "([hMap]) --> .T./.F.")
= AddFcFunc("DT_NOWUTC_MS",       "() --> Unix epoch milliseconds")
= AddFcFunc("DT_FORMAT_ISO",      "([nUnixMs [, lLocal]]) --> ISO-8601 string with ms")
= AddFcFunc("DT_PARSE_ISO",       "(cIsoStr) --> Unix epoch ms or -1")
= AddFcFunc("DT_TO_TZ",           "(nUnixMs, nOffsetMin) --> ISO-8601 in target timezone")
= AddFcFunc("DT_TZOFFSET",        "() --> Local UTC offset minutes")
= AddFcFunc("TICK_MS",            "() --> High-resolution monotonic millisecond timer")
= AddFcFunc("TOTP_SECRET",        "([nBytes]) --> Base32 CSPRNG secret")
= AddFcFunc("TOTP_URI",           "(cSecretB32, cAccount, cIssuer [, nDigits [, nPeriod]]) --> otpauth URI")
= AddFcFunc("TOTP_CODE",          "(cSecretB32 [, nUnixSec [, nPeriod [, nDigits [, cAlgo]]]]) --> 6-digit code")
= AddFcFunc("TOTP_VERIFY",        "(cSecretB32, cCode [, nWindow [, nUnixSec [, nPeriod [, nDigits]]]]) --> .T./.F.")
= AddFcFunc("CRED_SET",           "(cTarget, cUser, cSecret [, nPersist]) --> .T./.F.")
= AddFcFunc("CRED_GET",           "(cTarget) --> JSON {found,user,secret}")
= AddFcFunc("CRED_DEL",           "(cTarget) --> .T./.F.")

* --- Win32 System, Registry, INI, Network, Process, Printer, Service & Window Suite (47) ---
= AddFcFunc("WIN32_LASTERROR",     "() --> Last Win32 module error string")
= AddFcFunc("REG_GET",             "(cRoot, cSubKey, cVal [, vDefault [, l64Bit]]) --> Value or default")
= AddFcFunc("REG_SET",             "(cRoot, cSubKey, cVal, vValue [, cType [, l64Bit]]) --> .T./.F.")
= AddFcFunc("REG_DEL",             "(cRoot, cSubKey [, cVal [, l64Bit]]) --> .T./.F.")
= AddFcFunc("REG_ENUM",            "(cRoot, cSubKey [, lValues [, l64Bit]]) --> JSON {keys,values}")
= AddFcFunc("INI_GET",             "(cIniPath, cSection, cKey [, cDefault]) --> Value string")
= AddFcFunc("INI_SET",             "(cIniPath, cSection, cKey [, cVal]) --> .T./.F.")
= AddFcFunc("INI_SECTIONS",        "(cIniPath) --> JSON array of section names")
= AddFcFunc("NET_PING",            "(cHost [, nTimeoutMs [, nCount]]) --> JSON {ok,ip,rttMs,avgMs,ttl}")
= AddFcFunc("NET_ADAPTERS",        "() --> JSON array of NICs, MAC, IPv4, IPv6, gateways")
= AddFcFunc("NET_ISONLINE",        "() --> .T. if network connection is active")
= AddFcFunc("NET_MAPDRIVE",        "(cDrive, cUnc [, cUser [, cPwd [, lPersist]]]) --> .T./.F.")
= AddFcFunc("NET_UNMAPDRIVE",      "(cDriveOrUnc [, lForce [, lUpdateProfile]]) --> .T./.F.")
= AddFcFunc("NET_GETUNC",          "(cLocalPathOrDrive) --> UNC \\server\share path")
= AddFcFunc("PROC_RUN",            "(cExe [, cArgs [, cDir [, lHide [, nTimeoutMs]]]]) --> JSON {ok,exitCode,output}")
= AddFcFunc("PROC_SHELL",          "(cFileOrUrl [, cArgs [, cVerb [, cDir [, nShow]]]]) --> .T./.F.")
= AddFcFunc("PROC_LIST",           "([cFilter]) --> JSON array [{pid,ppid,threads,name}]")
= AddFcFunc("PROC_KILL",           "(nPid [, nExitCode]) --> .T./.F.")
= AddFcFunc("PROC_ISADMIN",        "() --> .T. if running elevated as Administrator")
= AddFcFunc("PROC_ISWOW64",        "() --> .T. on 64-bit Windows")
= AddFcFunc("PROC_CMDLINE",        "() --> JSON array of command-line arguments")
= AddFcFunc("APP_MUTEX",           "(cName [, lRelease]) --> .T. if primary instance acquired")
= AddFcFunc("PRINTER_GETDEFAULT",  "() --> Default Windows printer name")
= AddFcFunc("PRINTER_SETDEFAULT",  "(cPrinterName) --> .T./.F.")
= AddFcFunc("PRINTER_LIST",        "() --> JSON array of installed printers")
= AddFcFunc("PRINTER_JOBS",        "(cPrinterName) --> JSON array of spooler jobs")
= AddFcFunc("SVC_LIST",            "([cMachine]) --> JSON array of Windows services")
= AddFcFunc("SVC_STATUS",          "(cServiceName [, cMachine]) --> RUNNING/STOPPED/...")
= AddFcFunc("SVC_START",           "(cServiceName [, nWaitMs [, cMachine]]) --> .T./.F.")
= AddFcFunc("SVC_STOP",            "(cServiceName [, nWaitMs [, cMachine]]) --> .T./.F.")
= AddFcFunc("FILE_VERSIONINFO",    "(cExeOrDllPath) --> JSON version metadata")
= AddFcFunc("SHELL_ASSOC",         "(cExtOrFile [, cVerb]) --> Associated executable path")
= AddFcFunc("SHELL_RECYCLE",       "(cPath [, lConfirm]) --> .T. if moved to Recycle Bin")
= AddFcFunc("SHELL_UNIQUENAME",    "(cTargetPath) --> Non-colliding unique path")
= AddFcFunc("SYS_DISKSPACE",       "([cDriveOrPath]) --> JSON {freeBytes,totalBytes,freeGB,totalGB}")
= AddFcFunc("SYS_INFO",            "() --> JSON {computer,user,upn,arch,cpuCores,totalRamMB,uptimeMs}")
= AddFcFunc("SYS_IDLEMS",          "() --> Milliseconds since last keyboard/mouse input")
= AddFcFunc("SYS_LOCKWORKSTATION", "() --> .T. if workstation locked")
= AddFcFunc("PWR_STATUS",          "() --> JSON {acLine,batteryPct,charging,batterySaver}")
= AddFcFunc("PWR_KEEPALIVE",       "([lEnable [, lKeepDisplay]]) --> .T./.F.")
= AddFcFunc("MON_LIST",            "([nHwnd]) --> JSON array of display monitors")
= AddFcFunc("WIN_SETALPHA",        "(nHwnd, nAlpha0To255) --> .T./.F.")
= AddFcFunc("WIN_DARKTITLE",       "(nHwnd [, lEnable]) --> .T./.F. (Win10/11 dark title bar)")
= AddFcFunc("WIN_FLASH",           "(nHwnd [, nCount [, nFlags]]) --> .T./.F.")
= AddFcFunc("KBD_GETLAYOUT",       "() --> JSON {klid,langId}")
= AddFcFunc("KBD_SETLAYOUT",       "(cKlidHex) --> .T./.F.")
= AddFcFunc("KBD_KEYSTATE",        "(nVirtualKey [, lToggle]) --> .T./.F.")

* --- FoxPlus.prg Public Helpers (14) ---
= AddFcFunc("FoxPlus_OptimizeMemory", "(tnFgMaxMB, tnBgMaxMB) --> Configured SYS(3050,1) byte cap", "M")
= AddFcFunc("FoxPlus_BindForm",       "(toForm) --> .T. if Unicode & GIF watchers bound to Form", "M")
= AddFcFunc("FoxPlus_BindControl",    "(toCtrl) --> .T. if Unicode watcher bound to TextBox/EditBox", "M")
= AddFcFunc("FoxPlus_Shutdown",       "() --> .T. (cleanly shuts down FoxPlusManager & FLL)", "M")
= AddFcFunc("FoxPlus_RunVfpAsync",    "(tcVfpCode [, tvCallbackObjOrFn [, tcFinishMethod [, tcProgMethod [, tnTimeoutMs]]]]) --> nTaskId", "M")
= AddFcFunc("FoxPlus_SetAutoFlush",   "(tnIntervalMs) --> Previous auto-flush interval", "M")
= AddFcFunc("FoxPlus_SafeUse",        "(tcDbfPath [, tcAlias [, tlExclusive [, tlNoBackup [, tcOutRepairLog]]]]) --> .T./.F.", "M")
= AddFcFunc("FoxPlus_ReportToPng",    "(tcFrxPath, tcOutPngPath [, tnPageNo [, tcAlias]]) --> .T. / .F.", "M")
= AddFcFunc("FoxPlus_SetAnimGif",     "(toCtrl, tcGifPath [, tnIconSize [, tnAlign]]) --> nSlotId", "M")
= AddFcFunc("FoxPlus_PlayAnimGif",    "(toCtrl, tlPlay) --> .T. / .F.", "M")
= AddFcFunc("FoxPlus_Params",         "() --> New FoxPlusParamBag (>26 LPARAMETERS bag)", "M")
= AddFcFunc("FoxPlus_ExecLargeCode",  "(tcUtf8Code) --> Result of executing >8 KB script dynamically", "M")
= AddFcFunc("FoxPlus_AuditPrgLimits", "(tcPrgPath) --> Report of VFP 9 limits found in PRG", "M")
= AddFcFunc("FoxPlus_OpenBigDbf",     "(tcFolder, tcBaseName, tcFieldsSpec [, tnMaxPartBytes]) --> FoxPlusBigDbf object", "M")

USE IN SELECT("__foxp_fc")
SET DELETED &lcOldDeleted
SELECT (m.lnOldArea)
RETURN .T.


* ----------------------------------------------------------------------------
* Helper Procedures
* ----------------------------------------------------------------------------
FUNCTION AddFcFunc(tcName, tcTip, tcCase)
    LOCAL lcCase
    lcCase = EVL(m.tcCase, "U")
    APPEND BLANK IN __foxp_fc
    REPLACE TYPE      WITH "F", ;
            ABBREV    WITH PADR(UPPER(m.tcName), 24), ;
            EXPANDED  WITH PADR(m.tcName, 26), ;
            CMD       WITH "", ;
            TIP       WITH m.tcTip, ;
            CASE      WITH m.lcCase, ;
            SAVE      WITH .T., ;
            TIMESTAMP WITH DATETIME(), ;
            UNIQUEID  WITH SYS(2015), ;
            USER      WITH "FOXPLUS" ;
        IN __foxp_fc
    RETURN .T.
ENDFUNC

FUNCTION AddFcCmd(tcExpanded, tcTip)
    APPEND BLANK IN __foxp_fc
    REPLACE TYPE      WITH "C", ;
            ABBREV    WITH "", ;
            EXPANDED  WITH PADR(m.tcExpanded, 26), ;
            CMD       WITH "", ;
            TIP       WITH m.tcTip, ;
            CASE      WITH "U", ;
            SAVE      WITH .T., ;
            TIMESTAMP WITH DATETIME(), ;
            UNIQUEID  WITH SYS(2015), ;
            USER      WITH "FOXPLUS" ;
        IN __foxp_fc
    RETURN .T.
ENDFUNC

FUNCTION AddFcScript(tcName, tcData)
    APPEND BLANK IN __foxp_fc
    REPLACE TYPE      WITH "S", ;
            ABBREV    WITH PADR(m.tcName, 24), ;
            EXPANDED  WITH "", ;
            CMD       WITH "", ;
            DATA      WITH m.tcData, ;
            CASE      WITH "M", ;
            SAVE      WITH .T., ;
            TIMESTAMP WITH DATETIME(), ;
            UNIQUEID  WITH SYS(2015), ;
            USER      WITH "FOXPLUS" ;
        IN __foxp_fc
    RETURN .T.
ENDFUNC

FUNCTION AddFcTrigger(tcTrigger, tcTip)
    APPEND BLANK IN __foxp_fc
    REPLACE TYPE      WITH "U", ;
            ABBREV    WITH PADR(UPPER(m.tcTrigger), 24), ;
            EXPANDED  WITH PADR(m.tcTrigger, 26), ;
            CMD       WITH "{foxpmenu}", ;
            TIP       WITH m.tcTip, ;
            CASE      WITH "U", ;
            SAVE      WITH .T., ;
            TIMESTAMP WITH DATETIME(), ;
            UNIQUEID  WITH SYS(2015), ;
            USER      WITH "FOXPLUS" ;
        IN __foxp_fc
    RETURN .T.
ENDFUNC
