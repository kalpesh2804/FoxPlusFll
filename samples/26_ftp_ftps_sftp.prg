* ============================================================================
* Sample 26: FTP, FTPS/FTPES & SFTP Client Engine (FTP_*, SFTP_CONNECT)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\26_ftp_ftps_sftp.prg
* Silent output capture:
*   DO samples\26_ftp_ftps_sftp.prg WITH .T., llOk, lcOut
*
* Demonstrates live FTP transfer against a local loopback server (no internet
* needed!) plus SFTP handle creation & diagnostics via FTP_INFO().
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcCs, lcDll, lcRoot, lcUp, lcDn, lcCsc, loWsh, lnRc, lcCode
LOCAL loSrv, lnPort, lnH, lcList, lnSz, lnSftp, lcInfo, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcList = ""
lnSz   = -1
lcInfo = FTP_INFO()

lcCs   = ADDBS(SYS(2023)) + "foxp_ftpsmp_" + SYS(2015) + ".cs"
lcDll  = FORCEEXT(m.lcCs, "dll")
lcRoot = ADDBS(SYS(2023)) + "foxp_ftproot_" + SYS(2015)
lcUp   = ADDBS(SYS(2023)) + "foxp_ftpup_" + SYS(2015) + ".txt"
lcDn   = ADDBS(SYS(2023)) + "foxp_ftpdn_" + SYS(2015) + ".txt"
lcCsc  = "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"
MD (m.lcRoot)

TEXT TO m.lcCode NOSHOW
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
[assembly: ComVisible(false)]
namespace SmpFtp {
  public class MiniFtp {
    private readonly string _root;
    private readonly TcpListener _srv;
    private volatile bool _stop = false;
    public int Port { get; private set; }
    public MiniFtp(string root) {
      _root = Path.GetFullPath(root);
      _srv = new TcpListener(IPAddress.Loopback, 0);
      _srv.Start();
      Port = ((IPEndPoint)_srv.LocalEndpoint).Port;
      new Thread(() => {
        while (!_stop) {
          try { var c = _srv.AcceptTcpClient(); ThreadPool.QueueUserWorkItem(_ => Client(c)); } catch { break; }
        }
      }) { IsBackground = true }.Start();
    }
    public void Stop() { _stop = true; try { _srv.Stop(); } catch {} }
    private string Map(string p) {
      p = (p ?? "").Replace('\\', '/').Trim().TrimStart('/');
      return Path.Combine(_root, p.Replace('/', Path.DirectorySeparatorChar));
    }
    private void Send(StreamWriter w, string s) { w.Write(s + "\r\n"); w.Flush(); }
    private void Client(TcpClient cli) {
      TcpListener pasv = null;
      try {
        using (cli) using (var ns = cli.GetStream())
        using (var r = new StreamReader(ns, Encoding.UTF8))
        using (var w = new StreamWriter(ns, Encoding.ASCII)) {
          Send(w, "220 MiniFtp Ready");
          string line;
          while ((line = r.ReadLine()) != null) {
            int sp = line.IndexOf(' ');
            string cmd = (sp < 0 ? line : line.Substring(0, sp)).ToUpperInvariant();
            string arg = (sp < 0 ? "" : line.Substring(sp + 1));
            if (cmd == "USER") Send(w, "331 OK");
            else if (cmd == "PASS") Send(w, "230 Logged in");
            else if (cmd == "SYST") Send(w, "215 UNIX Type: L8");
            else if (cmd == "FEAT") { Send(w, "211-Features:"); Send(w, " SIZE"); Send(w, "211 End"); }
            else if (cmd == "TYPE" || cmd == "NOOP" || cmd == "OPTS") Send(w, "200 OK");
            else if (cmd == "PWD") Send(w, "257 \"/\"");
            else if (cmd == "CWD") Send(w, "250 OK");
            else if (cmd == "PASV") {
              if (pasv != null) try { pasv.Stop(); } catch {}
              pasv = new TcpListener(IPAddress.Loopback, 0); pasv.Start();
              int dp = ((IPEndPoint)pasv.LocalEndpoint).Port;
              Send(w, string.Format("227 Entering Passive Mode (127,0,0,1,{0},{1})", dp >> 8, dp & 255));
            }
            else if (cmd == "LIST" || cmd == "NLST") {
              Send(w, "150 Opening list");
              using (var dc = pasv.AcceptTcpClient()) using (var dw = new StreamWriter(dc.GetStream(), Encoding.UTF8)) {
                string t = string.IsNullOrEmpty(arg) || arg == "*" ? _root : Map(arg);
                if (Directory.Exists(t)) {
                  foreach (var f in Directory.GetFiles(t)) {
                    var fi = new FileInfo(f);
                    dw.Write("-rw-r--r-- 1 owner group " + fi.Length + " Nov 24 08:50 " + fi.Name + "\r\n");
                  }
                }
                dw.Flush();
              }
              pasv.Stop(); pasv = null; Send(w, "226 Complete");
            }
            else if (cmd == "STOR") {
              Send(w, "150 Binary");
              using (var dc = pasv.AcceptTcpClient()) using (var fs = File.Create(Map(arg))) dc.GetStream().CopyTo(fs);
              pasv.Stop(); pasv = null; Send(w, "226 Complete");
            }
            else if (cmd == "RETR") {
              Send(w, "150 Binary");
              using (var dc = pasv.AcceptTcpClient()) using (var fs = File.OpenRead(Map(arg))) fs.CopyTo(dc.GetStream());
              pasv.Stop(); pasv = null; Send(w, "226 Complete");
            }
            else if (cmd == "SIZE") { var f = Map(arg); Send(w, File.Exists(f) ? ("213 " + new FileInfo(f).Length) : "550 Missing"); }
            else if (cmd == "DELE") { File.Delete(Map(arg)); Send(w, "250 Deleted"); }
            else if (cmd == "QUIT") { Send(w, "221 Bye"); break; }
            else Send(w, "502 Unknown");
          }
        }
      } catch {} finally { if (pasv != null) try { pasv.Stop(); } catch {} }
    }
  }
}
ENDTEXT
STRTOFILE(m.lcCode, m.lcCs, 0)
loWsh = CREATEOBJECT("WScript.Shell")
lnRc  = m.loWsh.Run('"' + m.lcCsc + '" /nologo /target:library /platform:anycpu /out:"' + m.lcDll + '" "' + m.lcCs + '"', 0, .T.)
loSrv = IIF(m.lnRc == 0 AND FILE(m.lcDll), DOTNET_CREATE(m.lcDll, "SmpFtp.MiniFtp", m.lcRoot), .NULL.)
lnPort = IIF(VARTYPE(m.loSrv) == "O", m.loSrv.Port, 0)

