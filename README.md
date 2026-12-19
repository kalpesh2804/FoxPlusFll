# FoxPlus 0.2.6.0 (Beta)

**One library file that modernises Visual FoxPro 9.** Load `FoxPlus.fll` and your existing VFP 9 application gets Unicode, tables larger than 2 GB, encryption, JSON, Excel, PDF, email, web, multi-threading, .NET, 64-bit memory and much more.

```foxpro
SET LIBRARY TO FoxPlus.fll ADDITIVE
```

Many features work as soon as that line runs, with the FoxPro commands you already use. The rest are ordinary functions you call when you need them.

| | |
| :--- | :--- |
| **Download** | [Releases](https://github.com/kalpesh2804/FoxPlusFll/releases): signed `FoxPlus.fll` and `FoxPlus64.exe` |
| **Help with sample output** | [`FoxPlus_Help.html`](./FoxPlus_Help.html): download it and open it in any browser |
| **Terms** | [`DISCLAIMER.txt`](./DISCLAIMER.txt) |

> [!WARNING]
> **Beta software, provided "AS IS" without warranty.** Keep verified backups, try it on **copies** of your data first, and test every feature you use before going to production. See [Legal disclaimer](#legal-disclaimer).

> [!NOTE]
> **90-day trial.** Without a licence file, FoxPlus is a trial that ends 90 days after `FoxPlus.fll` was built. With a valid licence there is no 90-day limit.

This repository holds the documentation and releases only. The source code is private. The help file also mentions `samples\*.prg`, `FoxPlus.prg` and `Install_IntelliSense.prg`; those files are not included here.

---

## Contents

- **Start here:** [Getting started](#getting-started) · [What works automatically](#what-works-automatically) · [Feature overview](#feature-overview)
- **Text, screens and reports:** [Unicode](#unicode-text) · [Message boxes](#message-boxes) · [Reports](#unicode-reports) · [Animated GIFs](#animated-gifs) · [Dialogs and web browser](#file-dialogs-and-web-browser)
- **Tables and databases:** [2–4 GB tables](#tables-from-2-gb-to-4-gb) · [Tables over 4 GB](#tables-over-4-gb) · [Table encryption](#table-encryption) · [Check and repair](#table-check-and-repair) · [SQLite](#sqlite) · [64-bit ODBC](#64-bit-odbc)
- **Documents and data formats:** [Excel and CSV](#excel-and-csv) · [PDF](#pdf) · [JSON](#json) · [XML](#xml) · [ZIP](#zip) · [QR codes and barcodes](#qr-codes-and-barcodes) · [Images](#images)
- **Internet:** [HTTP, JWT and WebSocket](#http-jwt-and-websocket) · [Built-in web server](#built-in-web-server) · [Email](#email) · [FTP and SFTP](#ftp-ftps-and-sftp)
- **Security:** [Hashing](#hashing) · [Encryption](#encryption) · [2FA and password vault](#two-factor-codes-and-password-vault) · [EXE protection](#exe-protection) · [Digital signing](#digital-signing)
- **Power tools:** [Multi-threading](#multi-threading) · [.NET](#net-without-com-registration) · [64-bit memory](#64-bit-memory) · [64-bit controls](#64-bit-windows-controls-in-vfp-forms) · [Large strings](#large-strings) · [Large files](#large-files) · [Regex](#regular-expressions) · [Hash maps](#hash-maps) · [Dates and timers](#dates-time-zones-and-timers) · [Base64 and unique IDs](#base64-and-unique-ids) · [Precise maths](#precise-maths)
- **Windows and hardware:** [Windows tools](#windows-tools) · [Receipt printers and serial ports](#receipt-printers-and-serial-ports) · [Folder watcher](#folder-watcher)
- **Reference:** [Status and setup functions](#status-and-setup-functions) · [Settings](#settings-sys50015092-and-foxp_config) · [Licensing and deployment](#licensing-and-deployment) · [Legal disclaimer](#legal-disclaimer)

---

## Getting started

**You need** Windows and Visual FoxPro 9 (made for build `09.00.0000.7423`). Both files are self-contained: no Visual C++ runtime is needed.

1. Download the ZIP from [Releases](https://github.com/kalpesh2804/FoxPlusFll/releases) and unzip it.
2. Copy `FoxPlus.fll` **and** `FoxPlus64.exe` into your application folder.
3. Add one line at the top of `main.prg`:

```foxpro
SET LIBRARY TO FoxPlus.fll ADDITIVE
```

4. Check that it loaded:

```foxpro
? FOXP_VERSION()
? LICENSE_STATUS()      && JSON: shows whether this copy is licensed
```

`FoxPlus64.exe` is a 64-bit helper. These features need it: 64-bit memory, the `DBX_*` SQLite engine, 64-bit ODBC, 64-bit .NET, 64-bit controls, and SFTP with a password.

### How to read the function lists

- `[ ]` marks optional parameters. The first letter gives the type: `c` text, `n` number, `l` logical, `o` object, `v` any type.
- Functions that return lists or details return them as **JSON text**. Turn it into an object with `loResult = JSON(lcText)`.
- The examples use text such as `"नमस्ते • 中文"` to show Unicode. Store it as UTF-8.

---

## What works automatically

You get these by loading the library. Each one can be switched off.

| Feature | What changes | Switch |
| :--- | :--- | :--- |
| **Unicode screens** | TextBox, EditBox, Label, Grid, buttons, captions and the clipboard show and edit UTF-8 text | `SET UNICODE ON/OFF` |
| **Unicode files** | `FILE()`, `STRTOFILE()`, `FILETOSTR()`, `ADIR()`, `COPY FILE`, `RENAME`, `ERASE`, `MD` and `RD` accept Unicode names and paths over 260 characters | `SET UNICODE ON/OFF` |
| **Unicode reports** | Existing `.FRX` reports print and preview UTF-8 text | `SET UNICODE ON/OFF` |
| **Better message boxes** | `MESSAGEBOX()` is centred and understands `<b>`, `<i>`, `<u>` and colours | – |
| **Animated GIFs** | A `.gif` in an Image or CommandButton plays | – |
| **Tables up to 4 GB** | Normal `USE`, `APPEND`, `REPLACE` and `INDEX` work past 2 GB | `SET LARGEDBF ON/OFF` |
| **Tables over 4 GB** | The FoxPlus 64-bit table engine, with `USEX` commands or optional automatic routing | `SYS(5088)`, `SYS(5089)` |
| **Strings over 16 MB** | The VFP string limit rises to 128 MB, and up to 1 GB if you ask | `SYS(5020)` |
| **Automatic retries** | Brief file locks from antivirus, network shares and the clipboard are retried | `SYS(5036)`–`SYS(5052)` |
| **EXE protection** | `BUILD EXE` compresses, encrypts and seals your program | `SET PROTECTION ON/OFF` |
| **Correct Windows version** | `OS()` reports the real Windows 10/11 build | `SYS(5007)` |

Table encryption is **off** until you set a password. See [Table encryption](#table-encryption).

```foxpro
? SET("UNICODE"), SET("LARGEDBF"), SET("PROTECTION"), SET("DBF ENCRYPTION")
SET UNICODE OFF
SET UNICODE ON
```

---

## Feature overview

| I want to… | Use |
| :--- | :--- |
| Show Hindi, Gujarati, Chinese, Arabic or emoji | [Unicode](#unicode-text) |
| Open tables past the 2 GB limit | [2–4 GB tables](#tables-from-2-gb-to-4-gb), [over 4 GB](#tables-over-4-gb) |
| Encrypt `.DBF` files on disk | [`SET DBF ENCRYPTION`](#table-encryption) |
| Create or read Excel files without Office | [`XLSX_*`](#excel-and-csv) |
| Create, merge, split or stamp PDFs | [`PDF_*`](#pdf) |
| Call a REST API or upload a file | [`HTTP_REQUEST`, `HTTP_UPLOAD`](#http-jwt-and-websocket) |
| Receive webhooks inside my application | [`HTTPSRV_*`](#built-in-web-server) |
| Send email with attachments | [`MAIL_SEND`](#email) |
| Run slow work without freezing the screen | [`MT_*`](#multi-threading) |
| Print QR codes, barcodes or receipts | [`QR_*`, `BARCODE_GENERATE`](#qr-codes-and-barcodes), [`RAWPRINT_*`](#receipt-printers-and-serial-ports) |
| Use a .NET DLL without registering it | [`DOTNET_*`](#net-without-com-registration) |
| Use a 64-bit-only ODBC driver | [`ODBCX_*`](#64-bit-odbc) |
| Make my EXE harder to decompile | [`SET PROTECTION`](#exe-protection) |
| Sign an EXE or document | [`SIGN_FILE`](#digital-signing) |
| Read the registry, ping a host or run a program | [Windows tools](#windows-tools) |

---

# Text, screens and reports

## Unicode text

Store UTF-8 text in `C(n) NOCPTRANS` or `M NOCPTRANS` fields. Standard controls, the clipboard and file commands then work with it directly. The `U8_*` functions count **characters**, where `LEN()` and `SUBSTR()` count bytes.

```foxpro
lcText = "你好世界"
? LEN(lcText), U8_LEN(lcText)          && 12 bytes, 4 characters
? U8_SUBSTR(lcText, 2, 2)              && 好世
? U8_TRUNCBYTES("नमस्ते", 10)           && fits a C(10) field without cutting a character in half
STRTOFILE(lcText, "C:\Temp\你好世界.txt", 0)
```

| Function | What it does |
| :--- | :--- |
| `U8_LEN(c)` | Number of characters |
| `U8_SUBSTR(c, nStart [, nLen])`, `U8_LEFT(c, n)`, `U8_RIGHT(c, n)` | Cut text by characters |
| `U8_AT(cFind, cText [, nOccurrence])` | Find text, position in characters |
| `U8_UPPER(c)`, `U8_LOWER(c)` | Change case |
| `U8_TRUNCBYTES(c, nMaxBytes)` | Shorten to a byte limit safely |
| `U8_ISVALID(c)`, `U8_HASUTF8(c)` | Is it valid UTF-8? Does it contain Unicode characters? |
| `U8_INSET(cFind, cList [, cDelim [, lIgnoreCase]])` | Is the value in a delimited list of any length? |
| `U8_FILE(c)`, `U8_STRTOFILE(cData, cPath [, nFlag])`, `U8_FILETOSTR(c)`, `U8_DELFILE(c)` | File functions for Unicode and long paths |
| `U8_SETCLIP(c)`, `U8_GETCLIP()` | Clipboard |
| `U8_GETENV(cName)`, `U8_SETENV(cName, vValue)` | Environment variables |

<details>
<summary><b>Advanced: Unicode edit box functions</b></summary>

FoxPlus normally manages these for you. Use them only to place a Unicode edit box yourself.

| Function | What it does |
| :--- | :--- |
| `U8_EDITATTACH(nFormHwnd, oCtrl, nLeft, nTop, nWidth, nHeight [, nMaxBytes [, nFlags]])` | Put a Unicode editor over a VFP control |
| `U8_EDITSYNC([lForce])`, `U8_EDITHIDE()`, `U8_EDITACTIVE()` | Save, hide or query the attached editor |
| `U8_EDITCREATE(nFormHwnd, nLeft, nTop, nWidth, nHeight [, lMultiline [, cFont [, nSize]]])` | Create a separate edit box |
| `U8_EDITSETTEXT(h, c)`, `U8_EDITGETTEXT([h])`, `U8_EDITGETWIDE([h])` | Set or read its text |
| `U8_EDITMOVE(h, x, y, w, h)`, `U8_EDITDESTROY(h)` | Move or remove it |
| `U8_SENDCHARS(nHwnd, cChars [, lUseQueue])` | Type Unicode characters into a window |

</details>

## Message boxes

Your existing `MESSAGEBOX()` calls are centred on the screen and can use simple HTML tags: `<b>`, `<i>`, `<u>`, `<s>`, `<color=#RRGGBB>` and `<br>`.

```foxpro
lnAns = MESSAGEBOX("<b>Save order?</b><br>" + ;
                   "<color=#D93025><b>Total: ₹ 48,500.00</b></color>", 4 + 32, "Confirm")
```

| Function | What it does |
| :--- | :--- |

## Unicode reports

Existing `.FRX` reports show UTF-8 fields and labels with no changes, in both report engines.

```foxpro
SET REPORTBEHAVIOR 90          && 80 works too
REPORT FORM invoice.frx PREVIEW
```

Settings `SYS(5014)`–`SYS(5017)` control the print dialog, the preview toolbar, a maximised preview and the preview right-click menu.

## Animated GIFs

Set `.Picture` to a `.gif` on any Image or CommandButton and it plays.

```foxpro
GIF_SPINNER("spinner.gif", 28)              && make a "loading" spinner
THISFORM.imgWait.Picture = "spinner.gif"
```

| Function | What it does |
| :--- | :--- |
| `GIF_SPINNER(cOutFile [, nSize [, nRgbColor]])` | Create a transparent spinner GIF. The colour is a number, such as `RGB(25,118,210)` |
| `GIF_INFO(cFile)` | Frames and size, as JSON |
| `GIF_ATTACH(nHwnd, cFile, nX, nY, nW, nH [, nStretch])` | Show a GIF at a position on a window; returns an ID |
| `GIF_MOVE(nId, nX, nY, nW, nH [, lVisible])`, `GIF_PLAY(nId, lPlay)` | Move, pause or resume |
| `GIF_STATS(nId)`, `GIF_DETACH([nId])` | Details; remove one or all |

## File dialogs and web browser

Modern Windows file dialogs in place of `GETFILE()`, and a web page inside your form.

```foxpro
lcFiles = DLG_OPENFILE("Select files", "PDF files|*.pdf|All files|*.*", "C:\Docs", .T.)

hWeb = WEBVIEW_CREATE(THISFORM.HWnd, 10, 10, 440, 200)
WEBVIEW_SETHTML(hWeb, "<h3 id='h'>Hello</h3>")
? WEBVIEW_EXECJS(hWeb, "document.getElementById('h').innerHTML")
WEBVIEW_DESTROY(hWeb)
```

| Function | What it does |
| :--- | :--- |
| `DLG_OPENFILE([cTitle [, cFilter [, cFolder [, lMulti]]]])` | Pick one file, or several separated by a pipe character |
| `DLG_SAVEFILE([cTitle [, cFilter [, cFolder [, cDefaultName]]]])` | Choose where to save |
| `DLG_FOLDER([cTitle [, cFolder]])` | Choose a folder |
| `WEBVIEW_CREATE(nHwnd, nX, nY, nW, nH [, cUrl])` | Show a browser in a form; returns a handle |
| `WEBVIEW_NAVIGATE(h, cUrl)`, `WEBVIEW_SETHTML(h, cHtml)` | Open a page or show your own HTML |
| `WEBVIEW_EXECJS(h, cScript)` | Run JavaScript and get the result |
| `WEBVIEW_MOVE(h, nX, nY, nW, nH [, lVisible])`, `WEBVIEW_DESTROY([h])`, `WEBVIEW_INFO()` | Move, remove, check support |

---

# Tables and databases

## Tables from 2 GB to 4 GB

`SET LARGEDBF` is **ON** by default. Normal FoxPro commands then work on `.DBF`, `.FPT` and `.CDX` files up to 4 GB **each**. No code changes are needed.

```foxpro
? SET("LARGEDBF")                      && ON
USE "D:\Data\ledger_2_3gb.dbf" EXCLUSIVE
APPEND BLANK
REPLACE id WITH "REC23M", notes WITH "Memo past 2 GB"
USE
```

When several PCs share a table over 2 GB, run the same FoxPlus version and settings on **all** of them. Don't mix them with plain VFP 9 programs.

## Tables over 4 GB

FoxPlus has its own 64-bit table engine for `.DBF` and `.FPT` files beyond 4 GB. There are two ways to use it.

### 1. Automatic: keep your existing code

**This is off by default.** To use it, run this before you compile or build, and again when your program starts:

```foxpro
SYS(5088, 2)
```

When a table's `.DBF` or `.FPT` then reaches **3994 MB** (3.9 GB), FoxPlus routes your normal commands to the 64-bit engine. Smaller tables stay with native VFP. Your code must be compiled while `FoxPlus.fll` is loaded.

While automatic routing is off, a native table stops growing at 4 GB: `APPEND` stops with VFP's error 1190 (exclusive) or 1105 (shared), and the table stays readable. A table that is already over 4 GB cannot be opened with plain `USE`; VFP shows "File is over 4 GB. To handle >4 GB files, enable it: SYS(5088, 1)". Turn on `SYS(5088, 1)`, or open it with `USEX`.

| Group | Supported commands |
| :--- | :--- |
| Open and view | `USE`, `BROWSE`, `EDIT`, `CHANGE`, `CLOSE TABLES/ALL/DATABASES` |
| Move and find | `GO`, `SKIP`, `SEEK`, `LOCATE`, `CONTINUE`, `SCAN…ENDSCAN` |
| Change data | `APPEND BLANK`, `INSERT INTO`, `REPLACE`, `DELETE`, `RECALL`, `APPEND FROM`, `COPY TO`, `PACK`, `ZAP` |
| Totals | `COUNT`, `SUM`, `AVERAGE`, `CALCULATE` |
| SQL | `SELECT`, `UPDATE`, `DELETE FROM` |
| Indexes and settings | `INDEX ON … TAG`, `REINDEX`, `SET ORDER`, `SET FILTER`, `SET RELATION`, `SET KEY` |
| Functions | `RECCOUNT()`, `RECNO()`, `EOF()`, `BOF()`, `FOUND()`, `DBF()`, `TAG()`, `KEY()`, `CURVAL()`, `OLDVAL()` and others |

`LIST`/`DISPLAY`, `SORT TO`, `TOTAL TO`, `EXPORT TO`, `REPORT FORM`, `LABEL FORM` and `BLANK` also work on these tables and read every row. For a large report it is still faster to select the rows you need into a cursor first.

**Performance:** see the [benchmark of 2 GB, 3.9 GB and 10 GB tables](benchmarks/README.md), native VFP and DBFX side by side, with the scripts and raw results.

| Setting | Meaning |
| :--- | :--- |
| `SYS(5088, 0)` | Automatic routing off (default) |
| `SYS(5088, 1)` | On while running from VFP, off inside built applications |
| `SYS(5088, 2)` | On everywhere, including built EXEs |
| `SYS(5089, nMB)` | Size at which routing starts (default 3994) |

### 2. Direct: commands ending in X

Like `USE`, `USEX` opens a table **exclusively** unless you add `SHARED` (or `SET EXCLUSIVE OFF` is in effect). If the table is already open exclusively elsewhere, `USEX` stops with error 1705 "File access is denied".

```foxpro
DBFX_CREATE("D:\Big\ledger.dbf", "id I, code C(20), amt N(12,2), note M")
USEX "D:\Big\ledger.dbf" IN 0 ALIAS big PAGE 5000
INDEXX ON id TAG idx_id
APPENDX BLANK
REPLACE id WITH 1001, code WITH "PAST_4GB", amt WITH 9500.25
COMMITX                                && save the row

? SEEKX(1001, "big", "idx_id"), RecCountX("big")
SCANX IN big
    ? big.id, big.code
ENDSCANX

SELECTX code, SUM(amt) AS total FROM big GROUP BY code INTO CURSOR cTotals
BROWSEX IN big TITLE "Ledger"
CLOSEX ALL
```

| Group | Commands |
| :--- | :--- |
| Open, close, view | `USEX`, `CLOSEX`, `BROWSEX` |
| Move | `GOX`, `GOTOX`, `GOTOPX`, `GOBOTTOMX`, `SKIPX`, `SCANX…ENDSCANX` |
| Find | `SEEKX`, `LOCATEX`, `CONTINUEX` |
| Change | `APPENDX`, `REPLACEX`, `DELETEX`, `RECALLX`, `COMMITX`, `SAVEX`, `FLUSHX`, `PACKX`, `ZAPX`, `COPYX` |
| Totals and SQL | `COUNTX`, `SUMX`, `AVERAGEX`, `SELECTX` |
| Index and settings | `INDEXX`, `REINDEXX`, `SET ORDERX`, `SET FILTERX`, `SET RELATIONX`, `SET KEYX` |
| Locks and buffering | `RLOCKX`, `FLOCKX`, `UNLOCKX`, `TABLEUPDATEX`, `TABLEREVERTX` |
| Transactions | `BEGIN TRANSACTIONX`, `END TRANSACTIONX`, `ROLLBACKX` |

Indexes for this engine are kept in an `.XDX` file beside the table. Tags in an existing `.CDX` are copied into it.

<details>
<summary><b>All DBFX functions</b></summary>

The alias is optional and defaults to the current one. Names in brackets do the same thing.

**Open, move and change**

| Function | What it does |
| :--- | :--- |
| `DBFX_CREATE(cPath, cFields [, lSparse])` | Create a table |
| `DBFX_USE(cPath [, cAlias [, nPageSize [, nStartRec [, lInZero [, cMode]]]]])`, `DBFX_CLOSE([vAlias])` | Open, close |
| `DBFX_GOTO(nRec [, cAlias [, lExact]])` | Go to a record; `-1` is the last one |
| `DBFX_SKIP([n [, cAlias]])` | Move by records |
| `DBFX_NEXT([cAlias [, cFor [, cWhile]]])` | Next matching row, for loops |
| `DBFX_APPEND([cAlias])` | Add a row; returns its record number |
| `DBFX_COMMIT([cAlias [, lForce]])` | Save the row |
| `DBFX_DELETE([cAlias [, lRecall]])` | Delete or recall the row |
| `DBFX_RECCOUNT([cAlias])` (`RECCOUNTX`), `DBFX_RECNO([cAlias])` (`RECNOX`) | Row count, current row |
| `DBFX_EOF([cAlias])` (`EOFX`), `DBFX_BOF([cAlias])` (`BOFX`) | End or beginning of table |
| `DBFX_LOADPAGE(nStart, nTarget [, cAlias [, nRows]])` | Load a page of rows |
| `DBFX_BROWSE([cAlias [, cTitle [, lReadOnly [, lNoWait]]]])` | Browse window |
| `DBFX_INFO([cAlias])`, `DBFX_ERROR([cAlias])` | Details as JSON; last error |
| `DBFX_ISLARGE(cTable)` | Would this table be routed automatically? |
| `DBFX_GENROWS(cPath, nRows [, nStart [, lAppend]])` | Fill a table with test rows |
| `DBFX_RECOVER(cPath)` | Recover after a crash |

**Index, search and filter**

| Function | What it does |
| :--- | :--- |
| `DBFX_INDEX(cExpr, cTag [, lDescending [, vUnique [, cAlias [, cFor]]]])`, `DBFX_REINDEX([cAlias])` | Create or rebuild indexes |
| `DBFX_SETORDER([cTag [, cAlias]])`, `DBFX_ORDER([cAlias])` (`ORDERX`) | Set or read the active tag |
| `DBFX_SEEK(vKey [, cAlias [, cTag]])` (`SEEKX`), `DBFX_FOUND([cAlias])` (`FOUNDX`) | Search by index |
| `DBFX_INDEXSEEK(vKey [, lMove [, cAlias [, cTag]]])` (`INDEXSEEKX`), `DBFX_KEYMATCH(vKey [, cTag [, cAlias]])` (`KEYMATCHX`) | Does a key exist? |
| `DBFX_SETKEY([vLow [, vHigh [, cAlias]]])` | Limit to a key range |
| `DBFX_LOCATE(cFor [, cAlias])`, `DBFX_CONTINUE([cAlias])` | Search by condition |
| `DBFX_SETFILTER([cExpr [, cAlias]])`, `DBFX_FILTER([cAlias])` (`FILTERX`) | Set or read the filter |
| `DBFX_SETRELATION([cKeyExpr, cChild [, cParent]])` | Link two tables |

**Queries and bulk changes**

| Function | What it does |
| :--- | :--- |
| `DBFX_SELECT(cSql)` | Run a SELECT into a cursor; returns the row count |
| `DBFX_COUNT([cFor [, cAlias]])` | Count rows |
| `DBFX_AGG(cOp, cExpr [, cFor [, cAlias]])` | `"SUM"`, `"AVG"`, `"MIN"` or `"MAX"` |
| `DBFX_REPLACEFOR(cField, cExpr [, cFor [, cAlias]])` | Change many rows |
| `DBFX_DELETEFOR(cFor [, lRecall [, cAlias]])` | Delete or recall many rows |
| `DBFX_COPYTO(cFile [, cFor [, cType [, cAlias]]])`, `DBFX_APPENDFROM(cFile [, cFor [, cAlias]])` | Export, import |
| `DBFX_PACK([cAlias])`, `DBFX_ZAP([cAlias])` | Remove deleted rows, or all rows (needs exclusive use) |

**Locks, buffering and transactions**

| Function | What it does |
| :--- | :--- |
| `DBFX_RLOCK([nRec [, cAlias]])` (`RLOCKX`), `DBFX_FLOCK([cAlias])` (`FLOCKX`), `DBFX_UNLOCK([cAlias [, nRec]])` (`UNLOCKX`) | Lock and unlock |
| `DBFX_ISRLOCKED([nRec [, cAlias]])` (`ISRLOCKEDX`), `DBFX_ISFLOCKED([cAlias])` (`ISFLOCKEDX`) | Lock status |
| `DBFX_BUFFERING([nMode [, cAlias]])` | 1 = off, 3 = row, 5 = table |
| `DBFX_TABLEUPDATE([lAll [, lForce [, cAlias]]])` (`TABLEUPDATEX`), `DBFX_TABLEREVERT([lAll [, cAlias]])` (`TABLEREVERTX`) | Save or undo buffered changes |
| `DBFX_GETFLDSTATE(vField [, cAlias])` (`GETFLDSTATEX`), `DBFX_OLDVAL(cField [, cAlias])` (`OLDVALX`), `DBFX_CURVAL(cField [, cAlias])` (`CURVALX`) | Field state, old value, value on disk |
| `DBFX_GETNEXTMODIFIED([nRec [, cAlias]])` (`GETNEXTMODIFIEDX`) | Next changed row |
| `DBFX_BEGINTRANS()`, `DBFX_ENDTRANS()`, `DBFX_ROLLBACK()`, `DBFX_TXNLEVEL()` (`TXNLEVELX`) | Transactions |
| `DBFX_FLUSH([cAlias])`, `DBFX_AUTOFLUSH([lOn [, cAlias]])` | Write to disk |

</details>

## Table encryption

Encrypts `.DBF`, `.FPT`, `.CDX` and `.IDX` files with AES-256 in the folders you choose. Your program reads and writes them normally. Without FoxPlus and the right password, VFP cannot open them.

> [!IMPORTANT]
> Back up first, and keep the password safe. **There is no way to recover the data without it.**

```foxpro
* Once only: encrypt the existing tables
? DBF_CRYPT_ENCRYPT("C:\MyApp\Data", "MyPassword")

* Every time your application starts
DBF_CRYPT_KEY("MyPassword", "C:\MyApp\Data")
SET DBF ENCRYPTION ON
USE C:\MyApp\Data\customer.dbf
```

| Mode | Meaning |
| :--- | :--- |
| `SET DBF ENCRYPTION ON` | Opens encrypted tables; new tables are created encrypted |
| `SET DBF ENCRYPTION ALL` | Also encrypts any plain table in the folder when it is opened |
| `SET DBF ENCRYPTION OFF` | Turns it off; asks whether to decrypt existing tables |

| Function | What it does |
| :--- | :--- |
| `DBF_CRYPT_KEY(cPassword [, cFolder])` | Set the password and folder (several folders separated by `;`) |
| `DBF_CRYPT_FOLDER([cFolder])` | Read or change the folder |
| `DBF_CRYPT_ENCRYPT(cFileOrFolder [, cPassword [, lSubfolders]])` | Encrypt; returns the number of files, or -1 |
| `DBF_CRYPT_DECRYPT(cFileOrFolder [, cPassword [, lSubfolders]])` | Decrypt back to normal tables |
| `SET_DBF_ENCRYPTION(cMode [, nOffAction [, cPassword [, cFolder]]])` | Function form. `nOffAction`: 0 = ask, 1 = decrypt all, 2 = leave encrypted |
| `DBF_CRYPT_ISENCRYPTED(cFile)`, `DBF_CRYPT_STATUS()`, `DBF_CRYPT_LASTERROR()` | Is it encrypted? Current mode; last error |

## Table check and repair

For errors such as *Not a table* (15), *Memo file is missing or invalid* (41) and *Table is corrupted* (2091).

```foxpro
? DBF_CHECK("data\orders.dbf")         && look only, changes nothing
* Copy the .DBF and .FPT somewhere safe yourself, then:
? DBF_REPAIR("data\orders.dbf", .T.)
```

> [!CAUTION]
> `DBF_REPAIR()` changes the table. Work on a **copy**. Do not run it on encrypted tables or on tables made by other programs.

| Function | What it does |
| :--- | :--- |
| `DBF_CHECK(cFile)` | Report header and memo problems |
| `DBF_REPAIR(cFile [, lBackup])` | Repair; `.T.` (default) makes a `.bak` first |
| `DBF_SETGUARD([lOn])` | Write open tables to disk automatically, to reduce damage from power loss |
| `DBF_FLUSHALL()` | Write all open tables to disk now |
| `DBF_SMBAUDIT()` | Check Windows network-share cache settings that affect tables |

## SQLite

Two ways to use SQLite databases. Both return rows as a cursor or JSON, with more than 255 columns and long text.

- **`SQLX_*`** runs inside VFP and needs nothing else.
- **`DBX_*`** runs in `FoxPlus64.exe`, with a larger memory cache for big databases.

```foxpro
h = SQLX_OPEN("C:\Data\app.db")
SQLX_EXEC(h, "CREATE TABLE IF NOT EXISTS t (id INTEGER PRIMARY KEY, name TEXT)")
SQLX_EXEC(h, "INSERT INTO t (name) VALUES ('नमस्ते')")
SQLX_TOCURSOR(h, "SELECT * FROM t", "curT")
? SQLX_QUERYJSON(h, "SELECT * FROM t")
SQLX_CLOSE(h)
```

| In VFP | In the 64-bit helper | What it does |
| :--- | :--- | :--- |
| `SQLX_OPEN(cPath [, lWal])` | `DBX_OPEN(cPath [, nCacheMB [, nMmapGB]])` | Open or create a database |
| `SQLX_EXEC(h, cSql)` | `DBX_EXEC(h, cSql)` | Run a command; returns rows changed, or -1 |
| `SQLX_TOCURSOR(h, cSql, cAlias [, nFirstCol [, nMaxCols]])` | `DBX_TOCURSOR(…)` (same parameters) | Query into a cursor |
| `SQLX_QUERYJSON(h, cSql)` | `DBX_QUERYJSON(h, cSql)` | Query as JSON |
| `SQLX_COLCOUNT(h, cTable)`, `SQLX_ERRMSG(h)` | `DBX_INFO(h)` | Columns, last error, details |
| `SQLX_CLOSE([h])` | `DBX_CLOSE([h])` | Close |

## 64-bit ODBC

Use drivers that exist only in 64-bit, such as PostgreSQL, MySQL, SQL Server or Access x64.

```foxpro
? ODBCX_DRIVERS()
h = ODBCX_CONNECT("Driver={SQL Server};Server=.\SQLEXPRESS;Database=master;Trusted_Connection=Yes;")
IF h > 0
    ODBCX_TOCURSOR(h, "SELECT name FROM sys.databases", "curDbs")
    ODBCX_DISCONNECT(h)
ENDIF
```

| Function | What it does |
| :--- | :--- |
| `ODBCX_DRIVERS()` | Installed 64-bit drivers |
| `ODBCX_CONNECT(cConnString)`, `ODBCX_DISCONNECT([h])` | Connect, disconnect |
| `ODBCX_EXEC(h, cSql)` | Run a command; returns rows changed, or -1 |
| `ODBCX_TOCURSOR(h, cSql, cAlias [, nFirstCol [, nMaxCols]])`, `ODBCX_QUERYJSON(h, cSql)` | Query as a cursor or JSON |

---

# Documents and data formats

## Excel and CSV

Reads and writes `.xlsx` and `.csv` files. Microsoft Office is not needed.

```foxpro
? XLSX_EXPORT("curOrders", "orders.xlsx", "Orders", .T.)   && returns rows, or -1
? XLSX_IMPORT("orders.xlsx", "curBack", 1, .T.)
? CSV_EXPORT("curOrders", "orders.csv", ",", .T., .T.)
```

| Function | What it does |
| :--- | :--- |
| `XLSX_EXPORT(cAlias, cFile [, cSheet [, lHeaders]])` | Save a table or cursor as Excel |
| `XLSX_IMPORT(cFile, cCursor [, vSheet [, lHeaders]])` | Read a sheet into a cursor. Dates arrive as `YYYY-MM-DD`, date-times as `YYYY-MM-DDThh:mm:ss` |
| `XLSX_SHEETS(cFile)` | Sheet names |
| `XLSX_READJSON(cFile [, vSheet [, lHeaders]])` | Read a sheet as JSON |
| `CSV_EXPORT(cAlias, cFile [, cDelim [, lHeaders [, lBom]]])` | Save as CSV |
| `CSV_IMPORT(cFile, cCursor [, cDelim [, lHeaders]])` | Read a CSV into a cursor |

Excel dates are imported as serial numbers (day counts), so convert them after importing.

## PDF

Create PDFs in code, or work with existing ones. No printer driver is needed.

```foxpro
hPdf = PDF_CREATE(595, 842)                                     && A4, in points
PDF_TEXT(hPdf, 50, 760, "Invoice #2026 - नमस्ते", 16, "Segoe UI", "#1E3A8A")
PDF_IMAGE(hPdf, "qr.png", 440, 620, 100, 100)
PDF_SAVE(hPdf, "invoice.pdf")
PDF_CLOSE(hPdf)

PDF_MERGE("invoice.pdf|terms.pdf", "bundle.pdf")
PDF_WATERMARK("bundle.pdf", "final.pdf", "PAID", 44, "#16A34A")
```

Positions are measured from the **bottom left** of the page.

| Function | What it does |
| :--- | :--- |
| `PDF_CREATE([nWidth [, nHeight]])`, `PDF_ADDPAGE(h [, nW [, nH]])` | New document, new page |
| `PDF_TEXT(h, nX, nY, cText [, nSize [, cFont [, cColor]]])` | Write text |
| `PDF_LINE(h, nX1, nY1, nX2, nY2 [, cColor [, nWidth]])` | Draw a line |
| `PDF_RECT(h, nX, nY, nW, nH [, cBorder [, cFill [, nWidth]]])` | Draw a box |
| `PDF_IMAGE(h, cImage, nX, nY, nW, nH)` | Place a picture |
| `PDF_SAVE(h, cFile)`, `PDF_CLOSE([h])` | Save, close |
| `PDF_FROM_IMAGE(cImages, cFile [, nW [, nH]])` | Make a PDF from pictures |
| `PDF_INFO(cFile)` | Details as JSON |
| `PDF_MERGE(cFiles, cOut)` | Join PDFs; separate names with a pipe character |
| `PDF_SPLIT(cFile, nFirst, nLast, cOut)` | Copy a page range |
| `PDF_WATERMARK(cIn, cOut, cText [, nSize [, cColor]])` | Stamp text on every page |

Merge, split and watermark are meant for short, simple PDFs. Password-protected files are not supported. Open the result and check it before you delete the original.

## JSON

One function, `JSON()`, converts both ways. Objects become VFP objects, arrays become Collections, and the case of names is kept.

```foxpro
loOrder = JSON('{"orderId":101,"customer":"नमस्ते","items":["A","B"]}')
? loOrder.orderId, loOrder.items.Item(1)

loOrder.customer = "中文"
? JSON(loOrder, .T.)                    && object to readable text
JSON(loOrder, "C:\Temp\order.json")     && object to file
loCopy = JSON("C:\Temp\order.json")     && file to object
```

| Function | What it does |
| :--- | :--- |
| `JSON(vValue [, vFileOrPretty [, lPretty]])` | Convert text, file or object, whichever you pass |
| `JSON_PARSE(cJson)`, `JSON_STRINGIFY(oObj [, lPretty])` | Text to object, object to text |
| `JSON_READ(cFile)`, `JSON_WRITE(oObj, cFile [, lPretty])` | From file, to file |

## XML

```foxpro
? XML_XPATH(lcXml, "//Item[@id='B2']", .T.)
lcJson = XML_TO_JSON(lcXml)
? JSON_TO_XML(lcJson, "Root")
```

| Function | What it does |
| :--- | :--- |
| `XML_PARSE(cXml)` | Document structure as JSON |
| `XML_XPATH(cXml, cPath [, lFirstOnly])` | Find values with XPath |
| `XML_TO_JSON(cXml [, lPretty])`, `JSON_TO_XML(cJson [, cRoot])` | Convert between the two |

## ZIP

Create and extract ZIP files that also open in Windows Explorer, 7-Zip and WinRAR, with optional password and progress.

```foxpro
? ZIP_CREATE("backup.zip", "C:\App\Data", "MyPass")      && returns the file count
? ZIP_LIST("backup.zip")
? UNZIP_TO("backup.zip", "C:\Restore", "MyPass")
```

| Function | What it does |
| :--- | :--- |
| `ZIP_CREATE(cZip, cSource [, cPassword [, vProgress [, cMethod [, lStoreOnly]]]])` | Zip a folder, or files separated by a pipe character |
| `ZIP_ADD(cZip, cFile [, cNameInZip [, cPassword [, vProgress [, cMethod]]]])` | Add or replace one file |
| `UNZIP_TO(cZip, cFolder [, cPassword [, vProgress [, cMethod]]])` | Extract all; returns the count, or -2 for a wrong password |
| `UNZIP_FILE(cZip, cName [, cPassword])` | Extract one file into a string |
| `ZIP_LIST(cZip)` | Contents as JSON |
| `ZIP_STR(cData)`, `UNZIP_STR(cData)` | Compress and restore a string |

For progress, pass a function name, or an object and its method name. Return `.F.` from it to cancel.

ZIP passwords use the standard ZIP encryption, which is compatible everywhere but weak. For sensitive data use [`ENC_FILE`](#encryption). Files over 512 MB and ZIP64 archives are not supported.

## QR codes and barcodes

Creates sharp `.png` or `.svg` files. No barcode fonts are needed.

```foxpro
QR_GENERATE("upi://pay?pa=shop@bank&am=100", "pay.png", 8, "M")
BARCODE_GENERATE("INV-00123", "inv.png", "CODE128")
```

| Function | What it does |
| :--- | :--- |
| `QR_GENERATE(cText, cFile [, nScale [, cLevel [, cColor [, cBackground]]]])` | QR code; error-correction level `L`, `M`, `Q` or `H` |
| `QR_BASE64(cText [, nScale [, cLevel]])` | QR code as Base64 PNG text, for HTML |
| `BARCODE_GENERATE(cText, cFile [, cType [, nScale [, nHeight [, lShowText]]]])` | `CODE128`, `CODE39`, `EAN13` or `EAN8` |

## Images

Works with PNG, JPG, BMP, TIFF and GIF.

| Function | What it does |
| :--- | :--- |
| `IMG_INFO(cFile)` | Size and resolution, as JSON |
| `IMG_RESIZE(cIn, cOut, nWidth, nHeight [, lKeepAspect])` | Resize |
| `IMG_CROP(cIn, cOut, nX, nY, nWidth, nHeight)` | Cut out an area |
| `IMG_CONVERT(cIn, cOut)` | Change format, based on the file extension |

---

# Internet

## HTTP, JWT and WebSocket

```foxpro
loResp = JSON(HTTP_REQUEST("GET", "https://api.example.com/orders"))
? loResp.status, loResp.body

lcResp  = HTTP_UPLOAD("https://api.example.com/upload", "doc", "report.pdf", '{"tag":"v1"}')
lcToken = JWT_SIGN('{"sub":"u101","exp":2999999999}', "MySecret", "HS256")
```

| Function | What it does |
| :--- | :--- |
| `HTTP_REQUEST(cMethod, cUrl [, cHeaders [, cBody [, nTimeoutMs [, cOutFile]]]])` | Any web request; returns JSON with `ok`, `status`, `headers`, `body` and `error` |
| `HTTP_UPLOAD(cUrl, cField, cFile [, cExtraJson [, cHeaders [, nTimeoutMs]]])` | Upload a file as a web form |
| `JWT_SIGN(cPayloadJson, cKey [, cAlgo])` | Create a token (`HS256`, `HS384`, `HS512`, `RS256`) |
| `JWT_VERIFY(cToken, cKey [, lCheckExpiry])` | Check a token; returns JSON with `valid`, `expired`, `alg` and `payload`. Also confirm that `alg` is the one you expect |
| `JWT_DECODE(cToken)` | Read a token without checking it |
| `WS_CONNECT(cUrl [, cHeaders [, nTimeoutMs]])` | Open a WebSocket |
| `WS_SEND(h, cData [, lBinary])`, `WS_RECV(h)`, `WS_CLOSE([h])` | Send, receive (JSON with `ok`, `type` and `data`), close |

To run a web request in the background, use [`MT_HTTP`](#multi-threading).

## Built-in web server

A small web server inside your application for webhooks, sign-in redirects and local devices. By default only the same PC can reach it.

```foxpro
hSrv = HTTPSRV_START(8080, "127.0.0.1")
HTTPSRV_ROUTE(hSrv, "GET", "/health", '{"status":"UP"}', 200, "application/json")

lcReq = HTTPSRV_POLL(hSrv, 3000)            && wait up to 3 seconds
IF !EMPTY(lcReq)
    loReq = JSON(lcReq)
    HTTPSRV_RESPOND(loReq.reqId, 200, '{"ok":true}', "application/json")
ENDIF
HTTPSRV_STOP(hSrv)
```

| Function | What it does |
| :--- | :--- |
| `HTTPSRV_START([nPort [, cIp]])`, `HTTPSRV_STOP([h])` | Start, stop. Port 0 picks a free one |
| `HTTPSRV_PORT(h)` | The port in use |
| `HTTPSRV_ROUTE(h, cMethod, cPath, cBody [, nStatus [, cType]])` | Fixed answer for a path |
| `HTTPSRV_POLL(h [, nTimeoutMs])` | Next request, as JSON |
| `HTTPSRV_RESPOND(nReqId, nStatus, cBody [, cType [, cHeaders]])` | Answer it |

## Email

Sends email directly, without Outlook or CDO.

```foxpro
llOk = MAIL_SEND("smtp.example.com", 587, "me@example.com", lcPassword, ;
                 "me@example.com", "client@example.com", "Invoice", ;
                 "<b>Thank you</b>", .T., "invoice.pdf", "STARTTLS", "LOGIN")
IF !llOk
    ? MAIL_LASTERROR()
ENDIF
```

| Function | What it does |
| :--- | :--- |
| `MAIL_SEND(cHost, nPort, cUser, cPassword, cFrom, cTo, cSubject, cBody [, lHtml [, cAttach [, cTls [, cAuth]]]])` | Send. `cTls`: `STARTTLS`, `SSL` or `NONE`. `cAuth`: `LOGIN`, `PLAIN` or `XOAUTH2` |
| `MAIL_LASTERROR()` | Last email error |
| `IMAP_CONNECT(cHost, nPort, cUser, cPassword [, lSsl])` | Connect to a mailbox |
| `IMAP_CMD(h, cCommand)`, `IMAP_CLOSE([h])` | Send an IMAP command (JSON answer), close |

Name `STARTTLS` or `SSL` yourself so that the password is sent over an encrypted connection.

## FTP, FTPS and SFTP

```foxpro
h = FTP_CONNECT("ftp.example.com", "user", "pass", 21, .T., "FTPES")    && or "FTP", "FTPS"
IF h > 0
    FTP_PUT(h, "C:\Temp\data.zip", "uploads/data.zip")
    ? FTP_LIST(h, "uploads")
    FTP_DISCONNECT(h)
ELSE
    ? FTP_LASTERROR()
ENDIF

h = SFTP_CONNECT("sftp.example.com", "user", "C:\Keys\id_ed25519")       && password or key file
```

| Function | What it does |
| :--- | :--- |
| `FTP_CONNECT(cHost, cUser, cPass [, nPort [, lPassive [, cProtocol [, cKeyFile [, nTimeoutSec]]]]])` | Connect by FTP, FTPS or FTPES |
| `SFTP_CONNECT(cHost, cUser, cPassOrKey [, nPort [, cKeyFile [, nTimeoutSec]]])` | Connect by SFTP |
| `FTP_PUT(h, cLocal, cRemote)`, `FTP_GET(h, cRemote, cLocal)` | Upload, download |
| `FTP_LIST(h [, cFolder])`, `FTP_SIZE(h, cFile)` | List a folder (JSON), file size |
| `FTP_DELETE(h, cFile)`, `FTP_RENAME(h, cOld, cNew)` | Delete, rename |
| `FTP_MKDIR(h, cFolder)`, `FTP_RMDIR(h, cFolder)` | Make or remove a folder |
| `FTP_INFO([h])`, `FTP_LASTERROR()`, `FTP_DISCONNECT([h])` | Details, last error, disconnect |

FTPS uses the `curl.exe` included with Windows, and SFTP uses Windows OpenSSH. Both are standard on current Windows 10 and 11.

---

# Security

## Hashing

```foxpro
? HASH_STR("abc", "SHA256")
? HASH_FILE("D:\backup.zip", "SHA512")
? HMAC_STR("payload", "secret", "SHA256")
```

| Function | What it does |
| :--- | :--- |
| `HASH_STR(cData [, cAlgo [, lBinary]])`, `HASH_FILE(cFile [, cAlgo [, lBinary]])` | Hash a string, or a file of any size |
| `HMAC_STR(cData, cKey [, cAlgo [, lBinary]])` | Keyed signature for APIs and webhooks |

**Algorithms:** `SHA256` (default), `MD5`, `SHA1`, `SHA384`, `SHA512`, `SHA3-256`, `SHA3-384`, `SHA3-512`, `CRC32`.

## Encryption

```foxpro
lcEnc = ENC_STR("Confidential", "MyPassword")
? DEC_STR(lcEnc, "MyPassword")                    && empty text if the password is wrong
ENC_FILE("payroll.dbf", "payroll.enc", "MyPassword")

lcKeys = RSA_KEYGEN(2048)
lcSig  = RSA_SIGN("Invoice#101", lcKeys)
? RSA_VERIFY("Invoice#101", lcSig, lcKeys)        && .T.
```

| Function | What it does |
| :--- | :--- |
| `ENC_STR(cText, cPassword [, cCipher [, lBinary]])`, `DEC_STR(cData, cPassword [, lBinary])` | Encrypt and decrypt text |
| `ENC_FILE(cIn, cOut, cPassword [, cCipher])`, `DEC_FILE(cIn, cOut, cPassword)` | Encrypt and decrypt files |
| `AES_RAW(lEncrypt, cData, cKey, cIv [, cMode])` | Plain AES with your own key, to exchange data with .NET, Java or OpenSSL |
| `RSA_KEYGEN([nBits])` | New key pair, as JSON |
| `RSA_ENCRYPT(cText, cKeys)`, `RSA_DECRYPT(cData, cKeys)` | Public-key encryption |
| `RSA_SIGN(cData, cKeys)`, `RSA_VERIFY(cData, cSignature, cKeys)` | Digital signature |
| `DPAPI_PROTECT(cText [, lWholeMachine])`, `DPAPI_UNPROTECT(cData)` | Encrypt for this Windows user or PC, with no password to store |
| `CRYPTO_PBKDF2(cPassword, cSalt [, nRounds [, nBytes [, lBinary]]])` | Make a key from a password |
| `CRYPTO_RAND([nBytes [, lHex]])` | Secure random data |

**Ciphers:** `AES-256-GCM` (default, recommended), `CHACHA20-POLY1305`, `AES-256-CBC`, `AES-128-CBC`, `AES-256-CTR`. `3DES-CBC` and `RC4` exist only for old systems.

## Two-factor codes and password vault

Works with Google Authenticator and Microsoft Authenticator. The vault keeps secrets in Windows Credential Manager, not in `.INI` files.

```foxpro
lcSecret = TOTP_SECRET()
QR_GENERATE(TOTP_URI(lcSecret, "user@example.com", "MyApp"), "setup.png")   && user scans this once
? TOTP_VERIFY(lcSecret, lcCodeFromUser, 1)

CRED_SET("MyApp/ApiKey", "svc_user", lcApiKey)
? CRED_GET("MyApp/ApiKey")
```

| Function | What it does |
| :--- | :--- |
| `TOTP_SECRET([nBytes])` | New secret |
| `TOTP_URI(cSecret, cAccount, cIssuer [, nDigits [, nPeriod]])` | Text for the setup QR code |
| `TOTP_CODE(cSecret [, nUnixSec [, nPeriod [, nDigits [, cAlgo]]]])` | Current code |
| `TOTP_VERIFY(cSecret, cCode [, nWindow [, nUnixSec [, nPeriod [, nDigits]]]])` | Check a code |
| `CRED_SET(cName, cUser, cSecret [, nPersist])`, `CRED_GET(cName)`, `CRED_DEL(cName)` | Save, read, delete a secret |

## EXE protection

With `SET PROTECTION ON` (the default), `BUILD EXE` compresses and encrypts your program so that ordinary decompilers cannot read it, and adds a seal that shows whether it was changed. The finished EXE needs `FoxPlus.fll` beside it.

```foxpro
BUILD EXE "D:\Release\MyApp.exe" FROM MyProj.pjx
? VerifyProtection("D:\Release\MyApp.exe")      && always check after a build: must be .T.
```

| Function | What it does |
| :--- | :--- |
| `VerifyProtection([cExe [, cKey [, lJson]]])` | `.T.` if the EXE is sealed and unchanged; with `lJson = .T.`, a full report as JSON |
| `EXE_PROTECT(cExe)` | Protect an EXE you have already built |
| `SET_PROTECTION([vMode])`, `PROTECT_STATUS()` | Switch; full status as JSON |

Protect first, then sign: changing a signed EXE breaks its signature. No protection stops a determined expert, so don't store passwords in your code.

## Digital signing

Sign programs (`.exe`, `.dll`, `.fll`, `.ocx`, `.msi`, `.cab`, `.ps1`) with a certificate file or one from the Windows store. Any other file gets a separate `.p7s` signature beside it.

```foxpro
? SIGN_FILE("MyApp.exe", "D:\Certs\company.pfx", lcPfxPassword, "http://timestamp.digicert.com")
? SIGN_FILE("ledger.dbf", "My Company Name", "CurrentUser")
? SIGN_VERIFY("MyApp.exe")
```

| Function | What it does |
| :--- | :--- |
| `SIGN_FILE(cFile, cCert [, cPwdOrStore [, cTimestampUrl [, cHash [, cDescription]]]])` | Sign. `cCert` is a `.pfx` file, thumbprint, company name or `"AUTO"` |
| `SIGN_VERIFY(cFile [, lRequireTrusted])` | Check a signature; a trusted one is also checked for revocation (`"revocation"` field) |
| `CERT_LIST([cStore [, cLocation [, lCodeSignOnly]]])` | List certificates |
| `CERT_CREATE_SELFSIGNED(cName [, cPfxFile [, cPassword [, lAddToStore]]])`, `CERT_DELETE(cThumbprint)` | Create or delete a test certificate |

---

# Power tools

## Multi-threading

Run slow work in the background while your form stays responsive. FoxPlus calls your methods with progress and when the work is done.

```foxpro
lnTask = MT_COPYFILE("D:\Data\ledger.dbf", "E:\Backup\ledger.dbf", THISFORM, "OnDone", "OnProgress")

* Methods on the form:
PROCEDURE OnProgress(tnTaskId, tnPercent, tcStatus)
PROCEDURE OnDone(tnTaskId, tcStatus, tcResult, tcError)
```

| Function | What it does |
| :--- | :--- |
| `MT_HTTP(cMethod, cUrl [, cHeaders [, cBody [, vTarget [, cDone [, cProgress]]]]])` | Web request |
| `MT_EXEC(cCommand [, cFolder [, nTimeoutMs [, vTarget [, cDone [, cProgress]]]]])` | Run a program and capture its output |
| `MT_COPYFILE(cFrom, cTo [, vTarget [, cDone [, cProgress]]])` | Copy a file |
| `MT_HASHFILE(cFile [, vTarget [, cDone [, cProgress]]])` | SHA-256 hash of a file |
| `MT_SETCALLBACK(nId, vTarget, cDone [, cProgress])` | Set the methods to call later |
| `MT_STATUS(nId)`, `MT_PROGRESS(nId)`, `MT_COUNT()` | State, percent, number of active tasks |
| `MT_RESULT(nId)`, `MT_EXITCODE(nId)`, `MT_ERROR(nId)` | Result, exit code, error |
| `MT_WAIT(nId [, nMs [, lKeepUiAlive]])`, `MT_CANCEL(nId)` | Wait, cancel |
| `MT_FREE([nId])` | Release a task; `0` releases all finished ones. Wait for a task to finish first |
| `MT_WRITESTDOUT(cText)` | Write to the console, for background worker programs |

`vTarget` is the object that has the methods. To use plain functions, leave the object out and pass the function names in its place: `MT_HASHFILE("big.zip", "MyDone", "MyProgress")`.

## .NET without COM registration

Use a .NET Framework 4.x DLL directly: no `regasm`, no COM setup. Objects behave like VFP objects.

```foxpro
loCalc = DOTNET_CREATE("C:\Libs\MyBilling.dll", "MyBilling.InvoiceCalc")
loCalc.TaxRate = 12
? loCalc.CalculateTotal(1000)
? DOTNET_TYPE("", "System.Guid").NewGuid().ToString()     && "" = built into .NET
```

| 32-bit, inside VFP | 64-bit, in the helper | What it does |
| :--- | :--- | :--- |
| `DOTNET_CREATE(cDll, cClass [, args…])` | `DOTNETX_CREATE(…)` | Create an object |
| `DOTNET_TYPE(cDll, cClass)` | `DOTNETX_TYPE(…)` | Use a static class |
| `DOTNET_CLRVERSION()` | `DOTNETX_CLRVERSION()` | .NET version |
| `DOTNET_LASTERROR()` | – | Last error |
| – | `DOTNETX_MEMBERS(oObj)` | Methods and properties, as JSON |

Use the 64-bit versions for DLLs that are x64 only. .NET Core and .NET 5 or later are not supported.

## 64-bit memory

Store more data than 32-bit VFP can hold, in the `FoxPlus64.exe` helper. Use numbered memory blocks or a simple key/value store.

```foxpro
MEMX_START()
h = MEMX_ALLOC(6442450944)                    && 6 GB
MEMX_WRITE(h, 5905580032, "Hello at 5.5 GB")
? MEMX_READ(h, 5905580032, 15)
MEMX_FREE(h)

MEMX_SET("token", "abc")
? MEMX_GET("token", "none")
MEMX_STOP()
```

| Function | What it does |
| :--- | :--- |
| `MEMX_START()`, `MEMX_STOP()`, `MEMX_STATUS()`, `MEMX_LASTERROR()` | Control the helper |
| `MEMX_ALLOC(nBytes [, lCommitNow])`, `MEMX_RESIZE(h, nBytes)`, `MEMX_SIZE(h)`, `MEMX_FREE([h])` | Manage blocks |
| `MEMX_WRITE(h, nOffset, cData)`, `MEMX_READ(h, nOffset, nLen)`, `MEMX_FILL(h, nOffset, nLen [, nByte])` | Use a block (up to 16 MB per read) |
| `MEMX_TOFILE(h, cFile [, nOffset [, nLen]])`, `MEMX_FROMFILE(h, cFile [, nOffset [, nLen]])` | Save and load |
| `MEMX_SET(cKey, cValue)`, `MEMX_GET(cKey [, cDefault])`, `MEMX_HAS(cKey)`, `MEMX_DEL(cKey)`, `MEMX_COUNT()`, `MEMX_CLEAR()` | Key/value store |

The contents are lost when the helper stops.

## 64-bit Windows controls in VFP forms

Show a 64-bit WinForms control inside a VFP form.

```foxpro
loBox = UIX_CREATE(THISFORM.HWnd, "", "System.Windows.Forms.TextBox", 12, 12, 300, 28)
loBox.Text = "64-bit control"
UIX_ON(loBox, "TextChanged", "edit")
? UIX_POLLEVENTS()
UIX_DESTROY(loBox)
```

| Function | What it does |
| :--- | :--- |
| `UIX_CREATE(nHwnd, cDll, cClass, nX, nY, nW, nH)` | Create a control |
| `UIX_ATTACH(nHwnd, oControl, nX, nY, nW, nH)` | Show an existing `DOTNETX` control |
| `UIX_MOVE(v, nX, nY, nW, nH [, lVisible])`, `UIX_DESTROY([v])` | Move, remove |
| `UIX_ON(v, cEvent [, cTag])`, `UIX_POLLEVENTS()` | Listen for events, read them (JSON) |
| `UIX_HWND(v)`, `UIX_INFO([v])` | Window handle, details |

## Large strings

Ordinary strings can be up to 128 MB. Raise this to 1 GB with `SYS(5020, nBytes)`. To build a very large string piece by piece, use a string builder:

| Function | What it does |
| :--- | :--- |
| `SB_CREATE([nSize])`, `SB_FREE(h)` | Create, release |
| `SB_APPEND(h, cText)`, `SB_LEN(h)` | Add text, total length |
| `SB_GET(h [, nOffset [, nLen]])`, `SB_TOFILE(h, cFile)` | Read all or part, save to a file |

## Large files

Like `FOPEN()` and `FREAD()`, for files of any size.

| Function | What it does |
| :--- | :--- |
| `LF_OPEN(cFile [, nMode [, lSparse]])`, `LF_CLOSE(h)` | Open, close |
| `LF_READ(h, nBytes)`, `LF_WRITE(h, cData)` | Read, write |
| `LF_SEEK(h, nOffset [, nFrom])` | Move: 0 = start, 1 = current position, 2 = end |
| `LF_SIZE(h)`, `LF_SETEND(h)` | File size, cut the file at the current position |

## Regular expressions

A built-in replacement for `VBScript.RegExp`, with UTF-8 support. Flags: `i` ignores case, `m` is multi-line.

```foxpro
? REGEX_MATCH("user@example.com", "^[\w.+-]+@[\w.-]+\.[a-z]{2,}$", "i")
? REGEX_REPLACE("2026-11-28", "(\d{4})-(\d{2})-(\d{2})", "$3/$2/$1")     && 28/11/2026
```

| Function | What it does |
| :--- | :--- |
| `REGEX_MATCH(cText, cPattern [, cFlags])` | Does it match? |
| `REGEX_FIND(cText, cPattern [, cFlags])` | All matches, as JSON |
| `REGEX_EXTRACT(cText, cPattern [, nGroup [, cFlags]])` | One match or group |
| `REGEX_REPLACE(cText, cPattern, cNew [, cFlags])` | Replace; `$0`–`$9` insert groups |
| `REGEX_SPLIT(cText, cPattern [, cFlags])` | Split, as JSON |

## Hash maps

Fast lookups by key, much quicker than a VFP Collection with many items.

| Function | What it does |
| :--- | :--- |
| `MAP_CREATE()`, `MAP_FREE([h])`, `MAP_CLEAR(h)` | Create, release, empty |
| `MAP_SET(h, cKey, cValue)`, `MAP_GET(h, cKey [, cDefault])` | Store, read |
| `MAP_HAS(h, cKey)`, `MAP_DEL(h, cKey)`, `MAP_COUNT(h)`, `MAP_KEYS(h)` | Check, delete, count, list keys |
| `MAP_TOJSON(h)`, `MAP_FROMJSON(h, cJson)` | Export, import |

## Dates, time zones and timers

| Function | What it does |
| :--- | :--- |
| `DT_NOWUTC_MS()` | Current UTC time in Unix milliseconds |
| `DT_FORMAT_ISO([nMs [, lLocal]])`, `DT_PARSE_ISO(cText)` | To and from ISO 8601 text |
| `DT_TO_TZ(nMs, nOffsetMinutes)` | Convert to a time zone; India is `330` |
| `DT_TZOFFSET()` | This PC's offset from UTC, in minutes |
| `TICK_MS()` | Precise timer for measuring speed |

## Base64 and unique IDs

| Function | What it does |
| :--- | :--- |
| `BASE64_ENCODE(cData [, lUrlSafe [, lNoPadding]])`, `BASE64_DECODE(cText)` | Text or binary data |
| `BASE64_ENCFILE(cIn [, cOut [, lUrlSafe]])`, `BASE64_DECFILE(cInOrText, cOut [, lInputIsFile])` | Files |
| `BASE64_ISVALID(cText)` | Is it valid Base64? |
| `UUID_V4([lUpper [, lNoHyphens [, lBraces]]])` | Random ID (GUID) |
| `UUID_V7([lUpper [, lNoHyphens]])`, `UUID_TIME(cId)` | ID that sorts by time, good for database keys; read its time |
| `UUID_ISVALID(cId)` | Check an ID |
| `ULID([nMs])`, `ULID_TIME(cId)`, `ULID_ISVALID(cId)` | Short, sortable 26-character ID |

## Precise maths

These avoid small binary floating-point errors.

| Function | What it does |
| :--- | :--- |
| `FOXP_ROUND(n, nDecimals)`, `FOXP_INT(n)` | Round, whole part |
| `FOXP_FLOOR(n)`, `FOXP_CEIL(n)` | Round down, round up |
| `FOXP_DIV(n, nBy [, nDecimals])`, `FOXP_STR(n [, nLen [, nDecimals]])` | Divide, convert to text |

---

# Windows and hardware

## Windows tools

Common Windows tasks without `DECLARE … IN`.

```foxpro
REG_SET("HKCU", "Software\MyApp", "Server", "10.0.0.5")
? REG_GET("HKCU", "Software\MyApp", "Server", "localhost")
? PROC_RUN("cmd.exe", "/c ver", "", .T., 5000)         && JSON: ok, exitCode, pid, timedOut, output

IF !APP_MUTEX("MyApp_OneCopy")
    MESSAGEBOX("The application is already running.", 48)
    RETURN
ENDIF
```

**Registry and INI files**

| Function | What it does |
| :--- | :--- |
| `REG_GET(cRoot, cKey, cValue [, vDefault [, l64Bit]])`, `REG_SET(cRoot, cKey, cValue, vData [, cType [, l64Bit]])` | Read, write |
| `REG_DEL(cRoot, cKey [, cValue [, l64Bit]])` | Delete a value. **Without `cValue` it deletes the whole key and everything under it** |
| `REG_ENUM(cRoot, cKey [, lValues [, l64Bit]])` | List keys and values |
| `INI_GET(cFile, cSection, cKey [, cDefault])`, `INI_SET(cFile, cSection, cKey [, vValue])`, `INI_SECTIONS(cFile)` | INI files |

**Network**

| Function | What it does |
| :--- | :--- |
| `NET_PING(cHost [, nTimeoutMs [, nCount]])`, `NET_ISONLINE()`, `NET_ADAPTERS()` | Ping, online check, network cards |
| `NET_MAPDRIVE(cDrive, cShare [, cUser [, cPassword [, lKeep]]])`, `NET_UNMAPDRIVE(cDrive [, lForce [, lForget]])` | Map and unmap drives |
| `NET_GETUNC(cPath)` | Full network path of a mapped drive |

**Programs**

| Function | What it does |
| :--- | :--- |
| `PROC_RUN(cExe [, cArgs [, cFolder [, lHide [, nTimeoutMs]]]])` | Run, wait and capture the output |
| `PROC_SHELL(cFileOrUrl [, cArgs [, cVerb [, cFolder [, nShow]]]])` | Open a file or address; verb `"runas"` asks for administrator rights |
| `PROC_LIST([cName])`, `PROC_KILL(nPid [, nExitCode])` | List and stop programs |
| `PROC_ISADMIN()`, `PROC_ISWOW64()`, `PROC_CMDLINE()` | Administrator? On 64-bit Windows? Command line |
| `APP_MUTEX(cName [, lRelease])` | Allow only one copy of your application |

**Printers and services**

| Function | What it does |
| :--- | :--- |
| `PRINTER_LIST()`, `PRINTER_JOBS(cPrinter)` | Printers, waiting jobs |
| `PRINTER_GETDEFAULT()`, `PRINTER_SETDEFAULT(cPrinter)` | Default printer |
| `SVC_LIST([cPc])`, `SVC_STATUS(cName [, cPc])` | Windows services |
| `SVC_START(cName [, nWaitMs [, cPc]])`, `SVC_STOP(cName [, nWaitMs [, cPc]])` | Start, stop |

**Files, system and windows**

| Function | What it does |
| :--- | :--- |
| `FILE_VERSIONINFO(cFile)` | Version details of an EXE or DLL |
| `SHELL_RECYCLE(cPath [, lConfirm])`, `SHELL_UNIQUENAME(cPath)`, `SHELL_ASSOC(cExt [, cVerb])` | Move to Recycle Bin, find a free file name, find the linked program |
| `SYS_INFO()`, `SYS_DISKSPACE([cDrive])`, `SYS_IDLEMS()`, `SYS_LOCKWORKSTATION()` | PC details, free space, idle time, lock Windows |
| `PWR_STATUS()`, `PWR_KEEPALIVE([lOn [, lKeepDisplay]])` | Battery, prevent sleep |
| `MON_LIST([nHwnd])` | Monitors |
| `WIN_SETALPHA(nHwnd, nAlpha)`, `WIN_DARKTITLE(nHwnd [, lOn])`, `WIN_FLASH(nHwnd [, nCount [, nFlags]])` | Transparency (0–255), dark title bar, flash the window |
| `KBD_GETLAYOUT()`, `KBD_SETLAYOUT(cLayout)`, `KBD_KEYSTATE(nKey [, lToggle])` | Keyboard language, key state |
| `WIN32_LASTERROR()` | Last Windows error |

## Receipt printers and serial ports

Send raw commands to receipt and label printers, and talk to scales, scanners and other COM devices.

```foxpro
RAWPRINT_SEND("EPSON TM-T82", CHR(27) + "@" + "HELLO" + CHR(10) + CHR(29) + "V" + CHR(66) + CHR(0))

hCom = SERIAL_OPEN("COM3", 9600, 8, "N", 1, 200)
SERIAL_WRITE(hCom, "R" + CHR(13))
? SERIAL_READ(hCom, 64)
SERIAL_CLOSE(hCom)
```

| Function | What it does |
| :--- | :--- |
| `RAWPRINT_LASTERROR()` | Last error. For the list of printers use `PRINTER_LIST()` |
| `RAWPRINT_SEND(cPrinter, cData [, cJobName])` | Send ESC/POS or ZPL data; returns bytes sent, or -1 |
| `SERIAL_LIST()` | COM ports |
| `SERIAL_OPEN(cPort [, nBaud [, nBits [, cParity [, nStop [, nTimeoutMs]]]]])`, `SERIAL_CLOSE([h])` | Open, close |
| `SERIAL_WRITE(h, cData)`, `SERIAL_READ(h [, nMaxBytes])` | Send, receive |

## Folder watcher

Find out when files are added, changed, renamed or deleted.

```foxpro
hWatch = WATCH_START("D:\Inbox", .T.)       && .T. = include subfolders
? WATCH_POLL(hWatch)                        && JSON: action and file; call it from a Timer
WATCH_STOP(hWatch)
```

| Function | What it does |
| :--- | :--- |
| `WATCH_START(cFolder [, lSubfolders [, nFilter]])` | Start watching |
| `WATCH_POLL(h)` | Changes since the last call; an `OVERFLOW` event means some were lost, so rescan the folder |
| `WATCH_STOP([h])` | Stop one or all |

Poll often. If a very large number of files change at once, some events can be missed, so check the folder as well when every file matters.

---

# Reference

## Status and setup functions

| Function | What it does |
| :--- | :--- |
| `FOXP_VERSION()`, `FOXP_OS()` | FoxPlus version, Windows version |
| `FOXP_CONFIG(cName [, vValue])`, `FOXP_SYS(nCode [, vValue])` | Read or change a [setting](#settings-sys50015092-and-foxp_config) |
| `SET_UNICODE([vMode])`, `UNICODE_STATUS()` | Unicode switch and status |
| `SET_LARGEDBF([vMode])`, `LARGEDBF_STATUS()` | Large-table switch and status |
| `FOXP_INIT([lOn])`, `FOXP_UNINIT()`, `FOXP_SETHOOKS([lOn])` | Start or stop FoxPlus features by hand; normally not needed |
| `FOXP_HIGHDPI([nMode])`, `FOXP_GETDPI([nHwnd])` | Sharp display on high-resolution screens |
| `FOXP_LAA(cExe [, lEnable])` | Let an EXE use up to 4 GB of memory on 64-bit Windows |
| `FOXP_MEMINFO()`, `FOXP_STATS()` | Memory and internal counters |
| `FOXP_OPENFILES()` | Open tables and indexes |
| `FOXP_AUTOIDX([cAlias])` | Attach extra `.CDX` or `.IDX` files |

---

## Settings (`SYS(5001..5092)` and `FOXP_CONFIG()`)

Every setting has a number and a name. Use whichever you like. The defaults suit most applications.

```foxpro
? SYS(5020)                                  && read
SYS(5020, 268435456)                         && change
FOXP_CONFIG("maxStringBytes", 268435456)     && same thing, by name
```

<details>
<summary><b>Show all settings</b></summary>

| `SYS()` code | `FOXP_CONFIG()` name | Default | What it controls |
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
| `SYS(5097)` | `"selectCursorMode"` | `0` | Default `NOFILTER` (`1`) or `READWRITE` (`2`) for `SELECT ... INTO CURSOR` statements without an explicit clause |
| `SYS(5098)` | `"longGetEnv"` | `1` | Unlimited-length UTF-8 `GETENV()` (>255 chars). Also `FGETS()` supports lines >8,192 bytes up to `SYS(5021)`, and `FOXP_STRCMP(c1, c2 [, lIgnoreCase])` compares >16 MB strings |
| `SYS(5099)` | `"onQuit"` | `""` | Optional VFP command executed automatically before `QUIT` |
| `SYS(5100)` / `SYS(5101)` | `"previewPrintBtn"` / `"previewCloseBtn"` | `1 / 1` | Enable (`1`) or disable (`0`) the Print and Close buttons on the Print Preview toolbar |
| `SYS(5102)` | `"autoMsgPumpMs"` | `0` | Automatic Windows message pumping interval in ms (`10..60000`, `0`=off) during long I/O loops |
| `SYS(5103)` | `"longFullPath"` | `1` | `FULLPATH()` support for >250-char and Unicode paths |
| `SYS(5104)` | `"setLibPrg"` | `1` | Automatically redirect `SET LIBRARY TO <file>.prg [ADDITIVE]` to `SET PROCEDURE TO` |
| `SYS(5105)` | `"tempPath"` | OS `TEMP` | Get or override the process `TEMP`/`TMP` directory at runtime (auto-creates folders) |
| `SYS(5106)` | `"autoCreateDir"` | `0` | Auto-create missing parent folders when creating files/tables (`CREATE TABLE`, `COPY TO`, `STRTOFILE()`) |
| `SYS(5107)` | `"clearProgOnCd"` | `0` | Run `CLEAR PROGRAM` automatically after `CD`, so programs from the old folder are not reused |
| `SYS(5108)` | `"largeAdir"` | `1` | `ADIR()` reports exact sizes of files over 2 GB and Unicode names |
| `SYS(5109)` | `"getWordDelim"` | `1` | `GETWORDNUM()`/`GETWORDCOUNT()` with custom delimiters also treat CR/LF as delimiters |
| `SYS(5110)` | `"textToPrivate"` | `0` | `TEXT TO <var>` declares the variable PRIVATE when it is not declared |
| `SYS(5111)` | `"copyFileCase"` | `1` | `COPY FILE` keeps the upper/lower case of the target file name |
| `SYS(5112)` | `"fastStrConv"` | `1` | Faster, crash-safe `STRCONV()` for large strings |
| `SYS(5113)` | `"safeDbcs"` | `1` | `LEFTC()`/`RATC()` never split a double-byte character; `LEFTC(x, 0)` returns "" |
| `SYS(5114)` | `"unionBlockSize"` | `1` | `SELECT … UNION` with memo fields uses `SET BLOCKSIZE TO 1`, avoiding memo corruption |
| `SYS(5115)` | `"sqlMinMax"` | `1` | `MAX(a, b)`/`MIN(a, b)` with two or more arguments work inside SQL (VFP gives error 1300) |
| `SYS(5116)` | `"replace127"` | `1` | `REPLACE` with more than 127 fields works |
| `SYS(5117)` | `"noHandle0"` | `1` | `FOPEN()`/`FCREATE()` never return handle 0 |
| `SYS(5118)` | `"safeSys2017"` | `0` | `SYS(2017)` computed by FoxPlus, including memo fields. Values differ from VFP's own, so it is off by default |
| `SYS(5119)` | `"safeSys2901"` | `1` | `SYS(2901)` outside 0..65535 gives error 11 instead of crashing |
| `SYS(5120)` | `"longSetFn"` | `1` | `SET("FILTER")` over 255 characters works (no error 18) |
| `SYS(5121)` | `"fixSys2001"` | `1` | `SYS(2001, "INDEX")` and `SYS(2001, "FILTER")` return the real values |
| `SYS(5122)` | `"largeDir"` | `0` | `DIR` shows exact sizes of files over 2 GB, in FoxPlus's own listing format |
| `SYS(5123)` | `"fastDefaults"` | `0` | Sets `SYS(3055, 2040)` and `SET ODOMETER TO 1000` |
| `SYS(5124)` | `"strictFullPath"` | `0` | Kept for compatibility; has no effect (VFP 9 SP2 already gives error 1 for a missing full path) |
| `SYS(5125)` | `"sqlMaxFix"` | `1` | SQL Server `VARCHAR(MAX)`/`NVARCHAR(MAX)` arrive as Memo and `VARBINARY(MAX)` as Blob with Native Client 11 and ODBC Driver 17/18, instead of an empty C(0) field. Load FoxPlus before the first SQL connection |
| `SYS(5126)` | `"sftpStrictHostKey"` | `0` | `1` = `SFTP_CONNECT` accepts only servers already in `known_hosts`. `0` = a new server's key is saved on first contact; a changed key is always refused |

</details>

---

## Licensing and deployment

**End users do not need a licence file.** A protected EXE built by a licensed developer carries its own permission. Ship these together:

- your protected `.EXE`
- `FoxPlus.fll` and `FoxPlus64.exe`
- the standard VFP 9 SP2 runtime files

A protected EXE has no 90-day limit. An EXE built without protection, and shipped without a licence file, runs as a trial and stops working when the trial ends.

**Building a project that calls FoxPlus functions:** add `FoxPlus.fll` to the project and mark it **Excluded**. Otherwise VFP's Project Manager does not know the FoxPlus functions, and `BUILD` stops with a "Locate File: Unable to find Unknown FOXP_…" prompt for each one.

```foxpro
loProj = _VFP.ActiveProject
loProj.Files.Add("FoxPlus.fll")
loProj.Files("FoxPlus.fll").Exclude = .T.
```

**Developers** activate their own PC with a `foxplus.lic` file. FoxPlus looks for it in this order:

1. the path in the `FOXPLUS_LICENSE` environment variable
2. the folder with `FoxPlus.fll`
3. the folder with the running EXE
4. `%LOCALAPPDATA%\FoxPlus\`
5. `%ProgramData%\FoxPlus\`

**Without a licence file, FoxPlus runs as a trial version.** Every function works, but protected `BUILD EXE` is off, and the trial ends 90 days after the FLL was built. After that the functions are locked until you add a licence. A licence file that is expired, damaged or made for another PC is refused; it does not become a trial.

| Function | What it does |
| :--- | :--- |
| `LICENSE_MACHINEID()` | Code for this PC; send it when you request a licence |
| `LICENSE_STATUS()` | Licence state, owner and expiry, as JSON; `trial` is `true` without a licence file |
| `LICENSE_ACTIVATE(cFileOrJson)` | Activate for this session |
| `TERMS_STATUS()`, `TERMS_SHOW([lForce])`, `TERMS_RESET()` | Terms and conditions prompt |

---

## Legal disclaimer

Please review [`DISCLAIMER.txt`](./DISCLAIMER.txt) before using or distributing `FoxPlus`:

1. **Provided "AS IS" (Beta, No Warranty):** `FoxPlus.fll` (Beta, 90-day trial unless licensed), `FoxPlus64.exe`, `FoxPlus.prg`, tools, and sample scripts are provided **"AS IS"** without express or implied warranties of any kind.
2. **No Liability for Data Loss or Issues:** The author/developer is **not responsible** for any data loss, `.DBF`/`.FPT`/`.CDX` or file corruption, printing/hardware errors, security incidents, downtime, lost profits, or any direct/indirect/consequential damages arising from using or being unable to use this utility.
3. **Mandatory Developer Testing & Backups:** Before shipping to production, application developers are solely responsible for maintaining full verified backups and thoroughly testing every feature they use (database I/O, multi-user LAN locking, protected `.EXE` builds, real Excel/PDF files, live email/network endpoints, physical printers/serial ports, and clean target Windows PCs).
4. **First-Time Development-Mode Popup (`TERMS_*`):** When first loaded in the VFP 9 IDE (`vfp9.exe`), `FoxPlus.fll` displays the Terms & Legal Disclaimer dialog and records acceptance date/time (UTC & local) in `HKCU\Software\FoxPlus\TermsAcceptance` and `%LOCALAPPDATA%\FoxPlus\terms_accepted.json` (inspect/re-test via `TERMS_STATUS()`, `TERMS_SHOW([lForce])`, `TERMS_RESET()`). Compiled end-user `.EXE` apps never show this popup.
