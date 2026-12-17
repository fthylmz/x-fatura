<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="metadata">
    <div class="document-metadata">
      <div class="document-identifiers">
        <p>
          <span class="field-label">ÖZELLEŞTİRME NO: </span><xsl:value-of select="cbc:CustomizationID"/>
        </p>
        <p>
          <span class="field-label">SENARYO: </span><xsl:value-of select="cbc:ProfileID"/>
        </p>
        <p>
          <span class="field-label">ETTN: </span><xsl:value-of select="cbc:UUID"/>
        </p>
      </div>
      <div class="metadata-fields">
        <div>
          <p class="eyebrow">FATURA NO</p>
          <p class="metadata-primary"><xsl:value-of select="cbc:ID"/></p>
        </div>
        <div>
          <p class="eyebrow">FATURA TARİHİ</p>
          <p class="metadata-primary">
            <xsl:value-of select="format-date(xs:date(cbc:IssueDate[normalize-space()]), $date-pattern)"/>
            <xsl:if test="normalize-space(cbc:IssueTime)">
              <xsl:text> </xsl:text>
              <span class="issue-time">(<xsl:value-of select="format-time(xs:time(cbc:IssueTime), '[H01]:[m01]')"/>)</span>
            </xsl:if>
          </p>
        </div>
        <div>
          <p class="eyebrow">FATURA TİPİ</p>
          <p><xsl:value-of select="cbc:InvoiceTypeCode"/></p>
        </div>
        <div>
          <p class="eyebrow">PARA BİRİMİ</p>
          <p><xsl:value-of select="cbc:DocumentCurrencyCode"/></p>
        </div>
      </div>
      <xsl:variable name="returns" select="
        if (normalize-space(cbc:InvoiceTypeCode) = 'IADE')
        then cac:BillingReference/cac:InvoiceDocumentReference[normalize-space(cbc:ID) or normalize-space(cbc:IssueDate)]
        else ()"/>
      <xsl:variable name="references" select="$despatch-references, $returns"/>
      <xsl:if test="$references">
        <div class="document-references">
          <xsl:for-each select="$references">
            <xsl:variable name="label" select="if (self::cac:DespatchDocumentReference) then 'İRSALİYE' else 'İADE FATURA'"/>
            <p>
              <xsl:if test="normalize-space(cbc:ID)">
                <span class="reference-field">
                  <span class="field-label"><xsl:value-of select="$label"/> NO: </span>
                  <xsl:value-of select="cbc:ID"/>
                </span>
              </xsl:if>
              <xsl:if test="normalize-space(cbc:IssueDate)">
                <span class="reference-field">
                  <span class="field-label"><xsl:value-of select="$label"/> TARİHİ: </span>
                  <xsl:value-of select="format-date(xs:date(cbc:IssueDate), $date-pattern)"/>
                </span>
              </xsl:if>
            </p>
          </xsl:for-each>
        </div>
      </xsl:if>
    </div>
  </xsl:template>
</xsl:stylesheet>
