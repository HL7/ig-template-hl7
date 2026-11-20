<?xml version="1.0" encoding="UTF-8"?>
<!--
  - Extract the organization, family, realm and id from the IG's id.  Expectation is that the id will be in the form:
  -   hl7.[family].[realm].id or hl7.[family].id (presumed universal)
  - Holler if realm isn't valid or family isn't valid
  - finally, spit out the 'artifact' code based on the IG (FAMILY-us-[id] or FAMILY-[id]) as a property named jiraSpecFile
  - which will be used to name the Jira Spec file proposed as a default
  -->
<xsl:stylesheet version="1.0" xmlns:f="http://hl7.org/fhir" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
	<xsl:output method="text" encoding="UTF-8"/>
	<xsl:template match="f:ImplementationGuide">
    <xsl:variable name="id" select="f:id/@value"/>
    <xsl:variable name="org" select="substring-before($id, '.')"/>
    <xsl:variable name="basefamily" select="substring-before(substring-after($id, '.'), '.')"/>
    <xsl:variable name="family">
      <xsl:choose>
        <xsl:when test="$basefamily='xprod'">other</xsl:when>
        <xsl:when test="$basefamily='ehrs'">other</xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$basefamily"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="realm">
      <xsl:choose>
        <xsl:when test="$id='hl7.fhir.cda' or $id='hl7.fhir.v2'">
          <xsl:text>uv</xsl:text>
        </xsl:when>
        <xsl:when test="contains(substring-after($id, concat($basefamily, '.')), '.')">
          <xsl:value-of select="substring-before(substring-after($id, concat($basefamily, '.')), '.')"/>
        </xsl:when>
        <xsl:otherwise>uv</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="code">
      <xsl:choose>
        <xsl:when test="$id='hl7.fhir.cda' or $id='hl7.fhir.v2'">
          <xsl:value-of select="substring-after($id, 'hl7.fhir.')"/>
        </xsl:when>
        <xsl:when test="f:definition/f:parameter[f:code/@value='jira-code']">
          <xsl:value-of select="f:definition/f:parameter[f:code/@value='jira-code']/f:value/@value"/>
        </xsl:when>
        <xsl:when test="$realm!=''">
          <xsl:value-of select="substring-after($id, concat($realm, '.'))"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="substring-after($id, concat($basefamily, '.'))"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:if test="not($org='hl7')">
      <xsl:message terminate="yes">
        <xsl:value-of select="concat('When using the HL7 template, the IG id must start with &quot;hl7.&quot; - found ', $id)"/>
      </xsl:message>
    </xsl:if>
    <xsl:if test="not($family='ehrs' or $family='cda' or $family='fhir' or $family='v2' or $family='other')">
      <xsl:message terminate="yes">
        <xsl:value-of select="concat('Unrecognized family in id: ', $id, '.  ImplementationGuide.id must be in the form &quot;', 'hl7.[family].[realm].id', '&quot; where family is ehrs, cda, fhir, v2, xprod, or other')"/>
      </xsl:message>
    </xsl:if>
    <xsl:if test="not($realm='us' or $realm='uv' or $realm='eu')">
      <xsl:message terminate="yes">
        <xsl:value-of select="concat('Unrecognized realm in id: ', $id, '.  ImplementationGuide.id must be in the form &quot;', 'hl7.[family].[realm].id', '&quot; where realm is uv, us or eu.')"/>
      </xsl:message>
    </xsl:if>
    <xsl:variable name="jiraSpecFile">
      <xsl:value-of select="translate($family, 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')"/>
      <xsl:choose>
        <xsl:when test="$realm='uv' or ($code='ccda' and $id!='hl7.fhir.us.ccda')">-</xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat('-', $realm, '-')"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:value-of select="$code"/>
    </xsl:variable>
    <!-- A name that fails the check leaves the jiraSpecFile property unset, so ant skips the Jira download and
         the proposed Jira file and reports an error in the QA instead of stopping the build -->
    <xsl:choose>
      <xsl:when test="$code='' or string-length($jiraSpecFile)&gt;50 or translate($jiraSpecFile, 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-', '')!='' or not(starts-with($jiraSpecFile, 'CDA-') or starts-with($jiraSpecFile, 'FHIR-') or starts-with($jiraSpecFile, 'OTHER-') or starts-with($jiraSpecFile, 'V2-'))">
        <xsl:message>
          <xsl:value-of select="concat('Invalid Jira specification file name &quot;', $jiraSpecFile, '&quot;.  It must start with CDA-, FHIR-, OTHER- or V2-, be at most 50 characters and only contain the characters a-z, A-Z, 0-9 and &quot;-&quot;.  If the code was derived from the ImplementationGuide id, set the jira-code parameter instead.')"/>
        </xsl:message>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="concat('jiraSpecFile:', $jiraSpecFile, '&#x0a;')"/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:variable name="packagepath" select="substring-after(substring-before(f:url/@value, 'ImplementationGuide'), 'http://hl7.org/')"/>
    <xsl:if test="starts-with(f:url/@value, 'http://hl7.org/') and $packagepath!='' and translate($packagepath, 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-./', '')='' and not(contains($packagepath, '..')) and not(contains($packagepath, '//')) and substring($packagepath, string-length($packagepath))='/'">
      <xsl:value-of select="concat('packagelisturl:http://hl7.org/', $packagepath, 'package-list.json&#x0a;')"/>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
