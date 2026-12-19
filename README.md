# FoxPlus 0.1 (Beta) — Zero-API Unicode UI, Office/PDF, Networking, Hardware, 64-Bit Sidecar, Security & VFP9 Runtime Engine

> [!NOTE]
> **Beta Release:** `FoxPlus.fll` is a **Beta** version. Without a licence file it is a trial that ends **90 days** after the FLL was built. A valid licence does not expire with the build.

`FoxPlus` upgrades unmodified **Microsoft 32-Bit xBase** (`09.00.0000.7423`) with a single drop-in `.fll`:

- **End-User HTML Help Guide (with examples & outputs):** Open [`FoxPlus_Help.html`](./FoxPlus_Help.html) in any browser.
- **46 Per-Feature Runnable Sample PRGs (including 4 GB & 10 GB DBF test generators):** See [`samples/README.md`](./samples/README.md) (`DO samples\run_all_samples.prg`).
- **Interactive VFP 9 Demo Form:** Run `DO demo_unicode.prg` in 32-Bit xBase.

> [!WARNING]
> **Legal Disclaimer & Mandatory Testing Notice:** `FoxPlus` is provided **"AS IS"** without warranty. The author/developer is **not responsible for any data loss, table/file corruption, downtime, or issues** arising from using this utility. **Application developers must maintain verified backups and thoroughly test all used functionalities in a staging/QA environment before moving their application into production.** See [Section 5](#5-legal-disclaimer-limitation-of-liability--production-testing-requirement) and [`DISCLAIMER.txt`](./DISCLAIMER.txt).

---

## 1. Zero-API Default Activation (`SET LIBRARY TO` Only!)

Copy **`FoxPlus.fll`** into your project folder and add **one line** in `main.prg`:

```foxpro
SET LIBRARY TO FoxPlus.fll ADDITIVE

* Standard FoxPro syntax works natively after FoxPlus.fll is loaded:
SET UNICODE OFF          && or SYS(5001, 0) / FOXP_CONFIG("unicode", 0)
? SET("UNICODE")         && "OFF"
SET UNICODE ON           && or SYS(5001, 1) / FOXP_CONFIG("unicode", 1)

SET LARGEDBF ON          && Default ON: native USE/APPEND/REPLACE/RLOCK up to 4 GB (.DBF/.FPT/.CDX)
? SET("LARGEDBF")        && "ON" (or SET LARGEDBF OFF / SYS(5002, 0))

SET PROTECTION ON        && Default ON: anti-hook IAT PAGE_READONLY guard + auto-seals BUILD EXE
? SET("PROTECTION")      && "ON" (or SET PROTECTION OFF / SYS(5003, 0))

DBF_CRYPT_KEY("MySecretPass", "C:\MyApp\Data")
SET DBF ENCRYPTION ON    && Default OFF: transparent AES-256-CTR for .DBF/.FPT/.CDX/.IDX in project folder
? SET("DBF ENCRYPTION")  && "ON" (supports ON / OFF / ALL, or SYS(5090))
```

As soon as `FoxPlus.fll` loads into memory (`CALLONLOAD`), native 32-Bit xBase functionality upgrades **automatically by default** (no `.prg` wrapper or separate API calls required):

1. **Default UTF-8 Unicode UI:** Standard `TextBox`, `EditBox`, `Label`, `Grid`, `Header`, `CommandButton`, `CheckBox`, `ComboBox`, Form `Caption`, and `DEFINE WINDOW` titles render and edit UTF-8 Unicode natively (leaving `Numeric`, `Currency`, `Date`, and `Logical` controls untouched).
2. **Screen-Centered Rich HTML `MESSAGEBOX()`:** Every `MESSAGEBOX()` displays dead-center of the screen and automatically renders `<b>bold</b>`, `<i>italic</i>`, `<u>underline</u>`, `<s>strike</s>`, `<color=#RRGGBB>color</color>`, `<br>`, and UTF-8 Unicode!
3. **Automatic Anti-Hook Guard, `SET PROTECTION ON/OFF` & `VerifyProtection()`:** Locks IAT thunks to `PAGE_READONLY`, monitors Win32 API prologues against inline detours, automatically seals `.EXE`s created by `BUILD EXE` when `SET PROTECTION ON` (embedding the 64-byte `FOXP_SEAL_V1` HMAC-SHA256 in PE header slack so `.EXE` execution stays 100% intact), and verifies seals via `VerifyProtection("c:\temp\test.exe")`!
3. **Default Unicode `.FRX` Reporting:** `REPORT FORM ... PREVIEW / TO PRINTER` renders UTF-8 in both `SET REPORTBEHAVIOR 80` and `90` (including multi-line *Stretch with overflow*).
4. **Default Animated GIFs:** Standard `Image.Picture = "*.gif"` and `CommandButton.Picture = "*.gif"` animate smoothly via alpha-blended GDI+.
5. **Default Native Unicode File, Folder & Clipboard Commands:** `FILE()`, `DIRECTORY()`, `STRTOFILE()`, `FILETOSTR()`, `ADIR()`, `MD`, `RD`, `COPY FILE`, `RENAME`, `ERASE`, `FULLPATH()`, and `_CLIPTEXT` work natively on UTF-8 paths and `>260`-character paths.
6. **Default `>2 GB` (`2 GB – 4 GB`) Native `.DBF`/`.FPT`/`.CDX` (`SET LARGEDBF ON/OFF`):** Bridges 32-bit file pointer APIs to 64-bit `SetFilePointerEx`, upgrades unsigned 4 GB capacity handling in `.DBF`/`.FPT`/`.CDX` I/O, and shifts shared lock offsets by `+1 TB` so standard `USE`, `APPEND BLANK`, `REPLACE`, `RLOCK()`, `FLUSH`, and `USE` operate cleanly up to **4 GB (`4,294,967,294` bytes) per file** on both 32-bit and 64-bit Windows (with optional `FOXP_LAA` 4 GB RAM). Use `LF_*` (Exabytes) or `SQLX_*` (281 TB) when exceeding 4 GB.
6a. **Optional Automatic 64-Bit >4 GB DBF Routing (`SYS(5088)` / `SYS(5089)`):** Off by default (`SYS(5088) = 0`). Turn it on with `SYS(5088, 2)` before compiling or building, and again at program start (covers `BUILD EXE`/`APP`/`PROJECT` and `COMPILE FORM`/`CLASSLIB` with zero `.PJX` FLL symbol dependencies and native fallback before `SET LIBRARY`). While it is off, native tables stop growing at 4 GB (error `1103`), and a table already over 4 GB must be opened with `USEX` (plain `USE` gives error `1103`). When it is on, code compiled while `FoxPlus.fll` is loaded automatically routes `USE` (`&macro` included), `USE IN`, `BROWSE`/`EDIT`/`CHANGE`, `SCAN ... ENDSCAN`, `;` multi-line statements, `GO`/`GOTO`, `SKIP`, `SEEK`, `LOCATE`, `CONTINUE`, `APPEND BLANK`, `INSERT INTO`, `REPLACE`, `DELETE`, `RECALL`, `COUNT`, `SUM`, `AVERAGE`, `CALCULATE`, SQL `SELECT`/`UPDATE`/`DELETE FROM`, `COPY TO`, `APPEND FROM`, `PACK`, `ZAP`, `INDEX ON ... TAG`, `REINDEX`, `SET ORDER/FILTER/RELATION/KEY`, `CLOSE TABLES/ALL/DATABASES`, and 39 table/index metadata functions (`RECCOUNT()`, `RECNO()`, `EOF()`, `BOF()`, `FOUND()`, `DBF()`, `TAG()`, `KEY()`, `CURVAL()`, etc.) to DBFX when a table's `.DBF` or `.FPT` is **≥ 3994 MB (3.9 GB)**, while smaller tables run natively. `LIST`/`DISPLAY`, `SORT TO`, `TOTAL TO`, `EXPORT TO`, `REPORT FORM`, `LABEL FORM` and `BLANK` also run on >4 GB DBFX aliases and read every row, not only the 64-row window. Configure with `SYS(5088, 0|1|2)` / `FOXP_CONFIG("autoUseX", ...)`, change the threshold via `SYS(5089, nMB)`, or inspect files with `DBFX_ISLARGE(cTable)`. See `samples\46_auto_use_over_4gb.prg`.
7. **Default Runtime Stability Fixes:** Real Windows 10/11 build in native `OS()` and `OS(5)`, automatic transient Defender/SMB/Clipboard retry loops (`CreateFile`, `DeleteFile`, `MoveFile`, `CopyFile`, `_mkdir`, `_rmdir`, `LockFile`, `OpenClipboard`, `StgCreateDocfile`), `SYS(3050)` RAM cap, and `SYS(1104)` working-set purge.
8. **Transparent Runtime DBF Encryption (`SET DBF ENCRYPTION ON/OFF/ALL`):** Encrypts `.DBF`, `.FPT`, `.CDX`, and `.IDX` files **only** inside configured project folder(s) using AES-256-CTR with PBKDF2-HMAC-SHA256 (100,000 iterations) and HMAC-SHA256 key verification (`FXPE` 64-byte header), leaving `foxuser.dbf/.fpt`, non-table files, and tables outside the project folder untouched. Use `DBF_CRYPT_ENCRYPT()` for first-time encryption, `ON` to encrypt new tables and open encrypted ones transparently, `ALL` to auto-encrypt any plain `.dbf`/`.fpt`/`.cdx`/`.idx` opened in the project folder, and `OFF` (which prompts to decrypt existing encrypted tables). Without `FoxPlus.fll` loaded (or with the wrong key), VFP rejects encrypted tables with Error 15 (*Not a table*).

---

## 2. Quick Feature Examples

### Rich HTML `MESSAGEBOX()` (`<b>`, `<i>`, `<u>`, `<color>`)
```foxpro
lnAns = MESSAGEBOX("<b>Bold</b> • <i>Italic</i> • <u>Underline</u><br>" + ;
                   "<color=#D93025><b>Total: ₹ 48,500.00</b></color> (नमस्ते • 中文)", ;
                   4 + 32, "Confirm Order")
```

### Native ZIP / UNZIP with Password Protection & Progress Method Callback
```foxpro
* Create password-protected .zip with function or object progress callback:
ZIP_CREATE("backup.zip", "C:\App\Data", "MyZipPass#1", "OnZipProgress")
ZIP_ADD("backup.zip", "config.ini", "cfg.ini", "MyZipPass#1")
? ZIP_LIST("backup.zip")                                               && JSON list (includes "encrypted":true)
? UNZIP_FILE("backup.zip", "cfg.ini", "MyZipPass#1")                   && Extract single file to memory
UNZIP_TO("backup.zip", "C:\Restore", "MyZipPass#1", oForm, "OnProg")   && Extract with object progress method
lcZ = ZIP_STR(lcLargeText)                                             && In-memory Deflate -> UNZIP_STR(lcZ)
```

### Bidirectional UTF-8 JSON Engine (`JSON()`)
```foxpro
* 1) JSON String or .json File Path -> Live VFP Object (Empty + Collection):
loOrder = JSON('{"orderId":101,"customer":"नमस्ते","active":true,"items":["A","B"]}')
? loOrder.orderId, loOrder.customer, loOrder.items.Item(1)

* 2) VFP Object -> JSON String (and optional UTF-8 .json File output):
loOrder.customer = "ગુજરાતી • 中文"
lcPrettyJson = JSON(loOrder, "C:\Temp\order.json", .T.)

* 3) .json File Path -> Live VFP Object:
loLoaded = JSON("C:\Temp\order.json")
```

### Multi-Threading with Automatic Progress & Finish Method Callbacks (`MT_*`)
```foxpro
* Automatically calls loHandler.OnProgress(nId, nPct, cState) and loHandler.OnFinish(nId, cState, cResult, cErr)!
lnTask = MT_HASHFILE("D:\huge_backup.zip", loHandler, "OnFinish", "OnProgress")
lnJob  = FoxPlus_RunVfpAsync("RETURN 'Done on PID ' + TRANSFORM(_VFP.ProcessId)", 15000, loHandler, "OnFinish", "OnProgress")
```

### All SHA, SHA-3, MD5, CRC32 & HMAC Hashes (`HASH_*` / `HMAC_*`)
```foxpro
? HASH_STR("abc", "SHA256")                      && MD5, SHA1, SHA256, SHA384, SHA512,
? HASH_STR("abc", "SHA3-256")                    && SHA3-256, SHA3-384, SHA3-512, CRC32
? HASH_FILE("D:\big_backup.zip", "SHA512")       && Streams >4 GB files in 1 MB chunks
? HMAC_STR("payload", "secret_key", "SHA256")    && Keyed HMAC for APIs & webhooks
```

### Symmetric, Raw AES, Asymmetric RSA & Windows DPAPI Encryption
```foxpro
* 1) Authenticated Password Encryption (AES-256-GCM, AES-256-CBC, AES-128-CBC,
*    AES-256-CTR, CHACHA20-POLY1305, 3DES-CBC, RC4):
lcEnc = ENC_STR("Confidential नमस्ते", "StrongPass!", "AES-256-GCM")
? DEC_STR(lcEnc, "StrongPass!")
ENC_FILE("data.dbf", "data.dbf.enc", "StrongPass!", "AES-256-GCM")
DEC_FILE("data.dbf.enc", "data_out.dbf", "StrongPass!")

* 2) Asymmetric RSA-2048 / 4096 Encrypt, Decrypt, Sign & Verify:
lcKeys = RSA_KEYGEN(2048)
lcCt   = RSA_ENCRYPT("Secret Key", lcKeys)
? RSA_DECRYPT(lcCt, lcKeys)
lcSig  = RSA_SIGN("Invoice#101", lcKeys)
? RSA_VERIFY("Invoice#101", lcSig, lcKeys)       && .T.

* 3) Windows DPAPI Secret Protection:
lcBlob = DPAPI_PROTECT("Pwd=SuperSecret;")
? DPAPI_UNPROTECT(lcBlob)
```

### Transparent Runtime DBF Encryption (`SET DBF ENCRYPTION` / `DBF_CRYPT_*`)
```foxpro
* 1) First-time encryption of existing tables inside project folder (DBF+FPT+CDX+IDX only):
? DBF_CRYPT_ENCRYPT("C:\MyApp\Data", "MyVaultPass#1")

* 2) Configure session key & project folder, then enable transparent runtime encryption:
? DBF_CRYPT_KEY("MyVaultPass#1", "C:\MyApp\Data")
SET DBF ENCRYPTION ON          && New tables created encrypted; existing encrypted tables open seamlessly
? SET("DBF ENCRYPTION"), DBF_CRYPT_STATUS(), DBF_CRYPT_ISENCRYPTED("C:\MyApp\Data\cust.dbf")

* 3) Auto-encrypt any plain DBF/FPT/CDX/IDX opened inside C:\MyApp\Data:
SET DBF ENCRYPTION ALL
USE C:\MyApp\Data\legacy.dbf   && Automatically encrypted in place on open!

* 4) Turn OFF (interactive prompt asks Yes=decrypt existing, No=keep encrypted, Cancel=stay ON):
SET DBF ENCRYPTION OFF
* Or programmatically without prompt: nOffAction = 1 (decrypt all) or 2 (keep encrypted):
= SET_DBF_ENCRYPTION("OFF", 1)
? DBF_CRYPT_DECRYPT("C:\MyApp\Data\cust.dbf", "MyVaultPass#1")
```

### Prepared `.EXE` Protection & Digital File/EXE Signing (`.PFX` or Windows Store)
```foxpro
* 1) With SET PROTECTION ON (default), BUILD EXE automatically seals your compiled .EXE:
SET PROTECTION ON
BUILD EXE "C:\Temp\test.exe" FROM MyProj.pjx
? VerifyProtection("C:\Temp\test.exe")           && .T. (.F. if tampered or unsealed)
? VerifyProtection("C:\Temp\test.exe", "", .T.)  && Detailed JSON report
? PROTECT_STATUS()

* 2) Sign .EXE/.DLL/.MSI/.PS1 (embedded Authenticode) OR any file (.dbf/.pdf/.txt/.zip -> detached .p7s):
? CERT_LIST("MY", "CurrentUser", .T.)
? SIGN_FILE("MyApp.exe", "D:\Certs\codesign.pfx", "PfxPassword", "http://timestamp.digicert.com")
? SIGN_FILE("MyApp.exe", "My Company Name", "CurrentUser", "http://timestamp.digicert.com")
? SIGN_FILE("ledger.dbf", "My Company Name", "CurrentUser")
? SIGN_VERIFY("MyApp.exe")
? SIGN_VERIFY("ledger.dbf")
* 5) Direct in-process .NET Framework 4.x DLL calls with ZERO COM registration / ZERO regasm:
loCalc = DOTNET_CREATE("C:\Libs\MyBilling.dll", "MyBilling.InvoiceCalc")
? loCalc.CalculateTotal(1000)      && Natural VFP object syntax: myObject.MyDotNetFunction()
loCalc.TaxRate = 12
? DOTNET_TYPE("", "System.Guid").NewGuid().ToString()
```

---

## 3. Complete `FoxPlus.fll` Function Reference

| Module | Exported Functions |
| :--- | :--- |
| **Core, `SYS(5001..5092)` & Config** | `SET UNICODE ON/OFF`, `SET LARGEDBF ON/OFF`, `SET PROTECTION ON/OFF`, `SET DBF ENCRYPTION ON/OFF/ALL`, `SET("UNICODE"\|"LARGEDBF"\|"PROTECTION"\|"DBF ENCRYPTION")`, `SYS(5001..5092 [, vVal])`, `FOXP_CONFIG(cKey [, vVal])`, `FOXP_SYS(nCode [, vVal])`, `FOXP_VERSION()`, `FOXP_OS()`, `FOXP_STATS()`, `FOXP_AUTOIDX([cAlias])`, `FOXP_OPENFILES()`, `FOXP_INIT()`, `FOXP_SETHOOKS()`, `FOXP_UNINIT()` |
| **Precision Math & Env** | `FOXP_ROUND(n, d)`, `FOXP_INT(n)`, `FOXP_FLOOR(n)`, `FOXP_CEIL(n)`, `FOXP_DIV(n1, n2 [, d])`, `FOXP_STR(n [, l [, d]])`, `U8_GETENV(cName)`, `U8_SETENV(cName, cVal)` |
| **Rich MessageBox & UI** | Native `MESSAGEBOX()` HTML hook, `U8_EDIT*` |
| **ZIP & UNZIP** | `ZIP_CREATE(cZip, cSrc [, cPwd [, vProg [, cMethod [, lStore]]]])`, `ZIP_ADD(cZip, cFile [, cEntry [, cPwd [, vProg [, cMethod]]]])`, `UNZIP_TO(cZip, cDir [, cPwd [, vProg [, cMethod]]])`, `UNZIP_FILE(cZip, cEntry [, cPwd])`, `ZIP_LIST(cZip)`, `ZIP_STR(cData)`, `UNZIP_STR(cComp)` |
| **Bidirectional JSON** | `JSON(vJsonOrFileOrObj [, cOutFileOrPretty [, lPretty]])`, `JSON_PARSE(cJson)`, `JSON_STRINGIFY(vVal [, lPretty])`, `JSON_READ(cFile)`, `JSON_WRITE(vVal, cFile [, lPretty])` |
| **Hashes & HMAC** | `HASH_STR(cData [, cAlgo [, lRaw]])`, `HASH_FILE(cPath [, cAlgo [, lRaw]])`, `HMAC_STR(cData, cKey [, cAlgo [, lRaw]])` |
| **Encryption & RSA** | `ENC_STR(cPlain, cPwd [, cAlgo [, lRaw]])`, `DEC_STR(cCipher, cPwd [, lRaw])`, `ENC_FILE(...)`, `DEC_FILE(...)`, `AES_RAW(...)`, `CRYPTO_PBKDF2(...)`, `CRYPTO_RAND(...)`, `RSA_KEYGEN([nBits])`, `RSA_ENCRYPT(...)`, `RSA_DECRYPT(...)`, `RSA_SIGN(...)`, `RSA_VERIFY(...)`, `DPAPI_PROTECT(...)`, `DPAPI_UNPROTECT(...)` |
| **Runtime DBF Encryption** | `SET DBF ENCRYPTION ON\|OFF\|ALL [KEY cPwd]`, `SET("DBF ENCRYPTION")`, `DBF_CRYPT_KEY(cPwd [, cFolder])`, `DBF_CRYPT_FOLDER([cFolder])`, `SET_DBF_ENCRYPTION(cMode [, nOffAction [, cPwd [, cFolder]]])`, `DBF_CRYPT_STATUS()`, `DBF_CRYPT_ENCRYPT(cPath [, cPwd [, lRec]])`, `DBF_CRYPT_DECRYPT(cPath [, cPwd [, lRec]])`, `DBF_CRYPT_ISENCRYPTED(cFile)`, `DBF_CRYPT_LASTERROR()` |
| **Multi-Threading** | `MT_HTTP(..., [oObjOrFn, cFinish, cProgress])`, `MT_EXEC(...)`, `MT_COPYFILE(...)`, `MT_HASHFILE(...)`, `MT_SETCALLBACK(nId, oObjOrFn [, cFinish [, cProgress]])`, `MT_STATUS()`, `MT_PROGRESS()`, `MT_RESULT()`, `MT_WAIT()`, `MT_CANCEL()`, `MT_FREE()`, `FoxPlus_RunVfpAsync(...)` |
| **DBF Guard & Repair** | `DBF_CHECK(cDbf)`, `DBF_REPAIR(cDbf [, lBak])`, `DBF_FLUSHALL()`, `DBF_SETGUARD(lEn)`, `DBF_SMBAUDIT()`, `FoxPlus_SafeUse(...)` |
| **Animated GIF** | Automatic `Image`/`CommandButton` `.Picture = "*.gif"` + `GIF_SPINNER()`, `GIF_INFO()`, `GIF_ATTACH()`, `GIF_PLAY()`, `GIF_DETACH()`, `GIF_STATS()` |
| **Anti-Hook & EXE Seal** | `SET PROTECTION ON/OFF`, `SET("PROTECTION")`, `VerifyProtection([cExe [, cKey [, lJson]]])`, `PROTECT_STATUS()`, `EXE_PROTECT(cExe [, cKey])`, `FOXP_SYS(5003 \| 5004)` |
| **Authenticode Signing** | `CERT_LIST([cStore [, cLoc [, lCodeSign]]])`, `CERT_CREATE_SELFSIGNED(...)`, `CERT_DELETE(cThumb)`, `SIGN_FILE(cFile, cPfxOrCert [, cPwdOrLoc [, cTsUrl [, cHash [, cDesc]]]])`, `SIGN_VERIFY(cFile [, lTrusted])` |
| **Direct `.NET` Bridge** | `DOTNET_CREATE(cDllPath, cClass [, arg1..arg8])` (returns live `myObj.Method()` VFP object — no COM/`regasm`), `DOTNET_TYPE(cDllPath, cClass)`, `DOTNET_CLRVERSION()`, `DOTNET_LASTERROR()` |
| **Large Files & `SQLX`** | `LF_OPEN()`, `LF_SEEK()`, `LF_SIZE()`, `LF_READ()`, `LF_WRITE()`, `LF_CLOSE()`, `SB_*` (`>16 MB`), `SQLX_*` (`>255` cols / `>2 GB`), `U8_INSET()`, `FOXP_LAA()` |
| **>4 GB `.DBF` (`USEX` / `BROWSEX`)** | `USEX`, `CLOSEX`, `GOX`, `GOTOPX`, `GOBOTTOMX`, `SKIPX`, `APPENDX`, `COMMITX`, `DELETEX`, `RECALLX`, `SCANX`/`ENDSCANX`, `BROWSEX`, `RecCountX()`, `RecNoX()`, `BofX()`, `EofX()`, `DBFX_GENROWS()`, `DBFX_BROWSE()`, `DBFX_LOADPAGE()`, auto `USE`/`BROWSE` → `DBFX_AUTOUSE()`, `DBFX_AUTOCLOSE()`, `DBFX_AUTOBROWSE()`, `DBFX_ISLARGE()` |
| **Office `.XLSX` / `.CSV` / `.XML`** | `XLSX_EXPORT()`, `XLSX_SHEETS()`, `XLSX_READJSON()`, `XLSX_IMPORT()`, `CSV_EXPORT()`, `CSV_IMPORT()`, `XML_PARSE()`, `XML_XPATH()`, `XML_TO_JSON()`, `JSON_TO_XML()` |
| **Native PDF & QR/Barcodes** | `PDF_CREATE()`, `PDF_ADDPAGE()`, `PDF_TEXT()`, `PDF_RECT()`, `PDF_LINE()`, `PDF_IMAGE()`, `PDF_SAVE()`, `PDF_CLOSE()`, `PDF_FROM_IMAGE()`, `PDF_INFO()`, `PDF_MERGE()`, `PDF_SPLIT()`, `PDF_WATERMARK()`, `FoxPlus_ReportToPdf()`, `QR_GENERATE()`, `QR_BASE64()`, `BARCODE_GENERATE()` |
| **Mail, HTTP, JWT, WS & REST** | `MAIL_SEND()`, `MAIL_LASTERROR()`, `IMAP_CONNECT()`, `IMAP_CMD()`, `IMAP_CLOSE()`, `HTTP_REQUEST()`, `HTTP_UPLOAD()`, `JWT_SIGN()`, `JWT_VERIFY()`, `JWT_DECODE()`, `WS_CONNECT()`, `WS_SEND()`, `WS_RECV()`, `WS_CLOSE()`, `HTTPSRV_START()`, `HTTPSRV_PORT()`, `HTTPSRV_ROUTE()`, `HTTPSRV_POLL()`, `HTTPSRV_RESPOND()`, `HTTPSRV_STOP()` |
| **Regex, UI, Hardware & Media** | `REGEX_MATCH()`, `REGEX_FIND()`, `REGEX_EXTRACT()`, `REGEX_REPLACE()`, `REGEX_SPLIT()`, `DLG_OPENFILE()`, `DLG_SAVEFILE()`, `DLG_FOLDER()`, `WEBVIEW_*`, `RAWPRINT_*`, `SERIAL_*`, `WATCH_*`, `IMG_*` |
| **Map, DateTime, 2FA & Vault** | `MAP_*` (`O(1)` hash map), `DT_NOWUTC_MS()`, `DT_FORMAT_ISO()`, `DT_PARSE_ISO()`, `DT_TO_TZ()`, `DT_TZOFFSET()`, `TICK_MS()`, `TOTP_SECRET()`, `TOTP_URI()`, `TOTP_CODE()`, `TOTP_VERIFY()`, `CRED_SET()`, `CRED_GET()`, `CRED_DEL()` |
| **Win32 System Suite** | `REG_GET/SET/DEL/ENUM()`, `INI_GET/SET/SECTIONS()`, `NET_PING()`, `NET_ADAPTERS()`, `NET_ISONLINE()`, `NET_MAPDRIVE()`, `NET_UNMAPDRIVE()`, `NET_GETUNC()`, `PROC_RUN()`, `PROC_SHELL()`, `PROC_LIST()`, `PROC_KILL()`, `PROC_ISADMIN()`, `PROC_ISWOW64()`, `PROC_CMDLINE()`, `APP_MUTEX()`, `PRINTER_GETDEFAULT()`, `PRINTER_SETDEFAULT()`, `PRINTER_LIST()`, `PRINTER_JOBS()`, `SVC_LIST()`, `SVC_STATUS()`, `SVC_START()`, `SVC_STOP()`, `FILE_VERSIONINFO()`, `SHELL_ASSOC()`, `SHELL_RECYCLE()`, `SHELL_UNIQUENAME()`, `SYS_DISKSPACE()`, `SYS_INFO()`, `SYS_IDLEMS()`, `SYS_LOCKWORKSTATION()`, `PWR_STATUS()`, `PWR_KEEPALIVE()`, `MON_LIST()`, `WIN_SETALPHA()`, `WIN_DARKTITLE()`, `WIN_FLASH()`, `KBD_GETLAYOUT()`, `KBD_SETLAYOUT()`, `KBD_KEYSTATE()`, `WIN32_LASTERROR()` |

---

## 4. `FoxPlus` Runtime Switches (`SYS(5001..5092)` & `FOXP_CONFIG()`)

Every runtime option can be toggled either by its dedicated `FoxPlus` `SYS(5001..5092)` slot (non-overlapping with VFP 9 native `SYS()` codes or any external range) or by readable key name via `FOXP_CONFIG(cKey [, vVal])`.

| `SYS(5xxx)` | `FOXP_CONFIG()` Key | Default | FoxPlus Capability |
| :--- | :--- | :---: | :--- |
| `SYS(5001)` | `"unicode"` | `1` | Master `SET UNICODE ON/OFF` UTF-8 UI, file I/O, and clipboard switch |
| `SYS(5002)` | `"largeDbf"` | `1` | Master `SET LARGEDBF ON/OFF` switch enabling native 4 GB `.DBF`/`.FPT`/`.CDX` I/O |
| `SYS(5003)` | `"protection"` | `1` | Master `SET PROTECTION ON/OFF` IAT guard & automatic `BUILD EXE` sealing |
| `SYS(5088)` / `SYS(5089)` | `"autoUseX"` / `"autoUseXMB"` | `0 / 3994` | Off by default. When on, auto-route plain FoxPro table commands, `SCAN`, DML, SQL, and metadata functions to 64-bit DBFX when `.DBF`/`.FPT` is ≥ threshold MB (3.9 GB) (`0`=off, `1`=on in VFP only, `2`=on everywhere incl. built EXEs) |
| `SYS(5096)` | `"dbfxScanReadOnly"` | `0` | Off by default. Faster `SCAN` on DBFX tables: skips the check, between batches of rows, for changes made directly in the VFP cursor. FoxPlus-routed `REPLACE` and `DELETE` inside the loop are still saved; **changes made any other way inside the loop (form controls, code compiled without routing) are lost.** Turn it on only around such loops |
| `SYS(5004)` / `SYS(5005)` | `"tamperAction"` / `"largeFileLockReloc"` | `1 / 1` | Security tamper action policy (`0..2`) and `+1 TB` lock relocation for 4 GB tables |
| `SYS(5006)` / `SYS(5007)` | `"versionInfo"` / `"realOsVersion"` | `1 / 1` | Updated `VERSION()` metadata and accurate Windows 10/11 build numbers in `OS()` |
| `SYS(5010)` | `"msgPump"` | Call | Drain Win32 UI messages safely between queued control updates |
| `SYS(5011)` / `SYS(5012)` | `"richMsgTimeoutMs"`, `"richMsgCount"` | `0 / Count` | Auto-dismiss timer (ms) and display counter |
| `SYS(5014)`–`SYS(5017)` | `"showPrintDialog"`, `"showPreviewToolbar"`, `"maxPrintPreview"`, `"previewContextMenu"` | `1 / 1 / 0 / 1` | Report print status dialog, preview toolbar, auto-maximize preview, and shortcut menu |
| `SYS(5018)` / `SYS(5019)` / `SYS(5027)` | `"winStyle"`, `"winExStyle"`, `"saveNegCoords"` | `0 / 0 / 1` | Win32 window style overrides and negative multi-monitor coordinate persistence |
| `SYS(5020)` / `SYS(5021)` | `"maxStringBytes"`, `"maxLineChars"` | `128 MB / 65535` | Extended native >16 MB string cap (up to 1 GB) and editor/parser line limit |
| `SYS(5022)`–`SYS(5026)` | `"syncBufferMem"`, `"purgeCachedMem"`, `"flushAndPurge"`, `"bufferPageCount"`, `"workingSetRetries"` | `1 / 1 / 1 / Pages / 5` | `SYS(3050)` memory ceiling sync, `SYS(1104)` working-set purge, DBF handle flush, buffer page count, and working-set retry cap |
| `SYS(5028)` / `SYS(5029)` | `"fixTextUpper"`, `"fixDeleteComma"` | `1 / 1` | TextBox uppercase safety guard and `DELETE FILE` trailing-comma fix |
| `SYS(5030)`–`SYS(5035)` | `"fileToStrCache"`, `"strToFileCache"`, `"buildExeCache"`, `"copyFileMode"`, `"forceDiskCopy"`, `"closeFailedRead"` | `1 / 1 / 1 / 0 / 1 / 1` | OS file cache hints for `FILETOSTR()`, `STRTOFILE()`, `BUILD EXE`, `COPY FILE` unbuffered/flush mode, and failed-read handle cleanup |
| `SYS(5036)`–`SYS(5052)` | `"closeDelayMs"`, `"retryIntervalMs"`, `"openFileRetries"`..`"stgCreateRetries"` | `0 / 50ms / 5..10` | Automatic AV/Defender/SMB transient lock retries (`CreateFile`, `LockFile`, `DeleteFile`, `MoveFile`, `mkdir`, `rmdir`, `OpenClipboard`, `PACK`, `StgCreateDocfile`) |
| `SYS(5053)`–`SYS(5057)` | `"autoStructCdx"`, `"autoNonStructCdx"`, `"autoStandaloneIdx"`, `"memoFilePath"`, `"checkReportVars"` | `1 / 0 / 0 / Path / 1` | Structural `.CDX` toggle, companion index auto-attach (`FOXP_AUTOIDX()`), `.FPT` path lookup, and report variable check |
| `SYS(5060)`–`SYS(5070)` | `"roundPrecision"`..`"fpIntDecimals"` | `1` / `12` / `15` | High-precision IEEE-754 decimal snapping for `ROUND()`, `INT()`, `FLOOR()`, `CEILING()`, `STR()`, `FOXP_DIV()`, and Datetime rounding |
| `SYS(5071)`–`SYS(5073)` | `"dpiMode"`, `"uacExecLevel"`, `"buildExeLaa"` | `0 / 0 / 0` | Auto-embed DPI awareness (`0..3`), UAC level (`0..3`), and 4 GB `LARGEADDRESSAWARE` during `BUILD EXE` |
| `SYS(5074)`–`SYS(5079)` | `"specialFolder"`, `"utcTime"`, `"handleFilePath"`, `"trackOpenFiles"`, `"callStackDepth"`, `"depPolicy"` | Query / `1` | Unicode special folder paths, UTC ISO-8601 clock, handle-to-path lookup, open-file tracker (`FOXP_OPENFILES()`), call-stack depth, and DEP query |
| `SYS(5080)`–`SYS(5083)` | `"nameTableCount"`, `"nameFromIndex"`, `"indexFromName"`, `"exceptionTitle"` | Query / Text | Name Table Index (`NTI`) inspection and fatal exception dialog title |
| `SYS(5084)`–`SYS(5087)` | `"catchAccessViolation"`, `"catchConsistency"`, `"catchPureCall"`, `"catchBufferOverrun"` | `1` | Top-level structured handlers for Access Violation, Internal Consistency, CRT purecall, and buffer-overrun faults |
| `SYS(5090)`–`SYS(5092)` | `"dbfEncryption"`, `"dbfCryptFolder"`, `"dbfCryptKey"` | `0 / CurDir / ""` | Transparent AES-256-CTR runtime encryption for `.DBF`/`.FPT`/`.CDX`/`.IDX` inside project folder (`0`=OFF, `1`=ON, `2`=ALL), project folder filter (`;`-separated), and session master key |

---

## 5. Legal Disclaimer, Limitation of Liability & Production Testing Requirement

Please review [`DISCLAIMER.txt`](./DISCLAIMER.txt) before using or distributing `FoxPlus`:

1. **Provided "AS IS" (Beta, No Warranty):** `FoxPlus.fll` (Beta, 90-day trial unless licensed), `FoxPlus64.exe`, `FoxPlus.prg`, tools, and sample scripts are provided **"AS IS"** without express or implied warranties of any kind.
2. **No Liability for Data Loss or Issues:** The author/developer is **not responsible** for any data loss, `.DBF`/`.FPT`/`.CDX` or file corruption, printing/hardware errors, security incidents, downtime, lost profits, or any direct/indirect/consequential damages arising from using or being unable to use this utility.
3. **Mandatory Developer Testing & Backups:** Before shipping to production, application developers are solely responsible for maintaining full verified backups and thoroughly testing every feature they use (database I/O, multi-user LAN locking, protected `.EXE` builds, real Excel/PDF files, live email/network endpoints, physical printers/serial ports, and clean target Windows PCs).
4. **First-Time Development-Mode Popup (`TERMS_*`):** When first loaded in the VFP 9 IDE (`vfp9.exe`), `FoxPlus.fll` displays the Terms & Legal Disclaimer dialog and records acceptance date/time (UTC & local) in `HKCU\Software\FoxPlus\TermsAcceptance` and `%LOCALAPPDATA%\FoxPlus\terms_accepted.json` (inspect/re-test via `TERMS_STATUS()`, `TERMS_SHOW([lForce])`, `TERMS_RESET()`). Compiled end-user `.EXE` apps never show this popup.
