* ============================================================================
* Sample 45: Create Test 10 GB (or >4 GB) .DBF + Large .FPT File
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\45_create_10gb_dbf_test.prg
*       -> Creates a 10.00 GB .DBF + 2.50 GB .FPT in samples\big_dbf_10gb_test\
*          (NTFS sparse = <1 MB actual disk, unique incremental records at
*           rows 1..500, 1M, 5M, 10M, 15M, 20M, and end, verified via USEX / GOX)
*          and keeps test_10gb.dbf + test_10gb.fpt on disk for your testing.
*
* Custom options:
*   DO samples\45_create_10gb_dbf_test.prg WITH .F., llOk, lcOut, "F:\BigTest10G", 10.00, 2.50, .T., .F.
*       Param 4 (tcOutFolder): Target folder (default: samples\big_dbf_10gb_test\)
*       Param 5 (tnDbfSizeGB): Target .DBF size in GB (default: 10.00 GB)
*       Param 6 (tnFptSizeGB): Target .FPT size in GB (default: 2.50 GB)
*       Param 7 (tlKeepFiles): .T. keeps files on disk (default .T. interactive, .F. in silent suite)
*       Param 8 (tlRealDisk) : .F. fast NTFS sparse (<1s); .T. writes all 22.3M unique rows physically (~12.5 GB free!)
*
* After creating test_10gb.dbf, open & browse freely across all 22.3M records:
*   USEX samples\big_dbf_10gb_test\test_10gb.dbf IN 0 ALIAS big10g
*   BROWSEX IN big10g
*
* Silent capture:
*   DO samples\45_create_10gb_dbf_test.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput, tcOutFolder, tnDbfSizeGB, tnFptSizeGB, tlKeepFiles, tlRealDisk
LOCAL lcFll, lcFolder, lcDbf, lcFpt, llKeep, llReal, lnDbfGB, lnFptGB, llOk, lcMsg, llWriteErr
LOCAL lnLf, lnRecCnt, lnTargetEnd, lnGen, lnLastBatch, lnPos, lnChunk, lcZeroChunk
LOCAL lnTotalBlk, lnHiBlk, lcBlkHdr, lcDbfxScript, lcDbfxRes
LOCAL lnFinalDbfSz, lnFinalFptSz

SET TALK OFF
SET SAFETY OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

IF VARTYPE(m.tnDbfSizeGB) != "N" OR m.tnDbfSizeGB < 4.0
    lnDbfGB = 10.00
ELSE
    lnDbfGB = m.tnDbfSizeGB
ENDIF
IF VARTYPE(m.tnFptSizeGB) != "N" OR m.tnFptSizeGB <= 0
    lnFptGB = 2.50
ELSE
    lnFptGB = m.tnFptSizeGB
ENDIF
llReal = (VARTYPE(m.tlRealDisk) == "L" AND m.tlRealDisk)
IF VARTYPE(m.tlKeepFiles) == "L"
    llKeep = m.tlKeepFiles
ELSE
    llKeep = !m.tlSilent
ENDIF

IF VARTYPE(m.tcOutFolder) == "C" AND !EMPTY(m.tcOutFolder)
    lcFolder = ADDBS(ALLTRIM(m.tcOutFolder))
ELSE
    IF m.tlSilent AND !m.llKeep
        lcFolder = ADDBS(SYS(2023)) + "foxp_10gb_" + SYS(2015) + "\"
    ELSE
        lcFolder = ADDBS(JUSTPATH(SYS(16))) + "big_dbf_10gb_test\"
    ENDIF
ENDIF

IF !DIRECTORY(m.lcFolder)
    MD (m.lcFolder)
ENDIF

lcDbf = m.lcFolder + "test_10gb.dbf"
lcFpt = FORCEEXT(m.lcDbf, "fpt")

TRY
    ERASE (m.lcDbf)
    ERASE (m.lcFpt)
CATCH
ENDTRY

llWriteErr = .F.

* 1) Create clean >4 GB DBF + FPT table (Header=488, RecLen=481)
IF !DBFX_CREATE(m.lcDbf, "id I, code C(20), amt N(12,2), note M, pad1 C(220), pad2 C(220)", !m.llReal)
    llWriteErr = .T.
ENDIF

lnRecCnt    = INT((m.lnDbfGB * 1073741824 - 488) / 481)
lnTargetEnd = 488 + (m.lnRecCnt * 481)

