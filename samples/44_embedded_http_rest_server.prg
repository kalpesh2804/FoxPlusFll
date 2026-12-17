* ============================================================================
* Sample 44: Embedded Local HTTP / Webhook REST Server (HTTPSRV_*)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\44_embedded_http_rest_server.prg
* Silent output capture:
*   DO samples\44_embedded_http_rest_server.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lnSrv, lnPort, lcUrlHealth, lcUrlDyn, lcHealth, loHealth, lnTask, lcReqJson
LOCAL loReq, lnReqId, lcDynResp, lcResJson, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lnSrv  = HTTPSRV_START(0, "127.0.0.1")
lnPort = HTTPSRV_PORT(m.lnSrv)

* 1) Zero-poll static route
= HTTPSRV_ROUTE(m.lnSrv, "GET", "/health", '{"status":"UP","engine":"FoxPlus"}', 200, "application/json")
lcUrlHealth = "http://127.0.0.1:" + TRANSFORM(m.lnPort) + "/health"
lcHealth    = HTTP_REQUEST("GET", m.lcUrlHealth)

* 2) Dynamic VFP handler route using MT_HTTP client + HTTPSRV_POLL + HTTPSRV_RESPOND
lcUrlDyn = "http://127.0.0.1:" + TRANSFORM(m.lnPort) + "/api/square?n=7"
lnTask   = MT_HTTP("GET", m.lcUrlDyn)

lcReqJson = HTTPSRV_POLL(m.lnSrv, 3000)
lcDynResp = ""
IF !EMPTY(m.lcReqJson)
    loReq   = JSON(m.lcReqJson)
    lnReqId = IIF(VARTYPE(m.loReq) == "O", m.loReq.reqId, 0)
    IF m.lnReqId > 0
        = HTTPSRV_RESPOND(m.lnReqId, 200, '{"n":7,"square":49}', "application/json")
    ENDIF
ENDIF

= MT_WAIT(m.lnTask, 5000, .T.)
lcResJson = MT_RESULT(m.lnTask)
= MT_FREE(m.lnTask)
= HTTPSRV_STOP(m.lnSrv)

loHealth = JSON(m.lcHealth)
llOk = (VARTYPE(m.loHealth) == "O" AND m.loHealth.status == 200 AND '"UP"' $ m.loHealth.body AND '"square":49' $ m.lcResJson)
tcOutput = "Port=" + TRANSFORM(m.lnPort) + " | Static=" + m.lcHealth + ;
           CHR(13)+CHR(10) + "PolledReq=" + m.lcReqJson + CHR(13)+CHR(10) + "ClientResp=" + m.lcResJson

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 44: Embedded HTTP Server")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
