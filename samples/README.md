# FoxPlus Sample Scripts (Beta — Per-Functionality Examples)

Each file in `samples\` is a standalone, runnable 32-Bit xBase `.prg` demonstrating one feature area (compatible with the **Beta** build of `FoxPlus.fll`, which expires 90 days after creation).

> [!WARNING]
> **Notice:** `FoxPlus` and these sample scripts are provided **"AS IS"**. Always run tests on non-production copies with verified backups — the author/developer is **not responsible for any data loss or issues**; application developers must thoroughly test all used features before moving into production (see [`../DISCLAIMER.txt`](../DISCLAIMER.txt)).

## How to Run Any Single Sample

In 32-Bit xBase Command Window:

```foxpro
CD C:\FoxPlus
DO samples\01_quickstart_set_commands.prg
```

To run silently and capture its output string (`lcOut`) and pass status (`llOk`):

```foxpro
DO samples\01_quickstart_set_commands.prg WITH .T., llOk, lcOut
? llOk, lcOut
```

---

## How to Run All 46 Samples & Capture Output

```foxpro
CD C:\FoxPlus
DO samples\run_all_samples.prg
```

All pass/fail results and printed outputs are saved to `samples\sample_outputs.txt`.

---

## Creating a Test 4 GB or 10 GB `.DBF` + Large `.FPT` File

Use `samples\29_create_4gb_dbf_and_large_fpt.prg` (4 GB native / >4 GB) or `samples\45_create_10gb_dbf_test.prg` (dedicated **10.00 GB `.DBF` + 2.50 GB `.FPT`**) to generate large test tables quickly:

```foxpro
CD C:\FoxPlus

* 1) Default 4 GB test (fast NTFS sparse <1s, <1 MB actual disk, keeps test_4gb.dbf + test_4gb.fpt in samples\big_dbf_test\):
DO samples\29_create_4gb_dbf_and_large_fpt.prg

* 2) Dedicated 10 GB test (fast NTFS sparse <1s, <1 MB actual disk, keeps test_10gb.dbf + test_10gb.fpt in samples\big_dbf_10gb_test\):
DO samples\45_create_10gb_dbf_test.prg

* 3) Custom target folder & sizes (Param4=folder, Param5=DBF GB, Param6=FPT GB, Param7=keep, Param8=realDisk):
DO samples\29_create_4gb_dbf_and_large_fpt.prg WITH .F., llOk, lcOut, "D:\BigTest", 3.90, 2.50, .T., .F.
DO samples\45_create_10gb_dbf_test.prg WITH .F., llOk, lcOut, "D:\BigTest10G", 10.00, 2.50, .T., .F.

