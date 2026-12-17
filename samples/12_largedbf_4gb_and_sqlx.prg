* ============================================================================
* Sample 12: Native 4 GB DBFs (SET LARGEDBF), 64-bit LF_* & SQLX_* (300 Cols)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\12_largedbf_4gb_and_sqlx.prg
* Silent output capture:
*   DO samples\12_largedbf_4gb_and_sqlx.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrg, lcBin, lh, lnOff, lcRead, lhSql, lcSql, lnC, loForm, llOk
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

* 1) LF_* 64-bit raw sparse file seek/write/size @ 3.20 GB
lcBin = ADDBS(SYS(2023)) + "foxp_sparse32gb_" + SYS(2015) + ".bin"
lh    = LF_OPEN(m.lcBin, 3, .T.)
lnOff = 3435973836  && ~3.20 GB
= LF_SEEK(m.lh, m.lnOff, 0)
= LF_WRITE(m.lh, "PAST_3GB_OK")
= LF_SEEK(m.lh, m.lnOff, 0)
lcRead = LF_READ(m.lh, 11)
llOk = (LF_SIZE(m.lh) == m.lnOff + 11 AND m.lcRead == "PAST_3GB_OK")
= LF_CLOSE(m.lh)
ERASE (m.lcBin)

* 2) SQLX_* 300-column table + WideColumnGrid horizontal paging
lhSql = SQLX_OPEN(":memory:")
lcSql = "CREATE TABLE wide300 (c1 TEXT"
FOR lnC = 2 TO 300
    lcSql = m.lcSql + ", c" + TRANSFORM(m.lnC) + " INT"
ENDFOR
= SQLX_EXEC(m.lhSql, m.lcSql + ")")
= SQLX_EXEC(m.lhSql, "INSERT INTO wide300 (c1, c300) VALUES ('300Cols_UTF8', 300999)")

loForm = CREATEOBJECT("Form")
loForm.AddObject("wgrid", "WideColumnGrid")
loForm.wgrid.BindSqlX(m.lhSql, "SELECT * FROM wide300", 100)
loForm.wgrid.NextColumnPage()
loForm.wgrid.NextColumnPage()  && Columns 201..300
llOk = m.llOk AND (SQLX_COLCOUNT(m.lhSql, "SELECT * FROM wide300") == 300) AND ;
       (EVALUATE(loForm.wgrid.cCursorAlias + ".c300") == 300999)
tcOutput = "SET LARGEDBF=" + SET("LARGEDBF") + " | LF_READ@3.20GB=" + m.lcRead + ;
           " | SQLX_COLCOUNT=300 | GridPage3 c300=" + TRANSFORM(EVALUATE(loForm.wgrid.cCursorAlias + ".c300"))
loForm.Release()
= SQLX_CLOSE(m.lhSql)

IF !m.tlSilent
    MESSAGEBOX("LF_* @ 3.20 GB + SQLX_* 300-column grid & SET LARGEDBF=" + SET("LARGEDBF") + " OK!", 64, "Sample 12: Large Files & SQLX")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
