<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:fmt="urn:x-fatura:formatting"
  exclude-result-prefixes="#all">

  <xsl:decimal-format name="tr" decimal-separator="," grouping-separator="."/>

  <xsl:function name="fmt:uppercase" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:sequence select="upper-case(translate($value, 'iı', 'İI'))"/>
  </xsl:function>

  <xsl:function name="fmt:unit" as="xs:string">
    <xsl:param name="code" as="xs:string?"/>
    <xsl:variable name="unit" select="$units/units/unit[@code = $code]"/>
    <xsl:sequence select="string(($unit/@display[normalize-space()], $unit/@abbreviation, $code)[1])"/>
  </xsl:function>

  <xsl:function name="fmt:number" as="xs:string?">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:variable name="raw" select="normalize-space($value)"/>
    <xsl:if test="$raw ne ''">
      <xsl:if test="not($raw castable as xs:decimal)">
        <xsl:message terminate="yes">Expected a decimal value.</xsl:message>
      </xsl:if>
      <!-- Only group the integer part. Keep every source digit after the decimal point. -->
      <xsl:variable name="sign" select="substring($raw, 1, 1)[. = ('-', '+')]"/>
      <xsl:variable name="whole" select="substring-before(concat(replace($raw, '^[+-]', ''), '.'), '.')"/>
      <xsl:variable name="fraction" select="substring-after($raw, '.')"/>
      <xsl:sequence select="concat($sign, format-number(xs:integer(concat('0', $whole)), '#.##0', 'tr'),
        ',', $fraction, substring('00', 1, 2 - string-length($fraction)))"/>
    </xsl:if>
  </xsl:function>

  <xsl:function name="fmt:currency" as="xs:string?">
    <xsl:param name="code" as="xs:string?"/>
    <xsl:sequence select="if ($code = 'TRY') then '₺'
      else if ($code = 'USD') then '$'
      else if ($code = 'EUR') then '€'
      else $code"/>
  </xsl:function>

  <xsl:function name="fmt:amount" as="xs:string?">
    <xsl:param name="node" as="element()?"/>
    <xsl:if test="normalize-space($node)">
      <xsl:sequence select="string-join((fmt:number($node), fmt:currency($node/@currencyID[normalize-space()])), ' ')"/>
    </xsl:if>
  </xsl:function>

  <xsl:function name="fmt:percent" as="xs:string">
    <xsl:param name="value" as="xs:anyAtomicType"/>
    <xsl:sequence select="concat('%', translate(string($value), '.', ','))"/>
  </xsl:function>

  <xsl:function name="fmt:date" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:sequence select="replace($value, '^([0-9]{4})-([0-9]{2})-([0-9]{2})$', '$3.$2.$1')"/>
  </xsl:function>
</xsl:stylesheet>
