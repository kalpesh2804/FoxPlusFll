* ============================================================================
* Sample 48: 2 GB & Up-to-4 GB Native Table Performance Benchmark
* ============================================================================
* Usage:
*   DO samples\48_perf_2gb_4gb_benchmark.prg                  && 50 MB quick smoke
*   DO samples\48_perf_2gb_4gb_benchmark.prg WITH 2100        && 2.05 GB boundary
*   DO samples\48_perf_2gb_4gb_benchmark.prg WITH 3840        && 3.75 GB (up-to-4GB)
*   DO samples\48_perf_2gb_4gb_benchmark.prg WITH 2100, "D:\Bench"
* ============================================================================
LPARAMETERS tnTargetMB, tcWorkDir

SET SAFETY OFF
SET TALK OFF
SET EXCLUSIVE OFF
SET DELETED OFF

IF VARTYPE(tnTargetMB) # "N" OR tnTargetMB < 5
    tnTargetMB = 50
ENDIF
IF tnTargetMB > 3900
    tnTargetMB = 3900   && Keep safe headroom under 4,294,967,295-byte native ceiling
ENDIF

IF VARTYPE(tcWorkDir) # "C" OR EMPTY(tcWorkDir)
    tcWorkDir = ADDBS(SYS(2023)) + "FoxPlusPerfBench"
ENDIF
tcWorkDir = ADDBS(ALLTRIM(tcWorkDir))
IF !DIRECTORY(tcWorkDir)
    MD (tcWorkDir)
ENDIF

* Load FoxPlus.fll (from current dir or parent dir if launched from samples\)
LOCAL lcFll
lcFll = IIF(FILE("FoxPlus.fll"), FULLPATH("FoxPlus.fll"), FULLPATH("..\FoxPlus.fll"))
SET LIBRARY TO (lcFll) ADDITIVE

* Enable native 2 GB -> 4 GB support + recommended VFP 9 buffer pool
=SYS(3050, 1, 128 * 1024 * 1024)
=SYS(3050, 2,  64 * 1024 * 1024)
=FOXP_SYS(5002, 1)
=FOXP_SYS(5005, 1)
=FOXP_SYS(5088, 0)   && Stay in native up-to-4GB mode

LOCAL lcDbf, lcRep, lcLog, lnRows, lnPass, lnFail
lcDbf  = tcWorkDir + "bench_" + TRANSFORM(INT(tnTargetMB)) + "mb.dbf"
lcRep  = tcWorkDir + "perf_report_" + TRANSFORM(INT(tnTargetMB)) + "MB.txt"
lnRows = INT(tnTargetMB * 1048.576)   && 1,000 bytes/row -> ~1 MB per 1,048.576 rows
lnPass = 0
lnFail = 0

lcLog = "=== FoxPlus Native Up-to-4GB Performance Benchmark ===" + CHR(13)+CHR(10) + ;
        "Timestamp : " + TTOC(DATETIME()) + CHR(13)+CHR(10) + ;
        "Target    : " + TRANSFORM(INT(tnTargetMB)) + " MB (" + TRANSFORM(lnRows) + " rows x 1000 B)" + CHR(13)+CHR(10) + ;
        "WorkDir   : " + tcWorkDir + CHR(13)+CHR(10) + ;
        "SYS(5002) : " + FOXP_SYS(5002) + "  SYS(5005): " + FOXP_SYS(5005) + ;
        "  SYS(5094): " + FOXP_SYS(5094) + "  SYS(5095): " + FOXP_SYS(5095) + CHR(13)+CHR(10) + ;
        REPLICATE("-", 72) + CHR(13)+CHR(10)

* ----------------------------------------------------------------------------
* Step 1: Build test table (1,000 bytes/row) using fast batched INSERT
* ----------------------------------------------------------------------------
LOCAL t0, tCreate, i, lnBatch, lcPad1, lcPad2, lcPad3, ldBase
DELETE FILE (FORCEEXT(lcDbf, "*"))
lcPad1 = REPLICATE("A", 250)
lcPad2 = REPLICATE("B", 250)
lcPad3 = REPLICATE("C", 201)
ldBase = {^2026-01-01}

=FOXP_SYS(5094, 0)   && Disable periodic flush during bulk creation
t0 = SECONDS()
CREATE TABLE (lcDbf) FREE ( ;
    id      I, ;
    grp     I, ;
    amt     N(12,2), ;
    dt      D, ;
    code    C(20), ;
    payload C(250), ;
    pad1    C(250), ;
    pad2    C(250), ;
    pad3    C(201) )

