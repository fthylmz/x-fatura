<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:fmt="urn:x-fatura:formatting"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">

  <xsl:decimal-format decimal-separator="," grouping-separator="."/>
  <xsl:variable name="number-pattern" select="'#.##0,00##'"/>
  <xsl:variable name="date-pattern" select="'[D01].[M01].[Y0001]'"/>

  <xsl:function name="fmt:uppercase" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:sequence select="upper-case(translate($value, 'iı', 'İI'))"/>
  </xsl:function>

  <xsl:function name="fmt:tax-name" as="xs:string">
    <xsl:param name="scheme" as="element(cac:TaxScheme)?"/>
    <xsl:variable name="code" select="normalize-space($scheme/cbc:TaxTypeCode)"/>
    <xsl:value-of select="($data/codes/taxes/tax[@code = $code], $scheme/cbc:Name)[1]"/>
  </xsl:function>

  <xsl:template match="cac:TaxSubtotal/cbc:Percent">
    <xsl:if test="normalize-space()">
      <xsl:value-of select="concat(' (%', format-number(xs:decimal(.), '0,####'), ')')"/>
    </xsl:if>
  </xsl:template>

  <xsl:function name="fmt:amount" as="xs:string?">
    <xsl:param name="node" as="element()?"/>
    <xsl:if test="normalize-space($node)">
      <xsl:variable name="code" select="$node/@currencyID[normalize-space()]"/>
      <xsl:variable name="currency" select="($data/codes/currencies/currency[@code = $code], $code)[1]"/>
      <xsl:value-of select="format-number(xs:decimal($node), $number-pattern), $currency" separator="&#160;"/>
    </xsl:if>
  </xsl:function>
</xsl:stylesheet>
