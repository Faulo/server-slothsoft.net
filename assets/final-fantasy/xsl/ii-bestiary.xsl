<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://www.w3.org/1999/xhtml"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:sf2="http://schema.slothsoft.net/final-fantasy/ii"
                xmlns:exsl="http://exslt.org/common" exclude-result-prefixes="sf2 exsl">
    <xsl:variable name="enemy-elements">
        <elements xmlns="">
            <element bit="128">Ice</element>
            <element bit="64">Body</element>
            <element bit="32">Poison</element>
            <element bit="16">Death</element>
            <element bit="8">Lightning</element>
            <element bit="4">Mind</element>
            <element bit="2">Fire</element>
            <element bit="1">Matter</element>
        </elements>
    </xsl:variable>

    <xsl:template match="sf2:enemies">
        <div class="ff-bestiary">
            <div class="ff-ui ff-grid ff-scroll ff-enemy-grid" data-ff-version="{$edition}" style="--ff-scale: 2; --ff-background: transparent">
                <xsl:apply-templates select="sf2:enemy" mode="card">
                    <xsl:sort select="translate(@name, 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')" />
                </xsl:apply-templates>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="sf2:enemy" mode="card">
        <xsl:variable name="moves" select="sf2:ability-ref[not(@id = preceding-sibling::sf2:ability-ref/@id)]" />
        <fieldset id="enemy-{@id}" class="ff-ui ff-panel ff-enemy-card" data-ff-version="{$edition}" style="--ff-scale: 2">
            <legend><xsl:value-of select="@name" /></legend>
            <div class="ff-enemy-overview">
                <table class="ff-enemy-stats" aria-label="Battle stats">
                    <tbody>
                        <tr><th scope="row">HP</th><td class="ff-number"><xsl:value-of select="@hp" /></td></tr>
                        <tr><th scope="row">MP</th><td class="ff-number"><xsl:value-of select="@mp" /></td></tr>
                        <tr><th scope="row">Rank</th><td class="ff-number"><xsl:value-of select="@rank" /></td></tr>
                        <tr><th scope="row">Attack</th><td class="ff-number"><xsl:value-of select="@attack" /></td></tr>
                        <tr><th scope="row">Accuracy</th><td class="ff-number"><xsl:value-of select="concat(@hits, '×', @accuracy, '%')" /></td></tr>
                        <tr><th scope="row">Defense</th><td class="ff-number"><xsl:value-of select="@defense" /></td></tr>
                        <tr><th scope="row">Evasion</th><td class="ff-number"><xsl:value-of select="concat(@evade-level, '×', @evade, '%')" /></td></tr>
                        <tr><th scope="row">Magic evasion</th><td class="ff-number"><xsl:value-of select="concat(@magic-evade-level, '×', @magic-evade, '%')" /></td></tr>
                        <tr><th scope="row">Base fear</th><td class="ff-number"><xsl:value-of select="concat(@base-fear, '%')" /></td></tr>
                        <tr><th scope="row">Average drop value</th><td class="ff-number"><xsl:value-of select="@average-drop-value" /> gil</td></tr>
                        <xsl:if test="@on-hit">
                            <tr><th scope="row">On hit</th><td><xsl:call-template name="on-hit"><xsl:with-param name="row" select="." /></xsl:call-template></td></tr>
                        </xsl:if>
                        <xsl:if test="@family-mask &gt; 0">
                            <tr><th scope="row">Family</th><td>
                                <xsl:call-template name="mask-labels">
                                    <xsl:with-param name="mask" select="@family-mask" />
                                    <xsl:with-param name="labels" select="exsl:node-set($monster-families)/families/family" />
                                </xsl:call-template>
                            </td></tr>
                        </xsl:if>
                    </tbody>
                </table>
                <div class="ff-enemy-moves">
                    <div class="ff-enemy-sprite">
                        <img class="ff-pixel-art" src="/slothsoft@final-fantasy/ii/gfx/enemy?version={$edition}&amp;id={@id}" alt="" loading="lazy" />
                    </div>
                    <xsl:call-template name="enemy-moves">
                        <xsl:with-param name="heading" select="'Spells'" />
                        <xsl:with-param name="moves" select="$moves[key('ability', @id)/@magic-id &lt;= 40]" />
                    </xsl:call-template>
                    <xsl:call-template name="enemy-moves">
                        <xsl:with-param name="heading" select="'Abilities'" />
                        <xsl:with-param name="moves" select="$moves[key('ability', @id)/@magic-id &gt; 40]" />
                    </xsl:call-template>
                </div>
            </div>
            <xsl:call-template name="enemy-affinity">
                <xsl:with-param name="heading" select="'Weak to'" />
                <xsl:with-param name="mask" select="number(@weakness-mask)" />
            </xsl:call-template>
            <xsl:call-template name="enemy-affinity">
                <xsl:with-param name="heading" select="'Resists'" />
                <xsl:with-param name="mask" select="number(@resist-mask)" />
            </xsl:call-template>
            <xsl:call-template name="enemy-affinity">
                <xsl:with-param name="heading" select="'Absorbs'" />
                <xsl:with-param name="mask" select="number(@absorb-mask)" />
            </xsl:call-template>
        </fieldset>
    </xsl:template>

    <xsl:template name="enemy-moves">
        <xsl:param name="heading" />
        <xsl:param name="moves" />
        <xsl:if test="$moves">
            <div class="ff-enemy-rotation">
                <h2><xsl:value-of select="$heading" /></h2>
                <ul class="ff-inline-list">
                    <xsl:for-each select="$moves">
                        <xsl:variable name="move" select="key('ability', @id)" />
                        <li>
                            <xsl:choose>
                                <xsl:when test="$move/@magic-id &lt;= 40">
                                    <a href="{$base}Spells/#spell-{$move/@magic-id}"><xsl:value-of select="concat($move/@name, ' ', $move/@level)" /></a>
                                </xsl:when>
                                <xsl:otherwise>
                                    <a href="{$base}Abilities/#ability-{@id}"><xsl:value-of select="concat($move/@name, ' ', $move/@level)" /></a>
                                </xsl:otherwise>
                            </xsl:choose>
                        </li>
                    </xsl:for-each>
                </ul>
            </div>
        </xsl:if>
    </xsl:template>

    <xsl:template name="enemy-affinity">
        <xsl:param name="heading" />
        <xsl:param name="mask" />
        <xsl:if test="$mask &gt; 0">
            <div class="ff-enemy-affinity">
                <h2><xsl:value-of select="$heading" /></h2>
                <ul class="ff-inline-list">
                    <xsl:for-each select="exsl:node-set($enemy-elements)/elements/element[floor($mask div @bit) mod 2 = 1]">
                        <li><xsl:value-of select="." /></li>
                    </xsl:for-each>
                </ul>
            </div>
        </xsl:if>
    </xsl:template>
</xsl:stylesheet>
