<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://www.w3.org/1999/xhtml" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:sf1="http://schema.slothsoft.net/final-fantasy/i" exclude-result-prefixes="sf1">
    <xsl:key name="abilities" match="sf1:abilities/sf1:ability" use="@id" />
    <xsl:key name="ability-users" match="sf1:enemies/sf1:enemy" use="sf1:ability-ref/@id" />

    <xsl:template name="abilities">
        <fieldset class="ff-ui ff-panel" style="--ff-scale: 2">
            <legend>Enemy Abilities</legend>
            <div class="ff-scroll" tabindex="0" role="region" aria-label="Enemy abilities table">
                <table>
                    <thead>
                        <tr>
                            <th scope="col">Ability</th>
                            <th scope="col">Effect</th>
                            <th scope="col">Accuracy</th>
                            <th scope="col">Element</th>
                            <th scope="col">Used by</th>
                        </tr>
                    </thead>
                    <tbody>
                        <xsl:for-each select="sf1:abilities/sf1:ability">
                            <xsl:sort select="@name" />
                            <tr id="ability-{@id}">
                                <th scope="row">
                                    <xsl:value-of select="@name" />
                                </th>
                                <xsl:call-template name="effect-description" />
                                <xsl:call-template name="accuracy" />
                                <td>
                                    <xsl:call-template name="resistance">
                                        <xsl:with-param name="mask" select="number(@element-mask)" />
                                    </xsl:call-template>
                                </td>
                                <td>
                                    <ul class="ff-row ff-ability-users" style="--ff-wrap: wrap; --ff-gap: .375em">
                                        <xsl:for-each select="key('ability-users', @id)">
                                            <xsl:sort select="translate(@name, 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')" />
                                            <li>
                                                <a href="/FinalFantasy/I/Enemies/{$ff-i-query}#enemy-{@id}" title="{@name}">
                                                    <img class="ff-pixel-art" src="/slothsoft@final-fantasy/i/gfx/enemy/{@id}{$ff-i-query}" alt="{@name}" width="48" height="48" loading="lazy" />
                                                </a>
                                            </li>
                                        </xsl:for-each>
                                    </ul>
                                </td>
                            </tr>
                        </xsl:for-each>
                    </tbody>
                </table>
            </div>
        </fieldset>
    </xsl:template>

    <xsl:template name="enemies">
        <div class="ff-bestiary">
            <p>Escape check shows the earliest party leader level at which an enemy can flee at its starting morale. “morale” means it needs lower morale first. <a href="/FinalFantasy/I/Spells/{$ff-i-query}#spell-26">FEAR</a> can lower morale in battle.
            </p>
            <div id="ff-enemy-grid" class="ff-ui ff-grid ff-scroll ff-enemy-grid" style="--ff-scale: 2; --ff-background: transparent">
                <xsl:apply-templates select="sf1:enemies/sf1:enemy" mode="card">
                    <xsl:sort select="translate(@name, 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')" />
                </xsl:apply-templates>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="sf1:enemy" mode="card">
        <fieldset id="enemy-{@id}" class="ff-ui ff-panel ff-enemy-card" style="--ff-scale: 2">
            <legend>
                <xsl:value-of select="@name" />
            </legend>
            <div class="ff-enemy-overview">
                <table class="ff-enemy-stats" aria-label="Battle stats">
                    <tbody>
                        <tr>
                            <th scope="row">HP</th>
                            <td class="ff-number">
                                <xsl:value-of select="@hp" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">XP</th>
                            <td class="ff-number">
                                <xsl:value-of select="@experience" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Gold</th>
                            <td class="ff-number">
                                <xsl:value-of select="@gold" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Morale</th>
                            <td class="ff-number">
                                <xsl:value-of select="@morale" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Damage</th>
                            <td class="ff-number">
                                <xsl:value-of select="@damage" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Hits</th>
                            <td class="ff-number">
                                <xsl:value-of select="@hits" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Accuracy</th>
                            <td class="ff-number">
                                <xsl:value-of select="@hit" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Critical</th>
                            <td class="ff-number">
                                <xsl:value-of select="@critical" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Defense</th>
                            <td class="ff-number">
                                <xsl:value-of select="@absorb" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Evasion</th>
                            <td class="ff-number">
                                <xsl:value-of select="@evade" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Magic defense</th>
                            <td class="ff-number">
                                <xsl:value-of select="@magic-defense" />
                            </td>
                        </tr>
                        <tr>
                            <th scope="row">Escape check</th>
                            <td class="ff-number">
                                <xsl:choose>
                                    <xsl:when test="@flee-min-leader-level">
                                        <xsl:text>level </xsl:text>
                                        <xsl:value-of select="@flee-min-leader-level" />
                                    </xsl:when>
                                    <xsl:otherwise>morale</xsl:otherwise>
                                </xsl:choose>
                            </td>
                        </tr>
                    </tbody>
                </table>
                <div class="ff-enemy-moves">
                    <div class="ff-enemy-sprite">
                        <img class="ff-pixel-art" src="/slothsoft@final-fantasy/i/gfx/enemy/{@id}{$ff-i-query}" alt="" loading="lazy" />
                    </div>
                    <xsl:call-template name="enemy-rotation">
                        <xsl:with-param name="heading" select="'Spells'" />
                        <xsl:with-param name="references" select="sf1:spell-ref" />
                    </xsl:call-template>
                    <xsl:call-template name="enemy-rotation">
                        <xsl:with-param name="heading" select="'Abilities'" />
                        <xsl:with-param name="references" select="sf1:ability-ref" />
                    </xsl:call-template>
                </div>
            </div>
            <div class="ff-enemy-affinity">
                <h2>Weak to</h2>
                <xsl:call-template name="resistance">
                    <xsl:with-param name="mask" select="number(@weakness-mask)" />
                </xsl:call-template>
            </div>
            <div class="ff-enemy-affinity">
                <h2>Resists</h2>
                <xsl:call-template name="resistance" />
            </div>
        </fieldset>
    </xsl:template>

    <xsl:template name="enemy-rotation">
        <xsl:param name="heading" />
        <xsl:param name="references" />
        <xsl:if test="$references">
            <div class="ff-enemy-rotation">
                <h2>
                    <xsl:value-of select="$heading" />
                </h2>
                <ul class="ff-inline-list">
                    <!-- Keep the full rotation when it contains different actions. -->
                    <xsl:apply-templates select="$references[position() = 1 or $references/@id != $references[1]/@id]" mode="rotation-link" />
                </ul>
            </div>
        </xsl:if>
    </xsl:template>

    <xsl:template match="sf1:spell-ref" mode="rotation-link">
        <li>
            <a href="/FinalFantasy/I/Spells/{$ff-i-query}#spell-{@id}">
                <xsl:value-of select="key('spells', @id)/@name" />
            </a>
        </li>
    </xsl:template>

    <xsl:template match="sf1:ability-ref" mode="rotation-link">
        <li>
            <a href="/FinalFantasy/I/Abilities/{$ff-i-query}#ability-{@id}">
                <xsl:value-of select="key('abilities', @id)/@name" />
            </a>
        </li>
    </xsl:template>
</xsl:stylesheet>
