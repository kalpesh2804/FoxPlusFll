* ============================================================================
* Sample 11: DBF Corruption Guard, Flush & Header/Memo Auto-Repair (DBF_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\11_dbf_guard_and_repair.prg
* Silent output capture:
*   DO samples\11_dbf_guard_and_repair.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrg, lcDbf, lcFpt, lh, lcBefore, lcLog, llOpen, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPrg = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.prg")
IF FILE(m.lcPrg)
    SET PROCEDURE TO (m.lcPrg) ADDITIVE
ENDIF

lcDbf = ADDBS(SYS(2023)) + "foxp_guard_" + SYS(2015) + ".dbf"
lcFpt = FORCEEXT(m.lcDbf, "fpt")
CREATE TABLE (m.lcDbf) FREE (id I, title C(40), notes M)
INSERT INTO (JUSTSTEM(m.lcDbf)) VALUES (1, "Order #1", "Intact Memo Payload")
FLUSH
= DBF_FLUSHALL()
USE IN SELECT(JUSTSTEM(m.lcDbf))

* Simulate power-loss header signature + RecCount corruption + torn tail
lh = LF_OPEN(m.lcDbf, 2)
= LF_SEEK(m.lh, 0, 0)
= LF_WRITE(m.lh, CHR(0xFF))
= LF_SEEK(m.lh, 4, 0)
= LF_WRITE(m.lh, BINTOC(9999, "4RS"))
= LF_SEEK(m.lh, 0, 2)
= LF_WRITE(m.lh, "TORN_TAIL")
= LF_CLOSE(m.lh)

lcBefore = DBF_CHECK(m.lcDbf)
lcLog    = ""
llOpen   = FoxPlus_SafeUse(m.lcDbf, "healed_smp", .F., .F., @lcLog)

llOk = ('"status":"CORRUPT"' $ m.lcBefore AND m.llOpen AND '"status":"REPAIRED"' $ m.lcLog AND ;
        RECCOUNT("healed_smp") == 1 AND healed_smp.notes == "Intact Memo Payload")

tcOutput = "Before=" + m.lcBefore + CHR(13)+CHR(10) + "After=" + m.lcLog

IF !m.tlSilent
    MESSAGEBOX("Before:" + CHR(13)+CHR(10) + m.lcBefore + CHR(13)+CHR(10)+CHR(13)+CHR(10) + ;
               "After Repair:" + CHR(13)+CHR(10) + m.lcLog, 64, "Sample 11: DBF Guard & Auto-Repair")
ENDIF

USE IN SELECT("healed_smp")
ERASE (m.lcDbf)
ERASE (m.lcFpt)
ERASE (m.lcDbf + ".bak")
ERASE (m.lcFpt + ".bak")
tlPassed = m.llOk
RETURN m.llOk
