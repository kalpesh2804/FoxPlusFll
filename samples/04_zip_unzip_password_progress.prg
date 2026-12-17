* ============================================================================
* Sample 04: Native PKZIP / Deflate Archive with Password & Progress Callback
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\04_zip_unzip_password_progress.prg
* Silent output capture:
*   DO samples\04_zip_unzip_password_progress.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcSrcDir, lcZip, lcOutDir, loProg, lnCnt, lcList, lcMem, lcComp, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcSrcDir = ADDBS(SYS(2023)) + "foxp_zip_src_" + SYS(2015)
lcOutDir = ADDBS(SYS(2023)) + "foxp_zip_out_" + SYS(2015)
lcZip    = ADDBS(SYS(2023)) + "foxp_archive_" + SYS(2015) + ".zip"
MD (m.lcSrcDir)
MD (m.lcOutDir)

STRTOFILE("Hello ZIP 1: " + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16), ADDBS(m.lcSrcDir) + "doc1.txt", 0)
STRTOFILE(REPLICATE("ABCDEF1234567890", 500), ADDBS(m.lcSrcDir) + "doc2.txt", 0)

loProg = CREATEOBJECT("SmpZipTracker")
lnCnt  = ZIP_CREATE(m.lcZip, m.lcSrcDir, "Pass#2026", m.loProg, "OnProg")
lcList = ZIP_LIST(m.lcZip)
lcMem  = UNZIP_FILE(m.lcZip, "doc1.txt", "Pass#2026")
= UNZIP_TO(m.lcZip, m.lcOutDir, "Pass#2026")

* In-memory Deflate / Inflate compression
lcComp = ZIP_STR(REPLICATE("COMPRESS_ME_", 200))

llOk = (m.lnCnt == 2 AND m.loProg.nCalls >= 1 AND '"encrypted":true' $ m.lcList AND ;
        "Hello ZIP 1:" $ m.lcMem AND UNZIP_TO(m.lcZip, m.lcOutDir, "WrongPass") < 0 AND ;
        FILE(ADDBS(m.lcOutDir) + "doc2.txt") AND LEN(m.lcComp) < 100 AND ;
        UNZIP_STR(m.lcComp) == REPLICATE("COMPRESS_ME_", 200))

tcOutput = "Packed=" + TRANSFORM(m.lnCnt) + " files | Callbacks=" + TRANSFORM(m.loProg.nCalls) + ;
           " | Deflate=" + TRANSFORM(LEN(m.lcComp)) + "B" + CHR(13)+CHR(10) + ;
           "ZIP_LIST=" + LEFT(m.lcList, 220)

IF !m.tlSilent
    MESSAGEBOX("Packed " + TRANSFORM(m.lnCnt) + " encrypted files." + CHR(13)+CHR(10) + m.lcList, 64, "Sample 04: ZIP/UNZIP")
ENDIF

ERASE (m.lcZip)
ERASE (ADDBS(m.lcSrcDir) + "*.*")
ERASE (ADDBS(m.lcOutDir) + "*.*")
TRY
    RD (m.lcSrcDir)
    RD (m.lcOutDir)
CATCH
ENDTRY
tlPassed = m.llOk
RETURN m.llOk

DEFINE CLASS SmpZipTracker AS Custom
    nCalls = 0
    PROCEDURE OnProg(tnPct, tnCur, tnTot, tcFile)
        THIS.nCalls = THIS.nCalls + 1
        RETURN .T.
    ENDPROC
ENDDEFINE