* Seed 1,000 template rows, then multiply via APPEND FROM for very fast multi-GB generation
LOCAL lnSeed, lcSeedDbf
lnSeed = MIN(1000, lnRows)
FOR i = 1 TO lnSeed
    INSERT INTO (ALIAS()) VALUES (i, (i % 100) + 1, (i % 100) + 0.50, ldBase + (i % 365), ;
        "CODE_" + PADL(i, 10, "0"), "Payload #" + TRANSFORM(i) + REPLICATE("X", 200), lcPad1, lcPad2, lcPad3)
ENDFOR
IF lnRows > lnSeed
    lcSeedDbf = tcWorkDir + "seed_chunk.dbf"
    COPY TO (lcSeedDbf)
    * Grow chunk up to 50,000 rows (~50 MB) for fast multi-GB append
    DO WHILE RECCOUNT() < MIN(50000, lnRows)
        APPEND FROM (lcSeedDbf)
    ENDDO
    COPY TO (lcSeedDbf)
    DO WHILE RECCOUNT() < lnRows
        IF lnRows - RECCOUNT() >= 50000
            APPEND FROM (lcSeedDbf)
        ELSE
            APPEND FROM (lcSeedDbf) FOR RECNO() <= (lnRows - RECCOUNT())
            EXIT
        ENDIF
    ENDDO
    DELETE FILE (FORCEEXT(lcSeedDbf, "*"))
    * Assign unique sequential IDs
    REPLACE ALL id WITH RECNO(), grp WITH (RECNO() % 100) + 1
ENDIF
LOCAL lnFileBytes, lnFileMB
lnFileBytes = HEADER() + RECCOUNT() * RECSIZE() + 1
lnFileMB    = lnFileBytes / (1024 * 1024)
FLUSH FORCE
USE
tCreate = SECONDS() - t0
=FOXP_SYS(5094, 5000)

lcLog = lcLog + "1. Create Table : " + TRANSFORM(tCreate, "9999.999") + "s  (Actual size: " + ;
        TRANSFORM(lnFileMB, "9999.9") + " MB)" + CHR(13)+CHR(10)

* ----------------------------------------------------------------------------
* Step 2: Sequential SCAN + SUM — SYS(5095)=0 vs SYS(5095)=1 (Exclusive)
* ----------------------------------------------------------------------------
LOCAL tScanOff, tScanOn, nSumOff, nSumOn, nCntOff, nCntOn

=FOXP_SYS(5095, 0)
USE (lcDbf) EXCLUSIVE ALIAS b1
t0 = SECONDS()
nSumOff = 0
nCntOff = 0
SCAN
    nSumOff = nSumOff + amt
    nCntOff = nCntOff + 1
ENDSCAN
tScanOff = SECONDS() - t0
USE

=FOXP_SYS(5095, 1)
USE (lcDbf) EXCLUSIVE ALIAS b1
t0 = SECONDS()
nSumOn = 0
nCntOn = 0
SCAN
    nSumOn = nSumOn + amt
    nCntOn = nCntOn + 1
ENDSCAN
tScanOn = SECONDS() - t0
USE

IF nCntOff = nCntOn AND ABS(nSumOff - nSumOn) < 0.01
    lnPass = lnPass + 1
    lcLog = lcLog + "2. Excl SCAN+SUM: PASS  CacheOFF=" + TRANSFORM(tScanOff,"999.999") + "s  CacheON=" + ;
            TRANSFORM(tScanOn,"999.999") + "s  (rows=" + TRANSFORM(nCntOn) + ")" + CHR(13)+CHR(10)
ELSE
    lnFail = lnFail + 1
    lcLog = lcLog + "2. Excl SCAN+SUM: FAIL  cnt=" + TRANSFORM(nCntOff) + "/" + TRANSFORM(nCntOn) + CHR(13)+CHR(10)
ENDIF

* ----------------------------------------------------------------------------
* Step 3: Build CDX Indexes (ID, GRP)
* ----------------------------------------------------------------------------
LOCAL tIdx
USE (lcDbf) EXCLUSIVE ALIAS b1
t0 = SECONDS()
INDEX ON id  TAG id
INDEX ON grp TAG grp
tIdx = SECONDS() - t0
USE
lcLog = lcLog + "3. INDEX ON 2x  : " + TRANSFORM(tIdx, "9999.999") + "s" + CHR(13)+CHR(10)

