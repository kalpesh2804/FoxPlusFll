* ============================================================================
* Sample 37: Raw Thermal/ZPL Spooler Printer (RAWPRINT_*) & Serial Ports (SERIAL_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\37_raw_printer_and_serial_ports.prg
* Silent output capture:
*   DO samples\37_raw_printer_and_serial_ports.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcPrns, lcPorts, lnMissingPrn, lnMissingCom, lcErr, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcPrns  = PRINTER_LIST()
lcPorts = SERIAL_LIST()

* Safe negative probe (never prints paper or modifies real COM devices unless user targets one)
lnMissingPrn = RAWPRINT_SEND("__NONEXISTENT_THERMAL_99__", CHR(27) + "@" + "TEST", "Probe")
lcErr        = RAWPRINT_LASTERROR()
lnMissingCom = SERIAL_OPEN("COM254", 9600, 8, "N", 1, 100)

llOk = (LEFT(m.lcPrns, 1) == "[" AND LEFT(m.lcPorts, 1) == "[" AND ;
        m.lnMissingPrn == -1 AND !EMPTY(m.lcErr) AND m.lnMissingCom == 0)

tcOutput = "Printers=" + LEFT(m.lcPrns, 260) + CHR(13)+CHR(10) + ;
           "SerialPorts=" + m.lcPorts + " | SafeMissingProbe=" + m.lcErr

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 37: Raw Printer & Serial")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
