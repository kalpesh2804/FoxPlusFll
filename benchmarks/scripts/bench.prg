* DO bench WITH cMode ("N" native | "X" DBFX), nMB, cTag
LPARAMETERS tcMode, tnMB, tcTag
SET TALK OFF
SET SAFETY OFF
SET EXCLUSIVE OFF
SET DELETED OFF
SET NOTIFY OFF
SET CPDIALOG OFF
SET LIBRARY TO D:\FoxPlusTest\binf\FoxPlus.fll ADDITIVE
=SYS(3050, 1, 128 * 1024 * 1024)
=SYS(3050, 2,  64 * 1024 * 1024)
=FOXP_SYS(5002, 1)
=FOXP_SYS(5005, 1)
IF m.tcMode = "X"
 =FOXP_SYS(5088, 2)
 =FOXP_SYS(5089, 1)
ELSE
 =FOXP_SYS(5088, 0)
ENDIF
PUBLIC gcOut
gcOut = "D:\FoxPlusTest\bench\res_" + m.tcTag + ".tsv"
STRTOFILE("", m.gcOut, 0)
ON ERROR STRTOFILE("ERROR" + CHR(9) + TRANSFORM(ERROR()) + " " + MESSAGE() + " @" + TRANSFORM(LINENO()) + CHR(13)+CHR(10), m.gcOut, 1)
ERASE D:\FoxPlusTest\bench\ops.fxp
COMPILE D:\FoxPlusTest\bench\ops.prg
DO D:\FoxPlusTest\bench\ops.prg WITH m.tcMode, m.tnMB
CLOSE TABLES ALL
=DBFX_CLOSE("ALL")
QUIT
