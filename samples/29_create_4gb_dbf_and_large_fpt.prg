* ============================================================================
* Sample 29: Create Test 4 GB (or >4 GB) .DBF + Large .FPT File
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\29_create_4gb_dbf_and_large_fpt.prg
*       -> Creates a 3.90 GB .DBF + 2.50 GB .FPT in samples\big_dbf_test\
*          (NTFS sparse = <1 MB actual disk, verified with native USE/RLOCK)
*          and keeps test_4gb.dbf + test_4gb.fpt on disk for your testing.
*
* Custom options:
*   DO samples\29_create_4gb_dbf_and_large_fpt.prg WITH .F., llOk, lcOut, "D:\BigTest", 3.90, 2.50, .T., .F.
*       Param 4 (tcOutFolder): Target folder (default: samples\big_dbf_test\)
*       Param 5 (tnDbfSizeGB): Target .DBF size in GB (3.90 = native 4 GB limit test; >=4.0 = DBFX/USEX >4 GB test)
*       Param 6 (tnFptSizeGB): Target .FPT size in GB (default 2.50 GB)
*       Param 7 (tlKeepFiles): .T. keeps files on disk (default .T. interactive, .F. in silent suite)
*       Param 8 (tlRealDisk) : .F. fast NTFS sparse (<1s); .T. writes real physical bytes to disk
*
* Silent capture:
*   DO samples\29_create_4gb_dbf_and_large_fpt.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput, tcOutFolder, tnDbfSizeGB, tnFptSizeGB, tlKeepFiles, tlRealDisk
LOCAL lcFll, lcFolder, lcDbf, lcFpt, llKeep, llReal, lnDbfGB, lnFptGB, llOk, lcMsg
LOCAL lnHSp, lnSpRet, lnLf, lnTotalBlk, lnHiBlk, lcMemoPay, lcMemoHdr, lcBlkHdr, lcZeroChunk
LOCAL lcHdr, lnHdrSz, lnRecSz, lnRecCnt, lnTargetEnd, lnPos, lnChunk, lcSpaceChunk, lcRecBuf
LOCAL lcTopMemo, lcBotId, lcBotMemo, llLk, lnFinalDbfSz, lnFinalFptSz, lcAlias, lcDbfxScript, lcDbfxRes

SET TALK OFF
SET SAFETY OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

IF VARTYPE(m.tnDbfSizeGB) != "N" OR m.tnDbfSizeGB <= 0
    lnDbfGB = 3.90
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
        lcFolder = ADDBS(SYS(2023)) + "foxp_4gb_" + SYS(2015) + "\"
    ELSE
        lcFolder = ADDBS(JUSTPATH(SYS(16))) + "big_dbf_test\"
    ENDIF
ENDIF

IF !DIRECTORY(m.lcFolder)
    MD (m.lcFolder)
ENDIF

IF m.lnDbfGB < 4.0
    lcDbf = m.lcFolder + "test_4gb.dbf"
    lcFpt = FORCEEXT(m.lcDbf, "fpt")
ELSE
    lcDbf = m.lcFolder + "test_over_4gb.dbf"
    lcFpt = FORCEEXT(m.lcDbf, "fpt")
ENDIF

ERASE (m.lcDbf)
ERASE (m.lcFpt)

DECLARE INTEGER CreateFileA IN kernel32 STRING lpFileName, INTEGER dwAccess, INTEGER dwShare, INTEGER lpSec, INTEGER dwDisp, INTEGER dwFlags, INTEGER hTmpl
DECLARE INTEGER DeviceIoControl IN kernel32 INTEGER hDev, INTEGER dwIoControlCode, INTEGER lpIn, INTEGER nIn, INTEGER lpOut, INTEGER nOut, INTEGER @lpRet, INTEGER lpOvr
DECLARE INTEGER CloseHandle IN kernel32 INTEGER hObj

