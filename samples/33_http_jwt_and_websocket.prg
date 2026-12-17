* ============================================================================
* Sample 33: HTTP_REQUEST / HTTP_UPLOAD, JWT (HS256/RS256) & WebSocket Client
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\33_http_jwt_and_websocket.prg
* Silent output capture:
*   DO samples\33_http_jwt_and_websocket.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lnSrv, lnPort, lcHttpResp, lcUpFile, lcUpResp, loHttp, loUp, lcTokHs, lcVerHs, lcKeys, lcTokRs, lcVerRs
LOCAL lcCs, lcDll, lcCsc, loWsh, lnRc, lcCode, loWsSrv, lnWsPort, lnWs, lcWsRecv, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

* 1) HTTP_REQUEST + Multipart HTTP_UPLOAD against local embedded HTTP server
lnSrv  = HTTPSRV_START(0)
lnPort = HTTPSRV_PORT(m.lnSrv)
= HTTPSRV_ROUTE(m.lnSrv, "GET", "/api/ping", '{"pong":true,"vfp":9}', 200, "application/json")
= HTTPSRV_ROUTE(m.lnSrv, "POST", "/api/upload", '{"uploaded":true}', 200, "application/json")

lcHttpResp = HTTP_REQUEST("GET", "http://127.0.0.1:" + TRANSFORM(m.lnPort) + "/api/ping")
lcUpFile   = ADDBS(SYS(2023)) + "foxp_up_" + SYS(2015) + ".txt"
STRTOFILE("Multipart upload bytes", m.lcUpFile, 0)
lcUpResp = HTTP_UPLOAD("http://127.0.0.1:" + TRANSFORM(m.lnPort) + "/api/upload", "doc", m.lcUpFile, '{"tag":"v1"}')
ERASE (m.lcUpFile)
= HTTPSRV_STOP(m.lnSrv)

* 2) JWT HS256 & RS256 Sign / Verify / Decode
lcTokHs = JWT_SIGN('{"sub":"u101","role":"admin","exp":2999999999}', "MyJwtSecret#2026", "HS256")
lcVerHs = JWT_VERIFY(m.lcTokHs, "MyJwtSecret#2026", .T.)
lcKeys  = RSA_KEYGEN(2048)
lcTokRs = JWT_SIGN('{"sub":"svc","scope":"api"}', m.lcKeys, "RS256")
lcVerRs = JWT_VERIFY(m.lcTokRs, m.lcKeys, .T.)

* 3) Live Local Loopback WebSocket Echo via WinHttpWebSocket
lcCs  = ADDBS(SYS(2023)) + "foxp_wssrv_" + SYS(2015) + ".cs"
lcDll = FORCEEXT(m.lcCs, "dll")
lcCsc = "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"
TEXT TO m.lcCode NOSHOW
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
[assembly: ComVisible(false)]
namespace SmpWs {
  public class MiniWs {
    private readonly TcpListener _srv;
    private volatile bool _stop = false;
    public int Port { get; private set; }
    public MiniWs() {
      _srv = new TcpListener(IPAddress.Loopback, 0); _srv.Start();
      Port = ((IPEndPoint)_srv.LocalEndpoint).Port;
      new Thread(() => { while (!_stop) { try { var c = _srv.AcceptTcpClient(); ThreadPool.QueueUserWorkItem(_ => Handle(c)); } catch { break; } } }) { IsBackground = true }.Start();
    }
    public void Stop() { _stop = true; try { _srv.Stop(); } catch {} }
    private void Handle(TcpClient c) {
      try {
        using (c) using (var ns = c.GetStream()) {
          var r = new StreamReader(ns, Encoding.ASCII);
          string line, key = "";
          while (!string.IsNullOrEmpty(line = r.ReadLine())) {
            if (line.StartsWith("Sec-WebSocket-Key:", StringComparison.OrdinalIgnoreCase)) key = line.Substring(18).Trim();
          }
          string acc = Convert.ToBase64String(SHA1.Create().ComputeHash(Encoding.ASCII.GetBytes(key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11")));
          byte[] hs = Encoding.ASCII.GetBytes("HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: " + acc + "\r\n\r\n");
          ns.Write(hs, 0, hs.Length);
          int b0 = ns.ReadByte(), b1 = ns.ReadByte();
          int len = b1 & 0x7F; bool masked = (b1 & 0x80) != 0;
          byte[] mask = new byte[4]; if (masked) ns.Read(mask, 0, 4);
          byte[] pay = new byte[len]; int got = 0; while (got < len) got += ns.Read(pay, got, len - got);
          if (masked) for (int i = 0; i < len; i++) pay[i] ^= mask[i % 4];
          byte[] rep = new byte[2 + len]; rep[0] = 0x81; rep[1] = (byte)len;
          Array.Copy(pay, 0, rep, 2, len);
          ns.Write(rep, 0, rep.Length); ns.Flush(); Thread.Sleep(50);
        }
      } catch {}
    }
  }
}
ENDTEXT
STRTOFILE(m.lcCode, m.lcCs, 0)
loWsh = CREATEOBJECT("WScript.Shell")
lnRc  = m.loWsh.Run('"' + m.lcCsc + '" /nologo /target:library /platform:anycpu /out:"' + m.lcDll + '" "' + m.lcCs + '"', 0, .T.)
loWsSrv  = IIF(m.lnRc == 0 AND FILE(m.lcDll), DOTNET_CREATE(m.lcDll, "SmpWs.MiniWs"), .NULL.)
lnWsPort = IIF(VARTYPE(m.loWsSrv) == "O", m.loWsSrv.Port, 0)
lnWs     = IIF(m.lnWsPort > 0, WS_CONNECT("ws://127.0.0.1:" + TRANSFORM(m.lnWsPort) + "/"), 0)
lcWsRecv = "{}"
IF m.lnWs > 0
    = WS_SEND(m.lnWs, "Hello FoxPlus WS")
    lcWsRecv = WS_RECV(m.lnWs)
    = WS_CLOSE(m.lnWs)
ENDIF
IF VARTYPE(m.loWsSrv) == "O"
    m.loWsSrv.Stop()
    loWsSrv = .NULL.
ENDIF
TRY
    ERASE (m.lcCs)
    ERASE (m.lcDll)
CATCH
ENDTRY

loHttp = JSON(m.lcHttpResp)
loUp   = JSON(m.lcUpResp)
llOk = (VARTYPE(m.loHttp) == "O" AND m.loHttp.status == 200 AND '"pong":true' $ m.loHttp.body AND ;
        VARTYPE(m.loUp) == "O" AND m.loUp.status == 200 AND '"uploaded":true' $ m.loUp.body AND ;
        '"valid":true' $ m.lcVerHs AND '"valid":true' $ m.lcVerRs AND '"Hello FoxPlus WS"' $ m.lcWsRecv)

tcOutput = "HTTP=" + m.lcHttpResp + CHR(13)+CHR(10) + ;
           "UPLOAD=" + m.lcUpResp + CHR(13)+CHR(10) + ;
           "JWT_HS256=" + m.lcVerHs + CHR(13)+CHR(10) + ;
           "JWT_RS256=" + m.lcVerRs + CHR(13)+CHR(10) + ;
           "WS_RECV=" + m.lcWsRecv

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 33: HTTP / Upload / JWT / WebSocket")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
