<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:sfm="http://schema.slothsoft.net/farah/module"
                xmlns:str="http://exslt.org/strings" exclude-result-prefixes="sfm str">
    <xsl:variable name="ff-i-version" select="string(/*/sfm:param[@name='version']/@value)" />
    <xsl:variable name="ff-i-query">
        <xsl:if test="$ff-i-version != ''">
            <xsl:value-of select="concat('?version=', str:encode-uri($ff-i-version, true()))" />
        </xsl:if>
    </xsl:variable>
    <xsl:variable name="ff-i-extra-query">
        <xsl:if test="$ff-i-version != ''">
            <xsl:value-of select="concat('&amp;', substring($ff-i-query, 2))" />
        </xsl:if>
    </xsl:variable>
</xsl:stylesheet>