IF !m.llWriteErr
    IF m.llReal
        * Physical mode: stream all 22.3M unique incremental records cleanly at native SSD speed via DBFX_GENROWS()
        lnGen = DBFX_GENROWS(m.lcDbf, m.lnRecCnt, 1)
        IF m.lnGen != m.lnRecCnt
            llWriteErr = .T.
        ENDIF
    ELSE
        * Sparse mode: size 10 GB instantaneously, then seed unique incremental rows across start, landmarks & end
        lnLf = LF_OPEN(m.lcDbf, 2, .T.)
        IF m.lnLf <= 0
            llWriteErr = .T.
        ELSE
            = LF_SEEK(m.lnLf, m.lnTargetEnd, 0)
            IF !LF_SETEND(m.lnLf)
                llWriteErr = .T.
            ENDIF
            = LF_CLOSE(m.lnLf)
        ENDIF
        IF !m.llWriteErr
            = DBFX_GENROWS(m.lcDbf, MIN(500, m.lnRecCnt), 1)
            IF m.lnRecCnt > 1000200
                = DBFX_GENROWS(m.lcDbf, 100, 1000000)
            ENDIF
            IF m.lnRecCnt > 5000200
                = DBFX_GENROWS(m.lcDbf, 100, 5000000)
            ENDIF
            IF m.lnRecCnt > 10000200
                = DBFX_GENROWS(m.lcDbf, 100, 10000000)
            ENDIF
            IF m.lnRecCnt > 15000200
                = DBFX_GENROWS(m.lcDbf, 100, 15000000)
            ENDIF
            IF m.lnRecCnt > 20000200
                = DBFX_GENROWS(m.lcDbf, 100, 20000000)
            ENDIF
            IF m.lnRecCnt > 1000
                lnLastBatch = MIN(500, m.lnRecCnt)
                = DBFX_GENROWS(m.lcDbf, m.lnLastBatch, m.lnRecCnt - m.lnLastBatch + 1)
            ENDIF
        ENDIF
    ENDIF
ENDIF

* 2) Extend .FPT to target GB (default 2.50 GB)
IF !m.llWriteErr
    lnTotalBlk = MIN(INT((m.lnFptGB * 1073741824) / 64), 67108000)
    IF m.lnTotalBlk < 100
        lnTotalBlk = 100
    ENDIF
    lnHiBlk = m.lnTotalBlk * 64
    lnLf = LF_OPEN(m.lcFpt, 2, !m.llReal)
    IF m.lnLf <= 0
        llWriteErr = .T.
    ELSE
        IF m.llReal
            lnPos = 512
            lcZeroChunk = REPLICATE(CHR(0), 4194304)
            = LF_SEEK(m.lnLf, m.lnPos, 0)
            DO WHILE m.lnPos < m.lnHiBlk
                lnChunk = MIN(4194304, m.lnHiBlk - m.lnPos)
                IF m.lnChunk == 4194304
                    IF LF_WRITE(m.lnLf, m.lcZeroChunk) < 0
                        llWriteErr = .T.
                        EXIT
                    ENDIF
                ELSE
                    IF LF_WRITE(m.lnLf, REPLICATE(CHR(0), m.lnChunk)) < 0
                        llWriteErr = .T.
                        EXIT
                    ENDIF
                ENDIF
                lnPos = m.lnPos + m.lnChunk
            ENDDO
            lcZeroChunk = ""
        ENDIF
        IF !m.llWriteErr
            = LF_SEEK(m.lnLf, m.lnHiBlk, 0)
            IF !LF_SETEND(m.lnLf)
                llWriteErr = .T.
            ELSE
                lcBlkHdr = CHR(INT(MOD(INT(m.lnTotalBlk / 16777216), 256))) + ;
                           CHR(INT(MOD(INT(m.lnTotalBlk / 65536), 256))) + ;
                           CHR(INT(MOD(INT(m.lnTotalBlk / 256), 256))) + ;
                           CHR(INT(MOD(m.lnTotalBlk, 256)))
                = LF_SEEK(m.lnLf, 0, 0)
                IF LF_WRITE(m.lnLf, m.lcBlkHdr) < 0
                    llWriteErr = .T.
                ENDIF
            ENDIF
        ENDIF
        = LF_CLOSE(m.lnLf)
    ENDIF
ENDIF

IF m.llWriteErr
    TRY
        ERASE (m.lcDbf)
        ERASE (m.lcFpt)
    CATCH
    ENDTRY
    tcOutput = "ERROR: Unable to allocate " + TRANSFORM(m.lnDbfGB) + " GB DBF + " + ;
               TRANSFORM(m.lnFptGB) + " GB FPT in " + m.lcFolder + ;
               " (check free disk space or use sparse mode Param 8 = .F.)."
    IF !m.tlSilent
        MESSAGEBOX(m.tcOutput, 16, "Sample 45: Create 10 GB DBF & Large FPT")
    ENDIF
    tlPassed = .F.
    RETURN .F.