IF m.lnDbfGB < 4.0
    * =========================================================================
    * MODE A: Native VFP 9 up to 4 GB (.DBF <= 4 GB + .FPT >= 2 GB) via SET LARGEDBF ON
    * =========================================================================
    SET LARGEDBF ON
    lcAlias = JUSTSTEM(m.lcDbf)
    USE IN SELECT(m.lcAlias)
    CREATE TABLE (m.lcDbf) FREE (id C(12), title C(71), amount N(12,2), notes M)
    INSERT INTO (m.lcAlias) VALUES ("REC000000001", "FIRST_ROW_IN_4GB_TABLE", 100.50, "FIRST_MEMO_BLOCK")
    USE IN SELECT(m.lcAlias)

    IF !m.llReal
        lnSpRet = 0
        lnHSp = CreateFileA(m.lcFpt, 0xC0000000, 0, 0, 3, 0x80, 0)
        IF m.lnHSp > 0
            DeviceIoControl(m.lnHSp, 0x000900C4, 0, 0, 0, 0, @lnSpRet, 0)
            CloseHandle(m.lnHSp)
        ENDIF
        lnHSp = CreateFileA(m.lcDbf, 0xC0000000, 0, 0, 3, 0x80, 0)
        IF m.lnHSp > 0
            DeviceIoControl(m.lnHSp, 0x000900C4, 0, 0, 0, 0, @lnSpRet, 0)
            CloseHandle(m.lnHSp)
        ENDIF
    ENDIF

    * 1) Extend .FPT to target GB (default 2.50 GB) with valid memo at high offset
    lnTotalBlk = MIN(INT((m.lnFptGB * 1073741824) / 64), 67108000)
    IF m.lnTotalBlk < 100
        lnTotalBlk = 100
    ENDIF
    lnHiBlk   = m.lnTotalBlk - 10
    lcMemoPay = "MEMO_STORED_PAST_2_5GB_OK!"
    lcMemoHdr = CHR(0) + CHR(0) + CHR(0) + CHR(1) + ;
                CHR(INT(MOD(INT(LEN(m.lcMemoPay) / 16777216), 256))) + ;
                CHR(INT(MOD(INT(LEN(m.lcMemoPay) / 65536), 256))) + ;
                CHR(INT(MOD(INT(LEN(m.lcMemoPay) / 256), 256))) + ;
                CHR(INT(MOD(LEN(m.lcMemoPay), 256)))

    lnLf = LF_OPEN(m.lcFpt, 2)
    IF m.llReal
        lnPos = 512
        lnTargetEnd = m.lnHiBlk * 64
        lcZeroChunk = REPLICATE(CHR(0), 4194304)
        = LF_SEEK(m.lnLf, m.lnPos, 0)
        DO WHILE m.lnPos < m.lnTargetEnd
            lnChunk = MIN(4194304, m.lnTargetEnd - m.lnPos)
            IF m.lnChunk == 4194304
                = LF_WRITE(m.lnLf, m.lcZeroChunk)
            ELSE
                = LF_WRITE(m.lnLf, REPLICATE(CHR(0), m.lnChunk))
            ENDIF
            lnPos = m.lnPos + m.lnChunk
        ENDDO
        lcZeroChunk = ""
    ENDIF
    = LF_SEEK(m.lnLf, m.lnHiBlk * 64, 0)
    = LF_WRITE(m.lnLf, m.lcMemoHdr + m.lcMemoPay)
    = LF_SEEK(m.lnLf, m.lnTotalBlk * 64, 0)
    = LF_SETEND(m.lnLf)
    lcBlkHdr = CHR(INT(MOD(INT(m.lnTotalBlk / 16777216), 256))) + ;
               CHR(INT(MOD(INT(m.lnTotalBlk / 65536), 256))) + ;
               CHR(INT(MOD(INT(m.lnTotalBlk / 256), 256))) + ;
               CHR(INT(MOD(m.lnTotalBlk, 256)))
    = LF_SEEK(m.lnLf, 0, 0)
    = LF_WRITE(m.lnLf, m.lcBlkHdr)
    = LF_CLOSE(m.lnLf)

    * 2) Extend .DBF to target GB (default 3.90 GB, safely under 4.00 GB cap)
    lnLf = LF_OPEN(m.lcDbf, 2)
    = LF_SEEK(m.lnLf, 0, 0)
    lcHdr   = LF_READ(m.lnLf, 32)
    lnHdrSz = CTOBIN(SUBSTR(m.lcHdr, 9, 2), "2RS")
    lnRecSz = CTOBIN(SUBSTR(m.lcHdr, 11, 2), "2RS")
    lnRecCnt = INT((m.lnDbfGB * 1073741824 - m.lnHdrSz - 1) / m.lnRecSz)
    IF m.lnHdrSz + m.lnRecCnt * m.lnRecSz + 1024 > 4294967294
        lnRecCnt = INT((4294000000 - m.lnHdrSz - 1) / m.lnRecSz)
    ENDIF

    IF m.llReal
        lnPos = m.lnHdrSz + m.lnRecSz
        lnTargetEnd = m.lnHdrSz + (m.lnRecCnt - 1) * m.lnRecSz
        lcSpaceChunk = REPLICATE(" ", 4194304)
        = LF_SEEK(m.lnLf, m.lnPos, 0)
        DO WHILE m.lnPos < m.lnTargetEnd
            lnChunk = MIN(4194304, m.lnTargetEnd - m.lnPos)
            IF m.lnChunk == 4194304
                = LF_WRITE(m.lnLf, m.lcSpaceChunk)
            ELSE
                = LF_WRITE(m.lnLf, REPLICATE(" ", m.lnChunk))
            ENDIF
            lnPos = m.lnPos + m.lnChunk
        ENDDO
        lcSpaceChunk = ""
    ENDIF

    = LF_SEEK(m.lnLf, 4, 0)
    = LF_WRITE(m.lnLf, BINTOC(m.lnRecCnt, "4RS"))
    lcRecBuf = " " + PADR("REC_LAST_4GB", 12) + PADR("ROW_NEAR_4GB_BOUNDARY", 71) + ;
               STR(999999.99, 12, 2) + BINTOC(m.lnHiBlk, "4RS")
    = LF_SEEK(m.lnLf, m.lnHdrSz + (m.lnRecCnt - 1) * m.lnRecSz, 0)
    = LF_WRITE(m.lnLf, m.lcRecBuf + CHR(0x1A))
    = LF_CLOSE(m.lnLf)

    * 3) Verify native VFP 9 USE / GO TOP / GO BOTTOM / APPEND BLANK / REPLACE / RLOCK / FLUSH
    SET TABLEVALIDATE TO 3
    USE (m.lcDbf) EXCLUSIVE ALIAS big4g_chk
    GO TOP IN big4g_chk
    lcTopMemo = ALLTRIM(big4g_chk.notes)
    GO BOTTOM IN big4g_chk
    lcBotId   = ALLTRIM(big4g_chk.id)
    lcBotMemo = ALLTRIM(big4g_chk.notes)
    APPEND BLANK IN big4g_chk
    REPLACE id WITH "REC_APPENDED", title WITH "APPENDED_PAST_3_9GB", ;
            amount WITH 1234.56, notes WITH "NEW_MEMO_PAST_2_5GB!" IN big4g_chk
    FLUSH FORCE
    USE IN big4g_chk

    USE (m.lcDbf) SHARED ALIAS big4g_shr
    GO BOTTOM IN big4g_shr
    llLk = RLOCK("big4g_shr")
    REPLACE title WITH "RLOCK_OK_4GB" IN big4g_shr
    UNLOCK IN big4g_shr
    FLUSH FORCE
    lnRecCnt = RECCOUNT("big4g_shr")
    llOk = (m.lcTopMemo == "FIRST_MEMO_BLOCK" AND m.lcBotId == "REC_LAST_4GB" AND ;
            m.lcBotMemo == m.lcMemoPay AND m.llLk AND ;
            ALLTRIM(big4g_shr.title) == "RLOCK_OK_4GB" AND ALLTRIM(big4g_shr.notes) == "NEW_MEMO_PAST_2_5GB!")
    USE IN big4g_shr

    lnLf = LF_OPEN(m.lcDbf, 0)
    lnFinalDbfSz = LF_SIZE(m.lnLf)
    = LF_CLOSE(m.lnLf)
    lnLf = LF_OPEN(m.lcFpt, 0)
    lnFinalFptSz = LF_SIZE(m.lnLf)
    = LF_CLOSE(m.lnLf)

    lcMsg = "Mode=Native VFP9 (SET LARGEDBF ON) | Sparse=" + TRANSFORM(!m.llReal) + CHR(13)+CHR(10) + ;
            "DBF: " + m.lcDbf + " (" + TRANSFORM(ROUND(m.lnFinalDbfSz / 1073741824, 3)) + " GB / " + TRANSFORM(m.lnFinalDbfSz) + " bytes)" + CHR(13)+CHR(10) + ;
            "FPT: " + m.lcFpt + " (" + TRANSFORM(ROUND(m.lnFinalFptSz / 1073741824, 3)) + " GB / " + TRANSFORM(m.lnFinalFptSz) + " bytes)" + CHR(13)+CHR(10) + ;
            "RECCOUNT=" + TRANSFORM(m.lnRecCnt) + " | TopMemo=" + m.lcTopMemo + " | BotMemo=" + m.lcBotMemo + " | RLOCK=" + TRANSFORM(m.llLk)
