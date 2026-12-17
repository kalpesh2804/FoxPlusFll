* ============================================================================
* Sample 32: Native SMTP Email (HTML + UTF-8 + Attachments) & IMAP Client
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\32_smtp_mail_and_imap.prg
* Silent output capture:
*   DO samples\32_smtp_mail_and_imap.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcCs, lcDll, lcCsc, lcAtt, loWsh, lnRc, lcCode, loSrv
LOCAL lnSmtpPort, lnImapPort, llSent, lcReceived, lnImap, lcImapResp, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcCs  = ADDBS(SYS(2023)) + "foxp_mailsrv_" + SYS(2015) + ".cs"
lcDll = FORCEEXT(m.lcCs, "dll")
lcAtt = ADDBS(SYS(2023)) + "foxp_att_" + SYS(2015) + ".txt"
lcCsc = "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"
STRTOFILE("Invoice Attachment Payload", m.lcAtt, 0)

TEXT TO m.lcCode NOSHOW
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
[assembly: ComVisible(false)]
namespace SmpMail {
  public class MiniMailSrv {
    private readonly TcpListener _smtp, _imap;
    private volatile bool _stop = false;
    public int SmtpPort { get; private set; }
    public int ImapPort { get; private set; }
    public string LastRawMail { get; private set; }
    public MiniMailSrv() {
      LastRawMail = "";
      _smtp = new TcpListener(IPAddress.Loopback, 0); _smtp.Start();
      SmtpPort = ((IPEndPoint)_smtp.LocalEndpoint).Port;
      _imap = new TcpListener(IPAddress.Loopback, 0); _imap.Start();
      ImapPort = ((IPEndPoint)_imap.LocalEndpoint).Port;
      new Thread(() => { while (!_stop) { try { var c = _smtp.AcceptTcpClient(); ThreadPool.QueueUserWorkItem(_ => HandleSmtp(c)); } catch { break; } } }) { IsBackground = true }.Start();
      new Thread(() => { while (!_stop) { try { var c = _imap.AcceptTcpClient(); ThreadPool.QueueUserWorkItem(_ => HandleImap(c)); } catch { break; } } }) { IsBackground = true }.Start();
    }
    public void Stop() { _stop = true; try { _smtp.Stop(); } catch {} try { _imap.Stop(); } catch {} }
    private void HandleSmtp(TcpClient c) {
      try {
        using (c) using (var r = new StreamReader(c.GetStream(), Encoding.UTF8))
        using (var w = new StreamWriter(c.GetStream(), Encoding.ASCII) { NewLine = "\r\n", AutoFlush = true }) {
          w.WriteLine("220 localhost MiniSmtp Ready");
          string line; bool inData = false; var sb = new StringBuilder();
          while ((line = r.ReadLine()) != null) {
            if (inData) {
              if (line == ".") { inData = false; LastRawMail = sb.ToString(); w.WriteLine("250 OK Queued"); }
              else sb.AppendLine(line);
              continue;
            }
            string u = line.ToUpperInvariant();
            if (u.StartsWith("EHLO") || u.StartsWith("HELO")) { w.WriteLine("250-localhost"); w.WriteLine("250 AUTH PLAIN LOGIN"); }
            else if (u == "AUTH LOGIN") { w.WriteLine("334 VXNlcm5hbWU6"); r.ReadLine(); w.WriteLine("334 UGFzc3dvcmQ6"); r.ReadLine(); w.WriteLine("235 Authenticated"); }
            else if (u.StartsWith("AUTH ")) w.WriteLine("235 Authenticated");
            else if (u.StartsWith("MAIL FROM:") || u.StartsWith("RCPT TO:")) w.WriteLine("250 OK");
            else if (u == "DATA") { inData = true; w.WriteLine("354 Start mail input"); }
            else if (u == "QUIT") { w.WriteLine("221 Bye"); break; }
            else w.WriteLine("250 OK");
          }
        }
      } catch {}
    }
    private void HandleImap(TcpClient c) {
      try {
        using (c) using (var r = new StreamReader(c.GetStream(), Encoding.UTF8))
        using (var w = new StreamWriter(c.GetStream(), Encoding.ASCII) { NewLine = "\r\n", AutoFlush = true }) {
          w.WriteLine("* OK MiniImap Ready");
          string line;
          while ((line = r.ReadLine()) != null) {
            int sp = line.IndexOf(' ');
            string tag = sp > 0 ? line.Substring(0, sp) : "A1";
            string cmd = sp > 0 ? line.Substring(sp + 1).ToUpperInvariant() : line.ToUpperInvariant();
            if (cmd.StartsWith("SELECT ")) { w.WriteLine("* 3 EXISTS"); w.WriteLine(tag + " OK [READ-WRITE] SELECT completed"); }
            else if (cmd == "LOGOUT") { w.WriteLine("* BYE logging out"); w.WriteLine(tag + " OK LOGOUT completed"); break; }
            else w.WriteLine(tag + " OK completed");
          }
        }
      } catch {}
    }
  }
}
ENDTEXT
STRTOFILE(m.lcCode, m.lcCs, 0)
loWsh = CREATEOBJECT("WScript.Shell")
lnRc  = m.loWsh.Run('"' + m.lcCsc + '" /nologo /target:library /platform:anycpu /out:"' + m.lcDll + '" "' + m.lcCs + '"', 0, .T.)
loSrv = IIF(m.lnRc == 0 AND FILE(m.lcDll), DOTNET_CREATE(m.lcDll, "SmpMail.MiniMailSrv"), .NULL.)

lnSmtpPort = IIF(VARTYPE(m.loSrv) == "O", m.loSrv.SmtpPort, 0)
lnImapPort = IIF(VARTYPE(m.loSrv) == "O", m.loSrv.ImapPort, 0)

llSent = IIF(m.lnSmtpPort > 0, ;
    MAIL_SEND("127.0.0.1", m.lnSmtpPort, "demo@local.test", "secret", ;
              "sender@local.test", "user@local.test", ;
              "Invoice " + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16), ;
              "<b>Order Confirmed</b>", .T., m.lcAtt, "NONE", "LOGIN"), .F.)
lcReceived = IIF(VARTYPE(m.loSrv) == "O", m.loSrv.LastRawMail, "")

lnImap     = IIF(m.lnImapPort > 0, IMAP_CONNECT("127.0.0.1", m.lnImapPort, "demo", "secret", .F.), 0)
lcImapResp = IIF(m.lnImap > 0, IMAP_CMD(m.lnImap, "SELECT INBOX"), "{}")
IF m.lnImap > 0
    = IMAP_CLOSE(m.lnImap)
ENDIF

llOk = (m.llSent AND "multipart/mixed" $ m.lcReceived AND "foxp_att_" $ m.lcReceived AND ;
        '"ok":true' $ m.lcImapResp AND "* 3 EXISTS" $ m.lcImapResp)

tcOutput = "MAIL_SEND=" + TRANSFORM(m.llSent) + " (MIME bytes=" + TRANSFORM(LEN(m.lcReceived)) + ;
           ") | IMAP SELECT=" + m.lcImapResp

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 32: SMTP & IMAP")
ENDIF

IF VARTYPE(m.loSrv) == "O"
    m.loSrv.Stop()
    loSrv = .NULL.
ENDIF
TRY
    ERASE (m.lcCs)
    ERASE (m.lcDll)
    ERASE (m.lcAtt)
CATCH
ENDTRY
tlPassed = m.llOk
RETURN m.llOk
