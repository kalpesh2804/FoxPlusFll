LPARAMETERS tcMode, tnMB
LOCAL lcDir, lcDbf, lcSeed, lnRows, t0, i, n, s, lnStep, lnHit, lnMid, lcPad
lcDir = "D:\FoxPlusTest\bench\data\"
IF !DIRECTORY(m.lcDir)
 MD (m.lcDir)
ENDIF
lcDbf = m.lcDir + "b" + TRANSFORM(m.tnMB) + m.tcMode + ".dbf"
lcSeed = m.lcDir + "seed.dbf"
lnRows = INT(m.tnMB * 1048.576)
TRY
 ERASE (FORCEEXT(m.lcDbf, "*"))
CATCH
ENDTRY
=RES("info", 0, "mode=" + m.tcMode + " rows=" + TRANSFORM(m.lnRows) + " start=" + TTOC(DATETIME()))

* --- seed chunk: 50,000 rows x 1,000 bytes (native, not timed) ---
IF !FILE(m.lcSeed)
 CREATE TABLE (m.lcSeed) FREE (id I, grp I, amt N(12,2), dt D, code C(20), payload C(250), pad1 C(250), pad2 C(250), pad3 C(201))
 lcPad = REPLICATE("A", 250)
 FOR i = 1 TO 50000
  INSERT INTO seed VALUES (m.i, (m.i % 100) + 1, (m.i % 1000) + 0.25, {^2026-01-01} + (m.i % 365), ;
   "CODE_" + PADL(m.i, 10, "0"), "Payload " + TRANSFORM(m.i), m.lcPad, m.lcPad, LEFT(m.lcPad, 201))
 ENDFOR
 USE IN seed
ENDIF

* 1. Create table and fill with APPEND FROM
t0 = SECONDS()
IF m.tcMode = "X"
 =DBFX_CREATE(m.lcDbf, "id I, grp I, amt N(12,2), dt D, code C(20), payload C(250), pad1 C(250), pad2 C(250), pad3 C(201)")
 USEX (m.lcDbf) IN 0 ALIAS bt EXCLUSIVE
 SELECT bt
ELSE
 CREATE TABLE (m.lcDbf) FREE (id I, grp I, amt N(12,2), dt D, code C(20), payload C(250), pad1 C(250), pad2 C(250), pad3 C(201))
 USE
 USE (m.lcDbf) IN 0 ALIAS bt EXCLUSIVE
 SELECT bt
ENDIF
DO WHILE RECCOUNT() < m.lnRows
 IF m.lnRows - RECCOUNT() >= 50000
  APPEND FROM (m.lcSeed)
 ELSE
  n = m.lnRows - RECCOUNT()
  APPEND FROM (m.lcSeed) FOR id <= m.n
 ENDIF
ENDDO
=RES("create_append_from", SECONDS() - m.t0, TRANSFORM(RECCOUNT()) + " rows, " + TRANSFORM(ROUND((HEADER() + RECCOUNT() * RECSIZE()) / 1048576, 0)) + " MB")

* 2. REPLACE ALL (unique ids)
t0 = SECONDS()
REPLACE ALL id WITH RECNO(), grp WITH (RECNO() % 100) + 1
=RES("replace_all_2_fields", SECONDS() - m.t0, "")

* 3. COUNT FOR (full scan, no index)
t0 = SECONDS()
COUNT FOR grp = 42 TO n
=RES("count_for_noindex", SECONDS() - m.t0, TRANSFORM(m.n))

* 4. SUM (full scan)
t0 = SECONDS()
SUM amt TO s
=RES("sum_all", SECONDS() - m.t0, TRANSFORM(m.s))

* 5. SCAN loop in xBase code
t0 = SECONDS()
s = 0
n = 0
SCAN
 s = m.s + amt
 n = m.n + 1
ENDSCAN
=RES("scan_loop", SECONDS() - m.t0, TRANSFORM(m.n))

* 6. INDEX ON
t0 = SECONDS()
INDEX ON id TAG id
=RES("index_on_int", SECONDS() - m.t0, TRANSFORM(TAGCOUNT()))

* 7. 2,000 SEEKs spread over the table
lnStep = MAX(1, INT(RECCOUNT() / 2000))
lnHit = 0
t0 = SECONDS()
FOR i = 1 TO 2000
 IF SEEK(MIN(RECCOUNT(), m.i * m.lnStep)) AND id = MIN(RECCOUNT(), m.i * m.lnStep)
  lnHit = m.lnHit + 1
 ENDIF
ENDFOR
=RES("seek_2000", SECONDS() - m.t0, TRANSFORM(m.lnHit))

* 8. 2,000 GO + field read, no order
SET ORDER TO 0
lnHit = 0
t0 = SECONDS()
FOR i = 1 TO 2000
 GO (MIN(RECCOUNT(), (m.i * 7919 * m.lnStep) % RECCOUNT() + 1))
 IF id = RECNO()
  lnHit = m.lnHit + 1
 ENDIF
ENDFOR
=RES("go_random_2000", SECONDS() - m.t0, TRANSFORM(m.lnHit))

* 9. LOCATE near the end (no index)
t0 = SECONDS()
n = RECCOUNT() - 5
LOCATE FOR id = m.n
=RES("locate_noindex", SECONDS() - m.t0, TRANSFORM(RECNO()))

* 10. SQL SELECT with WHERE + GROUP BY
t0 = SECONDS()
SELECT grp, COUNT(*) AS cnt, SUM(amt) AS tot FROM bt WHERE grp = 42 GROUP BY grp INTO CURSOR q1
=RES("sql_where_group", SECONDS() - m.t0, TRANSFORM(q1.cnt))
USE IN q1
SELECT bt

* 11. SQL SELECT GROUP BY over all rows (100 groups)
t0 = SECONDS()
SELECT grp, COUNT(*) AS cnt, SUM(amt) AS tot FROM bt GROUP BY grp INTO CURSOR q2
=RES("sql_group_all", SECONDS() - m.t0, TRANSFORM(RECCOUNT("q2")))
USE IN q2
SELECT bt

* 12. REPLACE NEXT 10,000 in the middle
lnMid = INT(RECCOUNT() / 2)
GO (m.lnMid)
t0 = SECONDS()
REPLACE NEXT 10000 amt WITH amt + 1
=RES("replace_next_10000", SECONDS() - m.t0, "")

* 13. APPEND BLANK + REPLACE x 1,000
t0 = SECONDS()
FOR i = 1 TO 1000
 APPEND BLANK
 REPLACE id WITH RECNO(), grp WITH 999
ENDFOR
=RES("append_blank_1000", SECONDS() - m.t0, TRANSFORM(RECCOUNT()))

CLOSE TABLES ALL
=DBFX_CLOSE("ALL")
=RES("size_bytes", 0, TRANSFORM(FSIZE2(m.lcDbf)))
=RES("done", 0, TTOC(DATETIME()))
RETURN

FUNCTION RES(tcOp, tnSec, tcCheck)
=STRTOFILE(m.tcOp + CHR(9) + TRANSFORM(ROUND(m.tnSec, 3)) + CHR(9) + m.tcCheck + CHR(13) + CHR(10), m.gcOut, 1)
RETURN .T.

FUNCTION FSIZE2(tcF)
LOCAL a[1]
IF ADIR(a, m.tcF) = 1
 RETURN a[1, 2]
ENDIF
RETURN -1
