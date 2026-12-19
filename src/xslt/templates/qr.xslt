<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="qr-fields">
    <xsl:variable name="totals" select="cac:LegalMonetaryTotal"/>
    <div id="qr-fields" hidden="hidden">
      <input type="hidden" name="vkntckn" value="{cac:AccountingSupplierParty/cac:Party/cac:PartyIdentification/cbc:ID[@schemeID = ('VKN', 'TCKN')]}"/>
      <input type="hidden" name="avkntckn" value="{cac:AccountingCustomerParty/cac:Party/cac:PartyIdentification/cbc:ID[@schemeID = ('VKN', 'TCKN')]}"/>
      <input type="hidden" name="senaryo" value="{cbc:ProfileID}"/>
      <input type="hidden" name="tip" value="{cbc:InvoiceTypeCode}"/>
      <input type="hidden" name="tarih" value="{cbc:IssueDate}"/>
      <input type="hidden" name="no" value="{cbc:ID}"/>
      <input type="hidden" name="ettn" value="{cbc:UUID}"/>
      <input type="hidden" name="parabirimi" value="{cbc:DocumentCurrencyCode}"/>
      <input type="hidden" name="malhizmettoplam" value="{$totals/cbc:LineExtensionAmount}"/>
      <xsl:for-each select="cac:TaxTotal/cac:TaxSubtotal[cac:TaxCategory/cac:TaxScheme/cbc:TaxTypeCode = '0015']">
        <xsl:variable name="rate" as="xs:decimal" select="xs:decimal(cbc:Percent)"/>
        <input type="hidden" name="kdvmatrah({$rate})" value="{cbc:TaxableAmount}"/>
        <input type="hidden" name="hesaplanankdv({$rate})" value="{cbc:TaxAmount}"/>
      </xsl:for-each>
      <input type="hidden" name="vergidahil" value="{$totals/cbc:TaxInclusiveAmount}"/>
      <input type="hidden" name="odenecek" value="{$totals/cbc:PayableAmount}"/>
    </div>
  </xsl:template>
</xsl:stylesheet>
