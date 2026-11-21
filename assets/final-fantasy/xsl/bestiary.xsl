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
                                <td class="ff-prose" style="--ff-measure: 28ch">
                                    <ul class="ff-inline-list">
                                        <xsl:for-each select="key('ability-users', @id)">
                                            <xsl:sort select="translate(@name, 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')" />
                                            <li>
                                                <a href="/FinalFantasy/I/Enemies/#enemy-{@id}">
                                                    <xsl:call-template name="enemy-name" />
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
            <p>The flee level is the earliest an enemy can run at its starting morale. <a href="/FinalFantasy/I/Spells/#spell-26">FEAR</a> can lower morale in battle.
            </p>
            <div id="ff-enemy-filter" class="ff-enemy-filter" hidden="hidden">
                <label for="ff-enemy-search">Find an enemy</label>
                <input id="ff-enemy-search" type="search" aria-controls="ff-enemy-grid" />
                <output for="ff-enemy-search" id="ff-enemy-count" role="status"></output>
            </div>
            <div id="ff-enemy-grid" class="ff-ui ff-grid ff-scroll ff-enemy-grid" style="--ff-scale: 2; --ff-background: transparent">
                <xsl:for-each select="sf1:enemies/sf1:enemy">
                    <xsl:sort select="translate(@name, 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')" />
                    <section id="enemy-{@id}" class="ff-ui ff-panel ff-enemy-card" style="--ff-scale: 2" data-enemy-name="{@name}" aria-labelledby="enemy-name-{@id}">
                        <h2 id="enemy-name-{@id}">
                            <xsl:call-template name="enemy-name" />
                        </h2>
                        <div class="ff-enemy-overview">
                            <div class="ff-enemy-sprite">
                                <img class="ff-pixel-art" src="/slothsoft@final-fantasy/i/gfx/enemy/{@id}" alt="" loading="lazy" />
                            </div>
                            <dl class="ff-enemy-stats">
                                <dt>HP</dt>
                                <dd>
                                    <xsl:value-of select="@hp" />
                                </dd>
                                <dt>XP</dt>
                                <dd>
                                    <xsl:value-of select="@experience" />
                                </dd>
                                <dt>Gold</dt>
                                <dd>
                                    <xsl:value-of select="@gold" />
                                </dd>
                                <dt>Morale</dt>
                                <dd>
                                    <xsl:value-of select="@morale" />
                                </dd>
                            </dl>
                        </div>
                        <p>
                            <strong>Flee</strong>
                            <xsl:text> · </xsl:text>
                            <xsl:choose>
                                <xsl:when test="@flee-min-leader-level">Possible from leader level
                                    <xsl:value-of select="@flee-min-leader-level" />
                                </xsl:when>
                                <xsl:otherwise>Requires lower morale</xsl:otherwise>
                            </xsl:choose>
                        </p>
                        <details>
                            <summary>Battle details</summary>
                            <dl class="ff-enemy-stats">
                                <dt>Damage</dt>
                                <dd>
                                    <xsl:value-of select="@damage" />
                                </dd>
                                <dt>Hits</dt>
                                <dd>
                                    <xsl:value-of select="@hits" />
                                </dd>
                                <dt>Accuracy</dt>
                                <dd>
                                    <xsl:value-of select="@hit" />
                                </dd>
                                <dt>Critical</dt>
                                <dd>
                                    <xsl:value-of select="@critical" />
                                </dd>
                                <dt>Defense</dt>
                                <dd>
                                    <xsl:value-of select="@absorb" />
                                </dd>
                                <dt>Evasion</dt>
                                <dd>
                                    <xsl:value-of select="@evade" />
                                </dd>
                                <dt>Magic defense</dt>
                                <dd>
                                    <xsl:value-of select="@magic-defense" />
                                </dd>
                            </dl>
                            <div class="ff-enemy-resistance">
                                <strong>Weak to</strong>
                                <xsl:text> · </xsl:text>
                                <xsl:call-template name="resistance">
                                    <xsl:with-param name="mask" select="number(@weakness-mask)" />
                                </xsl:call-template>
                            </div>
                            <div class="ff-enemy-resistance">
                                <strong>Resists</strong>
                                <xsl:text> · </xsl:text>
                                <xsl:call-template name="resistance" />
                            </div>
                            <xsl:apply-templates select="sf1:spell-ref[1] | sf1:ability-ref[1]" mode="rotation" />
                        </details>
                    </section>
                </xsl:for-each>
            </div>
        </div>
    </xsl:template>

    <xsl:template name="enemy-name">
        <xsl:variable name="name" select="@name" />
        <xsl:value-of select="$name" />
        <xsl:if test="preceding-sibling::sf1:enemy[@name = $name]">
            <xsl:text> (</xsl:text>
            <xsl:value-of select="count(preceding-sibling::sf1:enemy[@name = $name]) + 1" />
            <xsl:text>)</xsl:text>
        </xsl:if>
    </xsl:template>

    <xsl:template match="sf1:spell-ref" mode="rotation">
        <strong>Spell rotation</strong>
        <ol>
            <xsl:for-each select="../sf1:spell-ref">
                <li>
                    <a href="/FinalFantasy/I/Spells/#spell-{@id}">
                        <xsl:value-of select="key('spells', @id)/@name" />
                    </a>
                </li>
            </xsl:for-each>
        </ol>
    </xsl:template>

    <xsl:template match="sf1:ability-ref" mode="rotation">
        <strong>Ability rotation</strong>
        <ol>
            <xsl:for-each select="../sf1:ability-ref">
                <li>
                    <a href="/FinalFantasy/I/Abilities/#ability-{@id}">
                        <xsl:value-of select="key('abilities', @id)/@name" />
                    </a>
                </li>
            </xsl:for-each>
        </ol>
    </xsl:template>
</xsl:stylesheet>