* 4) Real physical disk bytes (allocates full bytes on disk — takes several seconds/minutes):
DO samples\29_create_4gb_dbf_and_large_fpt.prg WITH .F., llOk, lcOut, "D:\BigTest", 3.90, 2.50, .T., .T.
DO samples\45_create_10gb_dbf_test.prg WITH .F., llOk, lcOut, "D:\BigTest10G", 10.00, 2.50, .T., .T.
```

---

## Sample Catalog

| # | Functionality | Sample Script | Run Command |
| :---: | :--- | :--- | :--- |
| 01 | Zero-API Quick Start & `SET UNICODE/LARGEDBF/PROTECTION` | `01_quickstart_set_commands.prg` | `DO samples\01_quickstart_set_commands.prg` |
| 02 | Screen-Centered Rich HTML `MESSAGEBOX()` | `02_rich_html_messagebox.prg` | `DO samples\02_rich_html_messagebox.prg` |
| 03 | Default UTF-8 Strings, Form UI & Unicode File I/O | `03_unicode_ui_and_files.prg` | `DO samples\03_unicode_ui_and_files.prg` |
| 04 | Native PKZIP / Deflate Password & Progress Callback | `04_zip_unzip_password_progress.prg` | `DO samples\04_zip_unzip_password_progress.prg` |
| 05 | Bidirectional UTF-8 JSON (`JSON()`) | `05_json_bidirectional.prg` | `DO samples\05_json_bidirectional.prg` |
| 06 | Hashes (MD5/SHA-1/256/384/512/SHA-3/CRC32) & HMAC | `06_hashes_and_hmac.prg` | `DO samples\06_hashes_and_hmac.prg` |
| 07 | AES-256-GCM / ChaCha20, RSA-2048 & Windows DPAPI | `07_encryption_rsa_dpapi.prg` | `DO samples\07_encryption_rsa_dpapi.prg` |
| 08 | Multi-Threading Engine with Progress & Finish Callbacks | `08_multithreading_callbacks.prg` | `DO samples\08_multithreading_callbacks.prg` |
| 09 | Zero-Touch Unicode `.FRX` Reporting (`REPORT FORM`) | `09_unicode_frx_reporting.prg` | `DO samples\09_unicode_frx_reporting.prg` |
| 10 | Animated GIFs on `Image` & `CommandButton` | `10_animated_gif_controls.prg` | `DO samples\10_animated_gif_controls.prg` |
| 11 | DBF Corruption Guard, Flush & Auto-Repair (`DBF_*`) | `11_dbf_guard_and_repair.prg` | `DO samples\11_dbf_guard_and_repair.prg` |
| 12 | Native 4 GB `.DBF` (`SET LARGEDBF`), `LF_*` & 300-Col `SQLX_*` | `12_largedbf_4gb_and_sqlx.prg` | `DO samples\12_largedbf_4gb_and_sqlx.prg` |
| 13 | IEEE-754 Precision Math, `SYS(50xx)`, `FOXP_CONFIG()` & `U8_INSET()` | `13_runtime_sys5xxx_and_math.prg` | `DO samples\13_runtime_sys5xxx_and_math.prg` |
| 14 | Anti-Hook Guard, `SET PROTECTION` & `BUILD EXE` Seal | `14_antihook_and_exe_protection.prg` | `DO samples\14_antihook_and_exe_protection.prg` |
| 15 | Authenticode & PKCS#7 Digital Signing (`CERT_*`, `SIGN_*`) | `15_code_signing_pfx_and_store.prg` | `DO samples\15_code_signing_pfx_and_store.prg` |
| 16 | Direct 32-bit In-Process `.NET` Calls (Zero COM) | `16_dotnet_32bit_no_com.prg` | `DO samples\16_dotnet_32bit_no_com.prg` |
| 17 | 64-Bit Companion Sidecar RAM (`>4 GB`) & KV (`MEMX_*`) | `17_sidecar_64bit_memory_kv.prg` | `DO samples\17_sidecar_64bit_memory_kv.prg` |
| 18 | 64-Bit mmap SQLite3 WAL Storage Engine (`DBX_*`) | `18_sidecar_64bit_sqlite_dbx.prg` | `DO samples\18_sidecar_64bit_sqlite_dbx.prg` |
| 19 | 64-Bit ODBC Bridge (`ODBCX_*`) | `19_sidecar_64bit_odbc.prg` | `DO samples\19_sidecar_64bit_odbc.prg` |
| 20 | 64-Bit `.NET` CLR Host Bridge (`DOTNETX_*`) | `20_sidecar_64bit_dotnet.prg` | `DO samples\20_sidecar_64bit_dotnet.prg` |
| 21 | 64-Bit WinForms UI Control Host (`UIX_*`) | `21_sidecar_64bit_winforms_ui.prg` | `DO samples\21_sidecar_64bit_winforms_ui.prg` |
| 22 | Clean-Room `>4 GB` `.DBF`/`.FPT` Engine (`USEX`, `DBFX_*`) | `22_dbfx_over_4gb_tables.prg` | `DO samples\22_dbfx_over_4gb_tables.prg` |
| 23 | Native `>16 MB` Strings (`SYS(5020)` / `SB_*`) | `23_native_strings_over_16mb.prg` | `DO samples\23_native_strings_over_16mb.prg` |
| 24 | Base64 Encode, Decode & File Streaming (`BASE64_*`) | `24_base64_encode_decode_files.prg` | `DO samples\24_base64_encode_decode_files.prg` |
| 25 | UUID (`v4`/`v7`), GUID & Monotonic ULID | `25_uuid_guid_ulid.prg` | `DO samples\25_uuid_guid_ulid.prg` |
| 26 | FTP, FTPS / FTPES & SFTP Client Engine (`FTP_*`, `SFTP_CONNECT`) | `26_ftp_ftps_sftp.prg` | `DO samples\26_ftp_ftps_sftp.prg` |
| 27 | 32-Bit xBase IDE IntelliSense Setup (`FoxCode.dbf`) | `27_intellisense_setup.prg` | `DO samples\27_intellisense_setup.prg` |
| 28 | App-Bound EXE Runtime & Developer Licensing (`LICENSE_*`) | `28_licensing_and_app_binding.prg` | `DO samples\28_licensing_and_app_binding.prg` |
| 29 | Create Test 4 GB (or `>4 GB`) `.DBF` + Large `.FPT` File | `29_create_4gb_dbf_and_large_fpt.prg` | `DO samples\29_create_4gb_dbf_and_large_fpt.prg` |
| 30 | Zero-Office Excel `.XLSX` & RFC-4180 `.CSV` Engine | `30_xlsx_and_csv_engine.prg` | `DO samples\30_xlsx_and_csv_engine.prg` |
| 31 | Pure C++ / GDI+ PDF Create, Merge, Split, Watermark & FRX->PDF | `31_pdf_create_merge_split_watermark.prg` | `DO samples\31_pdf_create_merge_split_watermark.prg` |
| 32 | SMTP Schannel TLS/OAuth2 Email & IMAP Client | `32_smtp_mail_and_imap.prg` | `DO samples\32_smtp_mail_and_imap.prg` |
| 33 | Full HTTP/HTTPS Upload, JWT (`HS256`/`RS256`) & WebSocket | `33_http_jwt_and_websocket.prg` | `DO samples\33_http_jwt_and_websocket.prg` |
| 34 | Zero-Font ISO-18004 QR Code & 1D Linear Barcodes | `34_qr_and_barcodes.prg` | `DO samples\34_qr_and_barcodes.prg` |
| 35 | Future-Proof Pure C++ UTF-8 Regex Engine | `35_native_regex_engine.prg` | `DO samples\35_native_regex_engine.prg` |
| 36 | Modern Explorer File/Folder Dialogs & Embedded WebView | `36_modern_dialogs_and_webview.prg` | `DO samples\36_modern_dialogs_and_webview.prg` |
| 37 | Raw Thermal/ZPL Spooler Printer & OCX-Free Serial Ports | `37_raw_printer_and_serial_ports.prg` | `DO samples\37_raw_printer_and_serial_ports.prg` |
| 38 | Real-Time Folder Watcher (`WATCH_*`) | `38_realtime_folder_watcher.prg` | `DO samples\38_realtime_folder_watcher.prg` |
| 39 | Inbox WIC Image Info, Resize, Crop & Convert (`IMG_*`) | `39_image_processing_wic.prg` | `DO samples\39_image_processing_wic.prg` |
| 40 | Fast `O(1)` UTF-8 HashMap Engine (`MAP_*`) | `40_fast_hashmap_engine.prg` | `DO samples\40_fast_hashmap_engine.prg` |
| 41 | UTC Millisecond DateTime & Timezones (`DT_*`, `TICK_MS`) | `41_utc_timezone_datetime.prg` | `DO samples\41_utc_timezone_datetime.prg` |
| 42 | UTF-8 XML Parser, XPath & Bidirectional XML <-> JSON | `42_xml_xpath_and_json.prg` | `DO samples\42_xml_xpath_and_json.prg` |
| 43 | RFC 6238 2FA Authenticator (`TOTP_*`) & Credential Vault (`CRED_*`) | `43_totp_2fa_and_credential_vault.prg` | `DO samples\43_totp_2fa_and_credential_vault.prg` |
| 44 | Embedded Local HTTP / Webhook REST Server (`HTTPSRV_*`) | `44_embedded_http_rest_server.prg` | `DO samples\44_embedded_http_rest_server.prg` |
| 45 | Create Test 10 GB `.DBF` + Large `.FPT` File (`USEX`/`DBFX_*`) | `45_create_10gb_dbf_test.prg` | `DO samples\45_create_10gb_dbf_test.prg` |
| 46 | Plain `USE` / `BROWSE` on a 10 GB `.DBF` (optional automatic `USEX` / `BROWSEX`, turned on with `SYS(5088, 2)`) | `46_auto_use_over_4gb.prg` | `DO samples\46_auto_use_over_4gb.prg` |
| 47 | Win32 System Suite (`REG_*`, `INI_*`, `NET_*`, `PROC_*`, `PRINTER_*`, `SVC_*`, `SYS_*`, `PWR_*`, `MON_*`, `WIN_*`, `KBD_*`) | `47_win32_system_suite.prg` | `DO samples\47_win32_system_suite.prg` |
