* ============================================================================
* Sample 05: Bidirectional UTF-8 JSON Engine (JSON String/File <-> VFP Object)
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\05_json_bidirectional.prg
* Silent output capture:
*   DO samples\05_json_bidirectional.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcJsonIn, loOrder, lcFile, lcOutJson, loDisk, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcJsonIn = '{"orderId":101,"customer":"' + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16) + '",' + ;
           '"paid":true,"total":12500.50,"notes":null,"tags":["VIP","ERP"]}'

* 1) JSON string -> VFP Object + Collection
loOrder = JSON(m.lcJsonIn)

* 2) Mutate VFP object -> write pretty UTF-8 .json file & return string
loOrder.total = 15000.00
loOrder.tags.Add("Verified")
lcFile    = ADDBS(SYS(2023)) + "foxp_order_" + SYS(2015) + ".json"
lcOutJson = JSON(m.loOrder, m.lcFile, .T.)

* 3) .json file -> VFP Object
loDisk = JSON(m.lcFile)

llOk = (VARTYPE(m.loOrder) == "O" AND m.loOrder.orderId == 101 AND m.loOrder.paid == .T. AND ;
        ISNULL(m.loOrder.notes) AND VARTYPE(m.loDisk) == "O" AND ;
        m.loDisk.total == 15000.00 AND m.loDisk.tags.Count == 3 AND m.loDisk.tags.Item(3) == "Verified")

tcOutput = m.lcOutJson

IF !m.tlSilent
    MESSAGEBOX(m.lcOutJson, 64, "Sample 05: Bidirectional JSON")
ENDIF

ERASE (m.lcFile)
tlPassed = m.llOk
RETURN m.llOk
