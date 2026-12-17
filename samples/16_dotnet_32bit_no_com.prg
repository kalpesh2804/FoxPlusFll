* ============================================================================
* Sample 16: Direct 32-Bit In-Process .NET Framework Calls (Zero COM/regasm)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\16_dotnet_32bit_no_com.prg
* Silent output capture:
*   DO samples\16_dotnet_32bit_no_com.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcCs, lcDll, lcCsc, loWsh, lnRc, lcCode, loCalc, loSb, loMath, lnTotal, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcCs  = ADDBS(SYS(2023)) + "foxp_net32_" + SYS(2015) + ".cs"
lcDll = FORCEEXT(m.lcCs, "dll")
lcCsc = "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"

TEXT TO m.lcCode NOSHOW
using System;
using System.Runtime.InteropServices;
[assembly: ComVisible(false)]
namespace SmpNet32 {
  public class TaxCalc {
    public double Rate { get; set; }
    public TaxCalc(double rate) { Rate = rate; }
    public double Total(double amt) { return Math.Round(amt * (1.0 + Rate / 100.0), 2); }
    public string EchoUtf8(string s) { return "NET32:" + s; }
  }
}
ENDTEXT
STRTOFILE(m.lcCode, m.lcCs, 0)
loWsh = CREATEOBJECT("WScript.Shell")
lnRc  = m.loWsh.Run('"' + m.lcCsc + '" /nologo /target:library /platform:anycpu /out:"' + m.lcDll + '" "' + m.lcCs + '"', 0, .T.)

loCalc  = IIF(m.lnRc == 0 AND FILE(m.lcDll), DOTNET_CREATE(m.lcDll, "SmpNet32.TaxCalc", 18), .NULL.)
lnTotal = IIF(VARTYPE(m.loCalc) == "O", m.loCalc.Total(1000), -1)
loSb    = DOTNET_CREATE("", "System.Text.StringBuilder", "Hello ")
IF VARTYPE(m.loSb) == "O"
    m.loSb.Append(".NET!")
ENDIF
loMath  = DOTNET_TYPE("", "System.Math")

llOk = (m.lnRc == 0 AND m.lnTotal == 1180 AND ;
        "NET32:" $ m.loCalc.EchoUtf8(STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16)) AND ;
        VARTYPE(m.loSb) == "O" AND m.loSb.ToString() == "Hello .NET!" AND m.loMath.Sqrt(144) == 12)

tcOutput = "TaxCalc.Total(1000)=" + TRANSFORM(m.lnTotal) + " | StringBuilder=" + m.loSb.ToString() + ;
           " | Math.Sqrt(144)=" + TRANSFORM(m.loMath.Sqrt(144)) + " | CLR=" + DOTNET_CLRVERSION()

IF !m.tlSilent
    MESSAGEBOX("Total(1000)=" + TRANSFORM(m.lnTotal) + " | CLR=" + DOTNET_CLRVERSION(), 64, "Sample 16: Direct .NET 32-Bit")
ENDIF

loCalc = .NULL.
loSb   = .NULL.
loMath = .NULL.
TRY
    ERASE (m.lcCs)
    ERASE (m.lcDll)
CATCH
ENDTRY
tlPassed = m.llOk
RETURN m.llOk