* ----------------------------------------------------------------------------
* Step 4: Random GO + Indexed SEEK (including >2GB tail if table >2GB)
* ----------------------------------------------------------------------------
LOCAL tSeek, lnProbes, lnStep, lnTarget, lnFound
lnProbes = 2000
USE (lcDbf) SHARED ALIAS b1 ORDER TAG id
lnStep = MAX(1, INT(RECCOUNT() / lnProbes))
lnFound = 0
t0 = SECONDS()
FOR i = 1 TO lnProbes
    lnTarget = MIN(RECCOUNT(), i * lnStep)
    IF SEEK(lnTarget, "b1", "id") AND b1.id = lnTarget
        lnFound = lnFound + 1
    ENDIF
ENDFOR
tSeek = SECONDS() - t0
USE

IF lnFound = lnProbes
    lnPass = lnPass + 1
    lcLog = lcLog + "4. Random SEEK  : PASS  " + TRANSFORM(lnProbes) + " seeks in " + TRANSFORM(tSeek,"999.999") + "s" + CHR(13)+CHR(10)
ELSE
    lnFail = lnFail + 1
    lcLog = lcLog + "4. Random SEEK  : FAIL  found=" + TRANSFORM(lnFound) + "/" + TRANSFORM(lnProbes) + CHR(13)+CHR(10)
ENDIF

* ----------------------------------------------------------------------------
* Step 5: Rushmore SQL SELECT (WHERE grp = 42)
* ----------------------------------------------------------------------------
LOCAL tSql, lcPlan, lnSqlCnt
lcPlan = ""
=SYS(3054, 11, "lcPlan")
t0 = SECONDS()
SELECT grp, COUNT(*) AS cnt, SUM(amt) AS tot FROM (lcDbf) WHERE grp = 42 GROUP BY grp INTO CURSOR qBench
tSql = SECONDS() - t0
lnSqlCnt = IIF(RECCOUNT("qBench") > 0, qBench.cnt, 0)
USE IN SELECT("qBench")
USE IN SELECT(JUSTSTEM(lcDbf))
=SYS(3054, 0)

IF lnSqlCnt > 0
    lnPass = lnPass + 1
    lcLog = lcLog + "5. SQL SELECT   : PASS  " + TRANSFORM(tSql,"999.999") + "s  (matched=" + TRANSFORM(lnSqlCnt) + " rows)" + CHR(13)+CHR(10)
ELSE
    lnFail = lnFail + 1
    lcLog = lcLog + "5. SQL SELECT   : FAIL  matched=0" + CHR(13)+CHR(10)
ENDIF

* ----------------------------------------------------------------------------
* Step 6: Shared Cache Coherency Check on Tail Record
* (Note: Cross-session RLOCK contention is tested via 2 VFP instances / PCs)
* ----------------------------------------------------------------------------
LOCAL lnTail, lcSeen
USE (lcDbf) SHARED ALIAS s1 IN 0
USE (lcDbf) SHARED ALIAS s2 AGAIN IN 0
lnTail = RECCOUNT("s1")
SELECT s1
GO lnTail
lcSeen = ""
IF RLOCK("s1")
    REPLACE s1.code WITH "TAIL_SHARED_OK"
    UNLOCK IN s1
    SELECT s2
    GO lnTail
    lcSeen = ALLTRIM(s2.code)
ENDIF
USE IN s1
USE IN s2

IF lcSeen == "TAIL_SHARED_OK"
    lnPass = lnPass + 1
    lcLog = lcLog + "6. Shared Tail  : PASS  Update immediately visible at rec #" + TRANSFORM(lnTail) + CHR(13)+CHR(10)
ELSE
    lnFail = lnFail + 1
    lcLog = lcLog + "6. Shared Tail  : FAIL  seen='" + lcSeen + "'" + CHR(13)+CHR(10)
ENDIF

lcLog = lcLog + REPLICATE("-", 72) + CHR(13)+CHR(10) + ;
        "SUMMARY: PASS=" + TRANSFORM(lnPass) + " FAIL=" + TRANSFORM(lnFail) + CHR(13)+CHR(10)

STRTOFILE(lcLog, lcRep)
? lcLog
? "Report saved to: " + lcRep

* Clean up large benchmark table only for quick smoke runs; keep >500 MB if user wants to inspect
IF tnTargetMB <= 100
    DELETE FILE (FORCEEXT(lcDbf, "*"))
ENDIF
RETURN (lnFail = 0)