ELSE
    * =========================================================================
    * MODE B: >4 GB Table (.DBF >= 4.00 GB + Large .FPT) via USEX / DBFX_*
    * =========================================================================
    = DBFX_CREATE(m.lcDbf, "id I, code C(20), amt N(12,2), note M, pad1 C(220), pad2 C(220)", !m.llReal)
    * Header=488, RecLen=481
    lnRecCnt    = INT((m.lnDbfGB * 1073741824 - 488) / 481)
    lnTargetEnd = 488 + (m.lnRecCnt * 481)
    lnLf = LF_OPEN(m.lcDbf, 2, !m.llReal)
    = LF_SEEK(m.lnLf, m.lnTargetEnd, 0)
    = LF_SETEND(m.lnLf)
    = LF_CLOSE(m.lnLf)

    lnTotalBlk = MIN(INT((m.lnFptGB * 1073741824) / 64), 67108000)
    lnLf = LF_OPEN(m.lcFpt, 2, !m.llReal)
    = LF_SEEK(m.lnLf, m.lnTotalBlk * 64, 0)
    = LF_SETEND(m.lnLf)
    lcBlkHdr = CHR(INT(MOD(INT(m.lnTotalBlk / 16777216), 256))) + ;
               CHR(INT(MOD(INT(m.lnTotalBlk / 65536), 256))) + ;
               CHR(INT(MOD(INT(m.lnTotalBlk / 256), 256))) + ;
               CHR(INT(MOD(m.lnTotalBlk, 256)))
    = LF_SEEK(m.lnLf, 0, 0)
    = LF_WRITE(m.lnLf, m.lcBlkHdr)
    = LF_CLOSE(m.lnLf)

    TEXT TO m.lcDbfxScript NOSHOW
        LPARAMETERS tcDbf
        LOCAL lnTot, lnNewRec, lcNote
        USEX (m.tcDbf) IN 0 ALIAS bigover4 PAGE 20
        SELECT bigover4
        lnTot = RecCountX("bigover4")
        APPENDX BLANK
        lnNewRec = RecNoX("bigover4")
        REPLACE id WITH m.lnNewRec, code WITH "OVER_4GB", amt WITH 54321.99, note WITH "MEMO_PAST_4GB_DBF_OK!"
        COMMITX
        CLOSEX ALL
        USEX (m.tcDbf) IN 0 ALIAS bigover4 PAGE 20
        GOX (m.lnNewRec) IN bigover4
        lcNote = ALLTRIM(bigover4.note)
        CLOSEX ALL
        RETURN TRANSFORM(m.lnTot) + "|" + TRANSFORM(m.lnNewRec) + "|" + m.lcNote
    ENDTEXT
    lcDbfxRes = EXECSCRIPT(m.lcDbfxScript, m.lcDbf)

    lnLf = LF_OPEN(m.lcDbf, 0)
    lnFinalDbfSz = LF_SIZE(m.lnLf)
    = LF_CLOSE(m.lnLf)
    lnLf = LF_OPEN(m.lcFpt, 0)
    lnFinalFptSz = LF_SIZE(m.lnLf)
    = LF_CLOSE(m.lnLf)

    llOk = (m.lnFinalDbfSz >= 4294967296 AND "|MEMO_PAST_4GB_DBF_OK!" $ m.lcDbfxRes)
    lcMsg = "Mode=USEX/DBFX (>4 GB) | Sparse=" + TRANSFORM(!m.llReal) + CHR(13)+CHR(10) + ;
            "DBF: " + m.lcDbf + " (" + TRANSFORM(ROUND(m.lnFinalDbfSz / 1073741824, 3)) + " GB / " + TRANSFORM(m.lnFinalDbfSz) + " bytes)" + CHR(13)+CHR(10) + ;
            "FPT: " + m.lcFpt + " (" + TRANSFORM(ROUND(m.lnFinalFptSz / 1073741824, 3)) + " GB / " + TRANSFORM(m.lnFinalFptSz) + " bytes)" + CHR(13)+CHR(10) + ;
            "Result=" + m.lcDbfxRes
    = MEMX_STOP()
ENDIF

tcOutput = m.lcMsg

IF !m.tlSilent
    MESSAGEBOX(m.lcMsg + IIF(m.llKeep, CHR(13)+CHR(10) + "(Test files kept on disk)", ""), 64, "Sample 29: Create 4 GB DBF & Large FPT")
ENDIF

IF !m.llKeep
    ERASE (m.lcDbf)
    ERASE (m.lcFpt)
    TRY
        RD (m.lcFolder)
    CATCH
    ENDTRY
ENDIF

tlPassed = m.llOk
RETURN m.llOk