ENDIF

* 3) Verify incremental unique data + append/commit/reopen/BOFX/EOFX via USEX / DBFX_*
TEXT TO m.lcDbfxScript NOSHOW
    LPARAMETERS tcDbf
    LOCAL lnTot, lnNewRec, lnId1, lcC1, lnId2, lcC2, lnId10m, lcC10m, lcPad1, lcCode, lcNote, llBof, llEof, llUniqOk
    USEX (m.tcDbf) IN 0 ALIAS big10g
    SELECT big10g
    lnTot = RecCountX("big10g")

    GOX 1 IN big10g
    lnId1 = big10g.id
    lcC1  = ALLTRIM(big10g.code)
    lcPad1 = ALLTRIM(big10g.pad1)

    GOX 2 IN big10g
    lnId2 = big10g.id
    lcC2  = ALLTRIM(big10g.code)

    IF m.lnTot >= 10000000
        GOX 10000000 IN big10g
        lnId10m = big10g.id
        lcC10m  = ALLTRIM(big10g.code)
    ELSE
        lnId10m = 10000000
        lcC10m  = "INV-10000000"
    ENDIF

    llUniqOk = (m.lnId1 == 1 AND m.lcC1 == "INV-00000001" AND ;
                m.lnId2 == 2 AND m.lcC2 == "INV-00000002" AND ;
                m.lnId10m == 10000000 AND m.lcC10m == "INV-10000000" AND ;
                "Customer #00000001" $ m.lcPad1)

    APPENDX BLANK
    lnNewRec = RecNoX("big10g")
    REPLACE id WITH m.lnNewRec, code WITH "PAST_10GB", amt WITH 99887.65, note WITH "MEMO_PAST_10GB_DBF_OK!"
    COMMITX
    CLOSEX ALL

    USEX (m.tcDbf) IN 0 ALIAS big10g
    GOX (m.lnNewRec) IN big10g
    lcCode = ALLTRIM(big10g.code)
    lcNote = ALLTRIM(big10g.note)
    GOX 1 IN big10g
    = DBFX_SKIP(-1, "big10g")
    llBof = BofX("big10g")
    GOX BOTTOM IN big10g
    = DBFX_SKIP(1, "big10g")
    llEof = EofX("big10g")
    CLOSEX ALL
    RETURN TRANSFORM(m.lnTot) + "|" + TRANSFORM(m.lnNewRec) + "|" + m.lcCode + "|" + ;
           m.lcNote + "|" + TRANSFORM(m.llUniqOk) + "|" + ;
           TRANSFORM(m.llBof) + "|" + TRANSFORM(m.llEof)
ENDTEXT
lcDbfxRes = EXECSCRIPT(m.lcDbfxScript, m.lcDbf)

lnLf = LF_OPEN(m.lcDbf, 0)
lnFinalDbfSz = LF_SIZE(m.lnLf)
= LF_CLOSE(m.lnLf)
lnLf = LF_OPEN(m.lcFpt, 0)
lnFinalFptSz = LF_SIZE(m.lnLf)
= LF_CLOSE(m.lnLf)

llOk = (m.lnFinalDbfSz >= 10737418240 AND m.lnFinalFptSz >= 2684354560 AND ;
        "PAST_10GB|MEMO_PAST_10GB_DBF_OK!|.T.|.T.|.T." $ m.lcDbfxRes)
lcMsg = "Mode=USEX/DBFX (10 GB) | Sparse=" + TRANSFORM(!m.llReal) + CHR(13)+CHR(10) + ;
        "DBF: " + m.lcDbf + " (" + TRANSFORM(ROUND(m.lnFinalDbfSz / 1073741824, 3)) + " GB / " + TRANSFORM(m.lnFinalDbfSz) + " bytes)" + CHR(13)+CHR(10) + ;
        "FPT: " + m.lcFpt + " (" + TRANSFORM(ROUND(m.lnFinalFptSz / 1073741824, 3)) + " GB / " + TRANSFORM(m.lnFinalFptSz) + " bytes)" + CHR(13)+CHR(10) + ;
        "Result=" + m.lcDbfxRes
= MEMX_STOP()

tcOutput = m.lcMsg

IF !m.tlSilent
    MESSAGEBOX(m.lcMsg + IIF(m.llKeep, CHR(13)+CHR(10) + "(Test files kept on disk)", ""), 64, "Sample 45: Create 10 GB DBF & Large FPT")
ENDIF

IF !m.llKeep
    TRY
        ERASE (m.lcDbf)
        ERASE (m.lcFpt)
        RD (m.lcFolder)
    CATCH
    ENDTRY
ENDIF

tlPassed = m.llOk
RETURN m.llOk
