* ============================================================================
* Sample 18: 64-Bit mmap SQLite3 WAL Storage Engine (DBX_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\18_sidecar_64bit_sqlite_dbx.prg
* Silent output capture:
*   DO samples\18_sidecar_64bit_sqlite_dbx.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcDb, lnDb, lcInfo, lcSql, lnC, lnRows, lcWideJson, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcDb = ADDBS(SYS(2023)) + "foxp_dbx_" + SYS(2015) + ".db"
lnDb = DBX_OPEN(m.lcDb, 128, 16)
lcInfo = DBX_INFO(m.lnDb)

lcSql = "CREATE TABLE orders (id INT PRIMARY KEY, party TEXT"
FOR lnC = 3 TO 280
    lcSql = m.lcSql + ", c" + TRANSFORM(m.lnC) + " INT"
ENDFOR
= DBX_EXEC(m.lnDb, m.lcSql + ");")
= DBX_EXEC(m.lnDb, "INSERT INTO orders (id, party, c280) VALUES (1, '" + REPLICATE("UTF8_", 80) + "', 28077);")

lnRows     = DBX_TOCURSOR(m.lnDb, "SELECT id, party, c280 FROM orders", "curSmpDbX", 1, 200)
lcWideJson = DBX_QUERYJSON(m.lnDb, "SELECT id, c280 FROM orders")

llOk = (m.lnDb > 0 AND '"is64Bit":true' $ m.lcInfo AND m.lnRows == 1 AND ;
        curSmpDbX.c280 == 28077 AND LEN(curSmpDbX.party) == 400 AND '"c280":28077' $ m.lcWideJson)

tcOutput = "DBX Rows=" + TRANSFORM(m.lnRows) + " | c280=" + TRANSFORM(curSmpDbX.c280) + ;
           " | PartyLen=" + TRANSFORM(LEN(curSmpDbX.party)) + " | JSON=" + m.lcWideJson

IF !m.tlSilent
    MESSAGEBOX(m.lcInfo, 64, "Sample 18: 64-Bit SQLite3 (DBX_*)")
ENDIF

USE IN SELECT("curSmpDbX")
= DBX_CLOSE(m.lnDb)
= MEMX_STOP()
ERASE (m.lcDb)
ERASE (m.lcDb + "-wal")
ERASE (m.lcDb + "-shm")
tlPassed = m.llOk
RETURN m.llOk
