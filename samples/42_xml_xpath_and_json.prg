* ============================================================================
* Sample 42: UTF-8 XML Parser, XPath Evaluator & Bidirectional XML <-> JSON
* ============================================================================
* How to run in VFP 9:
*   CD C:\FoxPlus
*   DO samples\42_xml_xpath_and_json.prg
* Silent output capture:
*   DO samples\42_xml_xpath_and_json.prg WITH .T., llOk, lcOut
* ============================================================================
LPARAMETERS tlSilent, tlPassed, tcOutput
LOCAL lcFll, lcXml, lcAst, lcXItem, lcXAttrs, lcJson, lcBackXml, llOk
SET TALK OFF

lcFll = FULLPATH(ADDBS(JUSTPATH(SYS(16))) + "..\FoxPlus.fll")
IF !FILE(m.lcFll)
    lcFll = FULLPATH("FoxPlus.fll")
ENDIF
SET LIBRARY TO (m.lcFll) ADDITIVE

lcXml = '<?xml version="1.0" encoding="UTF-8"?>' + ;
        '<inv:Invoice xmlns:inv="urn:foxplus" id="INV-2026">' + ;
        '  <inv:Party>' + STRCONV("E0A4A8E0A4AEE0A4B8E0A58DE0A4A4E0A587", 16) + '</inv:Party>' + ;
        '  <inv:Items>' + ;
        '    <inv:Item id="A1" sku="SKU-10">Keyboard</inv:Item>' + ;
        '    <inv:Item id="B2" sku="SKU-20">Mouse <![CDATA[& Pad]]></inv:Item>' + ;
        '  </inv:Items>' + ;
        '</inv:Invoice>'

lcAst     = XML_PARSE(m.lcXml)
lcXItem   = XML_XPATH(m.lcXml, "//inv:Item[@id='B2']", .T.)
lcXAttrs  = XML_XPATH(m.lcXml, "//inv:Item/@sku", .F.)
lcJson    = XML_TO_JSON(m.lcXml, .F.)
lcBackXml = JSON_TO_XML(m.lcJson, "Invoice")

llOk = ('"tag":"inv:Invoice"' $ m.lcAst AND m.lcXItem == "Mouse & Pad" AND ;
        '"SKU-10"' $ m.lcXAttrs AND '"SKU-20"' $ m.lcXAttrs AND ;
        '"@id":"INV-2026"' $ m.lcJson AND "<inv:Party>" $ m.lcBackXml)

tcOutput = "XPath B2=" + m.lcXItem + " | SKUs=" + m.lcXAttrs + CHR(13)+CHR(10) + ;
           "XML_TO_JSON=" + m.lcJson

IF !m.tlSilent
    MESSAGEBOX(m.tcOutput, 64, "Sample 42: XML & XPath Engine")
ENDIF
tlPassed = m.llOk
RETURN m.llOk