STRTOFILE("Hello FTP/SFTP World!", m.lcUp, 0)
lnH = IIF(m.lnPort > 0, FTP_CONNECT("127.0.0.1", "demo", "pass", m.lnPort, .T., "FTP", "", 10), 0)
llOk = .F.
IF m.lnH > 0
    = FTP_PUT(m.lnH, m.lcUp, "hello.txt")
    lcList = FTP_LIST(m.lnH, "")
    lnSz   = FTP_SIZE(m.lnH, "hello.txt")
    = FTP_GET(m.lnH, "hello.txt", m.lcDn)
    = FTP_DELETE(m.lnH, "hello.txt")
    = FTP_DISCONNECT(m.lnH)
    llOk = ('"hello.txt"' $ m.lcList AND m.lnSz == 21 AND FILETOSTR(m.lcDn) == "Hello FTP/SFTP World!")
ENDIF

* Show SFTP session creation works cleanly too (real transfer requires an SSH/SFTP server)
lnSftp = SFTP_CONNECT("127.0.0.1", "user", "pass", 22, "", 3)
llOk   = m.llOk AND (m.lnSftp > 0) AND '"sftpAvailable":true' $ m.lcInfo
= FTP_DISCONNECT(m.lnSftp)

tcOutput = "FTP_SIZE('hello.txt')=" + TRANSFORM(m.lnSz) + " | SFTP_HANDLE=" + TRANSFORM(m.lnSftp) + ;
           CHR(13)+CHR(10) + "FTP_LIST=" + m.lcList + CHR(13)+CHR(10) + "FTP_INFO=" + LEFT(m.lcInfo, 220)

IF !m.tlSilent
    MESSAGEBOX("Loopback FTP LIST:" + CHR(13)+CHR(10) + m.lcList + CHR(13)+CHR(10) + m.lcInfo, 64, "Sample 26: FTP / FTPS / SFTP")
ENDIF

IF VARTYPE(m.loSrv) == "O"
    m.loSrv.Stop()
    loSrv = .NULL.
ENDIF
TRY
    ERASE (m.lcCs)
    ERASE (m.lcDll)
    ERASE (m.lcUp)
    ERASE (m.lcDn)
    RD (m.lcRoot)
CATCH
ENDTRY
tlPassed = m.llOk
RETURN m.llOk
