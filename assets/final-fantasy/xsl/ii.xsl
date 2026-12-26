<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://www.w3.org/1999/xhtml"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:sfm="http://schema.slothsoft.net/farah/module"
                xmlns:sf2="http://schema.slothsoft.net/final-fantasy/ii"
                xmlns:exsl="http://exslt.org/common" exclude-result-prefixes="sfm sf2 exsl">
    <xsl:include href="farah://slothsoft@slothsoft.net/final-fantasy/xsl/ii-bestiary" />
    <xsl:key name="ability" match="sf2:ability" use="@id" />
    <xsl:key name="ability-users" match="sf2:enemy" use="sf2:ability-ref/@id" />

    <xsl:variable name="catalog" select="/*/sfm:document-info/sf2:final-fantasy" />
    <xsl:variable name="edition" select="$catalog/@rom-version" />
    <xsl:variable name="base" select="concat('/FinalFantasy/II/', $edition, '/')" />
    <xsl:variable name="view" select="$catalog/../@name" />
    <xsl:variable name="columns">
        <columns xmlns="">
            <weapons>
                <column field="price">Sell value</column>
                <column field="attack">Attack</column>
                <column field="accuracy">Hit bonus</column>
                <column field="spell-penalty">Spell penalty</column>
            </weapons>
            <shields>
                <column field="price">Sell value</column>
                <column field="evasion-factor">Evasion factor</column>
                <column field="spell-penalty">Spell penalty</column>
            </shields>
            <armor>
                <column field="price">Sell value</column>
                <column field="defense">Defense</column>
                <column field="evasion-penalty">Evasion penalty</column>
                <column field="magic-evasion-bonus">Magic evasion bonus</column>
                <column field="spell-penalty">Spell penalty</column>
            </armor>
            <spells>
                <column field="price">Tome sell value</column>
                <column field="accuracy">Base accuracy</column>
                <column field="power">Base power</column>
            </spells>
            <abilities>
                <column field="level">Level</column>
                <column field="accuracy">Accuracy</column>
            </abilities>
        </columns>
    </xsl:variable>

    <xsl:template match="/*">
        <article class="ff-contain">
            <xsl:choose>
                <xsl:when test="not($catalog)">
                    <p>Reference pages for the NES version of Final Fantasy II.</p>
                    <ul>
                        <li><a href="/FinalFantasy/II/NeoDemiforce/">Neo Demiforce</a></li>
                        <li><a href="/FinalFantasy/II/ChaosRush/">Chaos Rush</a></li>
                    </ul>
                </xsl:when>
                <xsl:when test="$view = 'home'">
                    <ul>
                        <li><a href="{$base}Weapons/">Weapons</a></li>
                        <li><a href="{$base}Armor/">Armor</a></li>
                        <li><a href="{$base}Spells/">Spells</a></li>
                        <li><a href="{$base}Abilities/">Abilities</a></li>
                        <li><a href="{$base}Enemies/">Enemies</a></li>
                    </ul>
                    <xsl:apply-templates select="$catalog/sf2:unavailable" />
                </xsl:when>
                <xsl:when test="$catalog/sf2:unavailable">
                    <xsl:apply-templates select="$catalog/sf2:unavailable" />
                </xsl:when>
                <xsl:when test="$view = 'enemies'">
                    <xsl:apply-templates select="$catalog/sf2:enemies" />
                </xsl:when>
                <xsl:otherwise>
                    <div class="ff-ii-lists">
                        <xsl:apply-templates select="$catalog/*[local-name() = $view]" />
                    </div>
                </xsl:otherwise>
            </xsl:choose>
        </article>
    </xsl:template>

    <xsl:template match="sf2:unavailable">
        <p role="status"><xsl:value-of select="." /></p>
    </xsl:template>

    <xsl:template match="sf2:weapons">
        <xsl:variable name="weapons" select="sf2:weapon" />
        <xsl:variable name="categories">
            <categories xmlns="">
                <category kind="unarmed">Unarmed</category>
                <category kind="knife">Knives</category>
                <category kind="staff">Staves</category>
                <category kind="spear">Spears</category>
                <category kind="sword">Swords</category>
                <category kind="axe">Axes</category>
                <category kind="bow">Bows</category>
            </categories>
        </xsl:variable>
        <xsl:for-each select="exsl:node-set($categories)/categories/category">
            <xsl:variable name="kind" select="@kind" />
            <xsl:call-template name="table">
                <xsl:with-param name="title" select="." />
                <xsl:with-param name="rows" select="$weapons[@kind = $kind]" />
                <xsl:with-param name="group" select="'weapons'" />
            </xsl:call-template>
        </xsl:for-each>
    </xsl:template>

    <xsl:template match="sf2:abilities">
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Enemy Abilities'" />
            <xsl:with-param name="rows" select="sf2:ability[@magic-id &gt; 40]" />
            <xsl:with-param name="group" select="'abilities'" />
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="sf2:armor">
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Shields'" />
            <xsl:with-param name="rows" select='sf2:shield' />
            <xsl:with-param name="group" select="'shields'" />
        </xsl:call-template>
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Body'" />
            <xsl:with-param name="rows" select='sf2:piece[@kind = "body"]' />
            <xsl:with-param name="group" select="'armor'" />
        </xsl:call-template>
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Head'" />
            <xsl:with-param name="rows" select='sf2:piece[@kind = "head"]' />
            <xsl:with-param name="group" select="'armor'" />
        </xsl:call-template>
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Hands'" />
            <xsl:with-param name="rows" select='sf2:piece[@kind = "hands"]' />
            <xsl:with-param name="group" select="'armor'" />
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="sf2:spells">
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Black Magic'" />
            <xsl:with-param name="rows" select="sf2:spell[@school = 'black']" />
            <xsl:with-param name="group" select="'spells'" />
        </xsl:call-template>
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'White Magic'" />
            <xsl:with-param name="rows" select="sf2:spell[@school = 'white']" />
            <xsl:with-param name="group" select="'spells'" />
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="table">
        <xsl:param name="title" />
        <xsl:param name="rows" />
        <xsl:param name="group" />
        <xsl:variable name="fields" select="exsl:node-set($columns)/columns/*[local-name() = $group]/column" />
        <fieldset class="ff-ui ff-panel" data-ff-version="{$edition}" style="--ff-scale: 2">
            <legend><xsl:value-of select="$title" /></legend>
            <div class="ff-scroll">
                <table>
                    <thead>
                        <tr>
                            <th scope="col">Name</th>
                            <xsl:for-each select="$fields">
                                <th scope="col"><xsl:value-of select="." /></th>
                            </xsl:for-each>
                            <xsl:if test="$group = 'abilities'"><th scope="col">Used by</th></xsl:if>
                        </tr>
                    </thead>
                    <tbody>
                        <xsl:for-each select="$rows">
                            <xsl:variable name="row" select="." />
                            <tr id="{local-name()}-{@id}">
                                <th scope="row"><xsl:value-of select="@name" /></th>
                                <xsl:for-each select="$fields">
                                    <td class="ff-number"><xsl:value-of select="$row/@*[name() = current()/@field]" /></td>
                                </xsl:for-each>
                                <xsl:if test="$group = 'abilities'">
                                    <td>
                                        <xsl:for-each select="key('ability-users', @id)">
                                            <xsl:if test="position() != 1">, </xsl:if>
                                            <a href="{$base}Enemies/#enemy-{@id}"><xsl:value-of select="@name" /></a>
                                        </xsl:for-each>
                                    </td>
                                </xsl:if>
                            </tr>
                        </xsl:for-each>
                    </tbody>
                </table>
            </div>
        </fieldset>
    </xsl:template>
</xsl:stylesheet>
