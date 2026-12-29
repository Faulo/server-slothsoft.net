<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://www.w3.org/1999/xhtml"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:sf2="http://schema.slothsoft.net/final-fantasy/ii" exclude-result-prefixes="sf2">
    <xsl:template match="sf2:atlas">
        <xsl:variable name="edition" select="@rom-version" />
        <xsl:variable name="map" select="sf2:map[@id = current()/@selected]" />
        <xsl:variable name="base" select="concat('/FinalFantasy/II/', $edition, '/')" />
        <xsl:choose>
            <xsl:when test="sf2:unavailable"><p role="status"><xsl:value-of select="sf2:unavailable" /></p></xsl:when>
            <xsl:otherwise>
                <fieldset class="ff-panel ff-ui" data-ff-version="{$edition}" style="--ff-scale: 2">
                    <legend><xsl:value-of select="$map/@name" /></legend>
                    <form action="{$base}Maps/" method="get">
                        <label for="ff2-map-selector">Map</label>
                        <select id="ff2-map-selector" name="map">
                            <xsl:for-each select="sf2:map">
                                <option value="{@id}">
                                    <xsl:if test="@id = $map/@id"><xsl:attribute name="selected">selected</xsl:attribute></xsl:if>
                                    <xsl:value-of select="@name" />
                                    <xsl:if test="@id != 'world' and not(starts-with(@name, 'Map '))"> (<xsl:value-of select="@id" />)</xsl:if>
                                </option>
                            </xsl:for-each>
                        </select>
                        <button type="submit">Show map</button>
                    </form>
                    <figure class="ff-ii-atlas">
                        <img src="/slothsoft@final-fantasy/ii/gfx/map?version={$edition}&amp;map={$map/@id}" alt="{$map/@name}" />
                        <xsl:for-each select="$map/sf2:connection | $map/sf2:chest | $map/sf2:npc[@kind != 'npc' or @name]">
                            <xsl:variable name="x" select="(@x + 0.5) * 100 div $map/@width" />
                            <xsl:variable name="y" select="(@y + 0.5) * 100 div $map/@height" />
                            <xsl:variable name="label"><xsl:call-template name="map-label" /></xsl:variable>
                            <a class="ff-ii-atlas-marker" style="left:{$x}%;top:{$y}%" title="{$label}" aria-label="{$label}" id="tile-{@x}-{@y}">
                                <xsl:attribute name="href">
                                    <xsl:choose>
                                        <xsl:when test="@target"><xsl:value-of select="concat($base, 'Maps/?map=', @target)" /></xsl:when>
                                        <xsl:otherwise><xsl:value-of select="concat('#point-', @x, '-', @y)" /></xsl:otherwise>
                                    </xsl:choose>
                                </xsl:attribute>
                            </a>
                        </xsl:for-each>
                    </figure>
                    <xsl:if test="$map/sf2:connection | $map/sf2:chest | $map/sf2:npc[@kind != 'npc' or @name]">
                        <h2>Locations</h2>
                        <ul>
                            <xsl:for-each select="$map/sf2:connection | $map/sf2:chest | $map/sf2:npc[@kind != 'npc' or @name]">
                                <li id="point-{@x}-{@y}">
                                    <a href="#tile-{@x}-{@y}">(<xsl:value-of select="@x" />, <xsl:value-of select="@y" />)</a>
                                    <xsl:text> </xsl:text>
                                    <xsl:choose>
                                        <xsl:when test="@target">
                                            <a href="{$base}Maps/?map={@target}"><xsl:call-template name="map-label" /></a>
                                        </xsl:when>
                                        <xsl:otherwise><xsl:call-template name="map-label" /></xsl:otherwise>
                                    </xsl:choose>
                                    <xsl:if test="@battle-id"> (<a href="#encounter-{@battle-id}">guarded</a>)</xsl:if>
                                </li>
                            </xsl:for-each>
                        </ul>
                    </xsl:if>
                    <xsl:if test="$map/sf2:encounter">
                        <h2>Encounters</h2>
                        <ul>
                            <xsl:for-each select="$map/sf2:encounter">
                                <li id="encounter-{@id}">
                                    <xsl:for-each select="sf2:enemy">
                                        <xsl:if test="position() != 1">, </xsl:if>
                                        <xsl:value-of select="@min" /><xsl:if test="@min != @max">–<xsl:value-of select="@max" /></xsl:if>
                                        <xsl:text> × </xsl:text>
                                        <a href="{$base}Enemies/#enemy-{@id}"><xsl:value-of select="@name" /></a>
                                    </xsl:for-each>
                                </li>
                            </xsl:for-each>
                        </ul>
                    </xsl:if>
                </fieldset>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="map-label">
        <xsl:choose>
            <xsl:when test="@kind = 'return'">Return to <xsl:value-of select="@target-name" /></xsl:when>
            <xsl:when test="@kind = 'exit'">Exit to <xsl:value-of select="@target-name" /></xsl:when>
            <xsl:when test="@target"><xsl:value-of select="@target-name" /></xsl:when>
            <xsl:when test="@gil"><xsl:value-of select="@gil" /> gil</xsl:when>
            <xsl:when test="@name"><xsl:value-of select="@name" /></xsl:when>
            <xsl:when test="@kind = 'shop'">Shop</xsl:when>
            <xsl:when test="@kind = 'inn'">Inn</xsl:when>
            <xsl:when test="@kind = 'sanctuary'">Sanctuary</xsl:when>
        </xsl:choose>
    </xsl:template>
</xsl:stylesheet>
