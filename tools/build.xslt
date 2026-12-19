<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:asset="urn:x-fatura:asset"
  exclude-result-prefixes="#all">
  <xsl:output method="xml" encoding="UTF-8" indent="no"/>
  <xsl:strip-space elements="xsl:variable"/>
  <xsl:mode on-no-match="shallow-copy"/>
  <xsl:param name="base-uri" as="xs:string" required="yes"/>
  <xsl:param name="minify" as="xs:boolean" select="false()"/>

  <xsl:template match="comment()">
    <xsl:if test="not($minify)">
      <xsl:copy/>
    </xsl:if>
  </xsl:template>

  <xsl:template match="text()[not(normalize-space())]">
    <xsl:if test="not($minify) or parent::xsl:text or ancestor::*[@xml:space][1]/@xml:space = 'preserve'">
      <xsl:copy/>
    </xsl:if>
  </xsl:template>

  <!-- Keep prefixes used by XPath expressions, including those declared on a module root. -->
  <xsl:template match="*">
    <xsl:copy copy-namespaces="no">
      <xsl:copy-of select="namespace::*[. ne 'urn:x-fatura:asset']"/>
      <xsl:apply-templates select="@* except @asset:href"/>
      <xsl:apply-templates select="@asset:href, node()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="xsl:include">
    <xsl:variable name="module" as="element(xsl:stylesheet)" select="document(@href)/xsl:stylesheet"/>
    <xsl:apply-templates select="$module/*"/>
  </xsl:template>

  <xsl:template match="style/@asset:href">
    <xsl:variable name="text" select="unparsed-text(resolve-uri(., $base-uri), 'UTF-8')"/>
    <xsl:choose>
      <xsl:when test="$minify">
        <!-- Keep CSS strings, escapes and license comments intact. -->
        <xsl:analyze-string select="$text" regex="&quot;([^&quot;\\]|\\.)*&quot;|'([^'\\]|\\.)*'|\\.|/\*.*?\*/" flags="s">
          <xsl:matching-substring>
            <xsl:if test="not(starts-with(., '/*')) or starts-with(., '/*!')">
              <xsl:value-of select="."/>
            </xsl:if>
          </xsl:matching-substring>
          <xsl:non-matching-substring>
            <xsl:value-of select="replace(replace(., '\s+', ' '), '\s*([{},;])\s*|(:)\s+', '$1$2')"/>
          </xsl:non-matching-substring>
        </xsl:analyze-string>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$text"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="script/@asset:href">
    <xsl:variable name="uri" select="resolve-uri(., $base-uri)"/>
    <xsl:if test="starts-with(., 'src/vendor/')">
      <xsl:text>/*&#10;</xsl:text>
      <xsl:value-of select="unparsed-text(resolve-uri('LICENSE', $uri), 'UTF-8')"/>
      <xsl:text>&#10;*/&#10;</xsl:text>
    </xsl:if>
    <xsl:value-of select="unparsed-text($uri, 'UTF-8')"/>
  </xsl:template>

  <xsl:template match="xsl:variable/@asset:href">
    <xsl:variable name="data" select="doc(resolve-uri(., $base-uri))/*"/>
    <xsl:choose>
      <xsl:when test="$minify">
        <xsl:apply-templates select="$data"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="$data"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="svg[@asset:href]">
    <xsl:variable name="uri" select="resolve-uri(@asset:href, $base-uri)"/>
    <xsl:if test="not(starts-with(@asset:href, 'local/')) or unparsed-text-available($uri)">
      <xsl:copy-of select="doc($uri)/*"/>
    </xsl:if>
  </xsl:template>

  <xsl:template match="xsl:import | xsl:result-document | asset:* | @asset:*">
    <xsl:message terminate="yes">Unsupported build instruction: <xsl:value-of select="name()"/></xsl:message>
  </xsl:template>
</xsl:stylesheet>
