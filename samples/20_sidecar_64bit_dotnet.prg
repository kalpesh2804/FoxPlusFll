* ============================================================================
* Sample 20: 64-Bit .NET CLR Host Bridge (DOTNETX_*) for x64-Only Assemblies
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\20_sidecar_64bit_dotnet.prg
* Silent output capture:
*   DO samples\20_sidecar_64bit_dotnet.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcCs, lcDll, lcCsc64, loWsh, lnRc, lcCode, loObj, loEnv, lcMembers, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcCs    = ADDBS(SYS(2023)) + "foxp_net64_" + SYS(2015) + ".cs"
lcDll   = FORCEEXT(m.lcCs, "dll")
lcCsc64 = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"

TEXT TO m.lcCode NOSHOW
using System;
using System.Runtime.InteropServices;
[assembly: ComVisible(false)]
namespace SmpNet64 {
  public class Engine64 {
    public bool Is64Bit() { return IntPtr.Size == 8 && Environment.Is64BitProcess; }
    public int Add(int a, int b) { return a + b; }
    public string Greet(string s) { return "x64:" + s; }
  }
}
ENDTEXT
STRTOFILE(m.lcCode, m.lcCs, 0)
loWsh = CREATEOBJECT("WScript.Shell")
lnRc  = m.loWsh.Run('"' + m.lcCsc64 + '" /nologo /target:library /platform:x64 /out:"' + m.lcDll + '" "' + m.lcCs + '"', 0, .T.)

loObj     = IIF(m.lnRc == 0 AND FILE(m.lcDll), DOTNETX_CREATE(m.lcDll, "SmpNet64.Engine64"), .NULL.)
loEnv     = DOTNETX_TYPE("", "System.Environment")
lcMembers = IIF(VARTYPE(m.loObj) == "O", DOTNETX_MEMBERS(m.loObj), "")

llOk = (m.lnRc == 0 AND VARTYPE(m.loObj) == "O" AND m.loObj.Is64Bit() == .T. AND ;
        m.loObj.Add(15, 27) == 42 AND "(x64)" $ DOTNETX_CLRVERSION() AND ;
        VARTYPE(m.loEnv) == "O" AND m.loEnv.Is64BitProcess == .T. AND '"Greet"' $ m.lcMembers)

tcOutput = "CLR=" + DOTNETX_CLRVERSION() + " | Is64Bit=" + TRANSFORM(m.loObj.Is64Bit()) + ;
           " | Add(15,27)=" + TRANSFORM(m.loObj.Add(15, 27))

IF !m.tlSilent
    MESSAGEBOX("64-bit CLR: " + DOTNETX_CLRVERSION() + CHR(13)+CHR(10) + "Add(15,27)=" + TRANSFORM(m.loObj.Add(15,27)), 64, "Sample 20: 64-Bit .NET (DOTNETX_*)")
ENDIF

loObj = .NULL.
loEnv = .NULL.
= MEMX_STOP()
ERASE (m.lcCs)
ERASE (m.lcDll)
tlPassed = m.llOk
RETURN m.llOk
