* ============================================================================
* Sample 27: 32-Bit xBase IDE IntelliSense Registration (FoxCode.dbf)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\27_intellisense_setup.prg
* Silent output capture:
*   DO samples\27_intellisense_setup.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcInstPrg, lcTmpFc, lcSrcFc, lcHomeFc, lnOldSel, lnFuncs, lnCmds, lnTrig, llOk, llCopied27, lnCpOk27
SET TALK OFF
SET SAFETY OFF

lcInstPrg = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\Install_IntelliSense.prg")
IF !FILE(m.lcInstPrg)
    tlPassed = .F.
    RETURN .F.
ENDIF

IF m.tlSilent
    * Test against a temporary scratch copy of FoxCode.dbf so user IDE table is untouched in silent verification
    lcSrcFc = ADDBS(GETENV("APPDATA")) + "Microsoft\32-Bit xBase\FoxCode.dbf"
    IF !FILE(m.lcSrcFc)
        lcSrcFc = HOME() + "FoxCode.dbf"
    ENDIF
    lcTmpFc = ADDBS(SYS(2023)) + "foxp_tmp_foxcode_" + SYS(2015) + ".dbf"
    llCopied27 = .F.
    lnCpOk27   = 0
    TRY
        DECLARE INTEGER CopyFile IN kernel32 AS _foxp_CopyFile27 STRING lpExistingFileName, STRING lpNewFileName, INTEGER bFailIfExists
        lnCpOk27 = _foxp_CopyFile27(m.lcSrcFc, m.lcTmpFc, 0)
        IF m.lnCpOk27 != 0
            IF FILE(FORCEEXT(m.lcSrcFc, "fpt"))
                _foxp_CopyFile27(FORCEEXT(m.lcSrcFc, "fpt"), FORCEEXT(m.lcTmpFc, "fpt"), 0)
            ENDIF
            llCopied27 = FILE(m.lcTmpFc)
        ENDIF
    CATCH
    ENDTRY
    IF !m.llCopied27
        TRY
            USE IN SELECT("__smp_fc_src")
            USE (m.lcSrcFc) IN 0 ALIAS __smp_fc_src SHARED NOUPDATE AGAIN
            SELECT __smp_fc_src
            COPY TO (m.lcTmpFc)
            USE IN SELECT("__smp_fc_src")
            llCopied27 = FILE(m.lcTmpFc)
        CATCH
            USE IN SELECT("__smp_fc_src")
        ENDTRY
    ENDIF
    IF !m.llCopied27 AND FILE(HOME() + "FoxCode.dbf")
        lcHomeFc = HOME() + "FoxCode.dbf"
        TRY
            lnCpOk27 = _foxp_CopyFile27(m.lcHomeFc, m.lcTmpFc, 0)
            IF m.lnCpOk27 != 0
                IF FILE(FORCEEXT(m.lcHomeFc, "fpt"))
                    _foxp_CopyFile27(FORCEEXT(m.lcHomeFc, "fpt"), FORCEEXT(m.lcTmpFc, "fpt"), 0)
                ENDIF
                llCopied27 = FILE(m.lcTmpFc)
            ENDIF
        CATCH
        ENDTRY
    ENDIF

    SET PROCEDURE TO (m.lcInstPrg) ADDITIVE
    llOk = Install_IntelliSense(.F., m.lcTmpFc)

    lnOldSel = SELECT()
    USE (m.lcTmpFc) IN 0 ALIAS __smp_fc SHARED NOUPDATE AGAIN
    COUNT TO lnFuncs FOR TYPE == "F" AND ALLTRIM(UPPER(USER)) == "FOXPLUS"
    COUNT TO lnCmds  FOR TYPE == "C" AND ALLTRIM(UPPER(USER)) == "FOXPLUS"
    COUNT TO lnTrig  FOR TYPE == "U" AND ALLTRIM(UPPER(USER)) == "FOXPLUS"
    USE IN SELECT("__smp_fc")
    SELECT (m.lnOldSel)

    ERASE (m.lcTmpFc)
    ERASE (FORCEEXT(m.lcTmpFc, "fpt"))
    ERASE (ADDBS(SYS(2023)) + "foxcode_backup_foxplus.dbf")
    ERASE (ADDBS(SYS(2023)) + "foxcode_backup_foxplus.fpt")
    tcOutput = "FoxCode Temp Test: Functions=" + TRANSFORM(m.lnFuncs) + " Commands=" + TRANSFORM(m.lnCmds) + ;
               " CategoryTriggers=" + TRANSFORM(m.lnTrig)
    tlPassed = (m.llOk AND m.lnFuncs == 363 AND m.lnCmds == 18 AND m.lnTrig == 50)
    RETURN m.tlPassed
ELSE
    DO (m.lcInstPrg)
    tcOutput = "Installed FoxPlus IntelliSense into FoxCode.dbf!"
    MESSAGEBOX("FoxPlus IntelliSense installed into FoxCode.dbf! Type FOXPLUS, MEMX, DBFX, BASE64, UUID, or FTP + SPACE.", 64, "Sample 27: IntelliSense")
ENDIF
tlPassed = .T.
RETURN .T.
