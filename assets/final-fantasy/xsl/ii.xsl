<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://www.w3.org/1999/xhtml"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:sfm="http://schema.slothsoft.net/farah/module"
                xmlns:sf2="http://schema.slothsoft.net/final-fantasy/ii"
                xmlns:exsl="http://exslt.org/common" exclude-result-prefixes="sfm sf2 exsl">
    <xsl:include href="farah://slothsoft@slothsoft.net/final-fantasy/xsl/ii-bestiary" />
    <xsl:include href="farah://slothsoft@slothsoft.net/final-fantasy/xsl/ii-maps" />
    <xsl:include href="farah://slothsoft@slothsoft.net/final-fantasy/xsl/ii-editor" />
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
                <column field="evasion-factor">Evasion factor</column>
                <column field="element-mask" format="elements">Elements</column>
                <column field="bonus-mask" format="families">Effective against</column>
                <column format="on-hit">On hit</column>
                <column format="cast">Battle use</column>
                <column field="buy-price">Buy price</column>
                <column format="sources">Found at</column>
            </weapons>
            <shields>
                <column field="price">Sell value</column>
                <column field="evasion-factor">Evasion factor</column>
                <column field="spell-penalty">Spell penalty</column>
                <column field="attack">Attack</column>
                <column field="accuracy">Hit bonus</column>
                <column field="resist-mask" format="elements">Resists</column>
                <column format="cast">Battle use</column>
                <column field="buy-price">Buy price</column>
                <column format="sources">Found at</column>
            </shields>
            <armor>
                <column field="price">Sell value</column>
                <column field="defense">Defense</column>
                <column field="evasion-penalty">Evasion penalty</column>
                <column field="magic-evasion-bonus">Magic evasion bonus</column>
                <column field="spell-penalty">Spell penalty</column>
                <column field="resist-mask" format="elements">Resists</column>
                <column format="bonus">Stat bonus</column>
                <column field="buy-price">Buy price</column>
                <column format="sources">Found at</column>
            </armor>
            <spells>
                <column field="price">Tome sell value</column>
                <column field="accuracy">Base accuracy</column>
                <column field="power">Base power</column>
                <column field="element-mask" format="elements">Element</column>
                <column field="inflicts" format="text">Inflicts</column>
                <column field="default-target" format="text">Default target</column>
                <column field="tome-name">Tome</column>
                <column format="cast">Tome battle use</column>
                <column field="buy-price">Tome buy price</column>
                <column format="sources">Tome sources</column>
            </spells>
            <abilities>
                <column field="level">Level</column>
                <column field="accuracy">Accuracy</column>
                <column field="power">Power</column>
                <column field="element-mask" format="elements">Element</column>
                <column field="inflicts" format="text">Inflicts</column>
                <column field="target" format="text">Target</column>
                <column field="bonus-family-mask" format="families">Bonus against</column>
                <column format="effect">Base effect</column>
            </abilities>
            <consumables>
                <column format="cast">Battle use</column>
                <column format="field-use">Field use</column>
                <column field="buy-price">Buy price</column>
                <column field="price">Sell value</column>
                <column format="sources">Found at</column>
            </consumables>
            <key-items>
                <column format="cast">Battle use</column>
                <column format="quest-use">Quest use</column>
                <column format="sources">Found at</column>
            </key-items>
        </columns>
    </xsl:variable>
    <xsl:variable name="monster-families">
        <families xmlns="">
            <family bit="1">Flying</family>
            <family bit="2">Aquatic</family>
            <family bit="4">Earth</family>
            <family bit="8">Giant</family>
            <family bit="16">Magic</family>
            <family bit="32">Dragon</family>
            <family bit="64">Werebeast</family>
            <family bit="128">Undead</family>
        </families>
    </xsl:variable>

    <xsl:template match="/*">
        <article class="ff-contain">
            <xsl:choose>
                <xsl:when test="sfm:document-info/sf2:atlas">
                    <xsl:apply-templates select="sfm:document-info/sf2:atlas" />
                </xsl:when>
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
                        <li><a href="{$base}Items/">Items</a></li>
                        <li><a href="{$base}Maps/">Maps</a></li>
                        <li><a href="{$base}Editor/">Save Editor</a></li>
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

    <xsl:template match="sf2:items">
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Consumables'" />
            <xsl:with-param name="rows" select="sf2:item[@kind = 'consumable']" />
            <xsl:with-param name="group" select="'consumables'" />
        </xsl:call-template>
        <xsl:call-template name="table">
            <xsl:with-param name="title" select="'Key Items'" />
            <xsl:with-param name="rows" select="sf2:item[@kind = 'key']" />
            <xsl:with-param name="group" select="'key-items'" />
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="mask-labels">
        <xsl:param name="mask" />
        <xsl:param name="labels" />
        <xsl:for-each select="$labels[floor($mask div @bit) mod 2 = 1]">
            <xsl:if test="position() != 1">, </xsl:if>
            <xsl:value-of select="." />
        </xsl:for-each>
    </xsl:template>

    <xsl:template name="on-hit">
        <xsl:param name="row" />
        <xsl:choose>
            <xsl:when test="$row/@inflicts"><xsl:value-of select="$row/@inflicts" /></xsl:when>
            <xsl:when test="$row/@on-hit = 'drain-hp'">Drain HP</xsl:when>
            <xsl:when test="$row/@on-hit = 'drain-mp'">Drain MP</xsl:when>
            <xsl:when test="$row/@on-hit = 'healing'">Healing</xsl:when>
            <xsl:when test="$row/@on-hit = 'ripper'">Ripper (bonus damage lost to a bug)</xsl:when>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="battle-use">
        <xsl:param name="row" />
        <xsl:if test="$row/@cast-name">
            <xsl:choose>
                <xsl:when test="$row/@cast-magic-id &lt;= 40 and local-name($row) != 'spell'">
                    <a href="{$base}Spells/#spell-{$row/@cast-magic-id}"><xsl:value-of select="$row/@cast-name" /></a>
                </xsl:when>
                <xsl:otherwise><xsl:value-of select="$row/@cast-name" /></xsl:otherwise>
            </xsl:choose>
            <xsl:text> </xsl:text>
            <xsl:value-of select="$row/@cast-level" />
            <br />
            <xsl:value-of select="translate($row/@cast-target, '-', ' ')" />
            <xsl:text>, </xsl:text>
            <xsl:value-of select="$row/@cast-base-accuracy" />
            <xsl:text>% base accuracy</xsl:text>
            <br />
            <xsl:value-of select="$row/@cast-power" />
            <xsl:text> base power</xsl:text>
            <xsl:if test="$row/@cast-effect-min">
                <br />
                <xsl:call-template name="effect-range">
                    <xsl:with-param name="minimum" select="$row/@cast-effect-min" />
                    <xsl:with-param name="maximum" select="$row/@cast-effect-max" />
                    <xsl:with-param name="unit" select="$row/@cast-effect-unit" />
                    <xsl:with-param name="condition" select="$row/@cast-effect-condition" />
                </xsl:call-template>
            </xsl:if>
            <xsl:if test="$row/@cast-bonus-family-mask &gt; 0">
                <br />Bonus against <xsl:call-template name="mask-labels">
                    <xsl:with-param name="mask" select="$row/@cast-bonus-family-mask" />
                    <xsl:with-param name="labels" select="exsl:node-set($monster-families)/families/family" />
                </xsl:call-template>
            </xsl:if>
            <xsl:choose>
                <xsl:when test="$row/@break-threshold &gt;= 99"><br />Always used up</xsl:when>
                <xsl:otherwise>
                    <br />
                    <span title="The item breaks if the battle roll (0–99) is at or below this value.">Break roll: <xsl:value-of select="$row/@break-threshold" /> or less</span>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:if>
    </xsl:template>

    <xsl:template name="effect-range">
        <xsl:param name="minimum" />
        <xsl:param name="maximum" />
        <xsl:param name="unit" />
        <xsl:param name="condition" />
        <xsl:if test="$unit">
            <span title="Single-target range at base power, before stat bonuses, evasion and affinities">
                <xsl:value-of select="$minimum" />
                <xsl:if test="$minimum != $maximum">–<xsl:value-of select="$maximum" /></xsl:if>
                <xsl:text> </xsl:text>
                <xsl:value-of select="translate($unit, '-', ' ')" />
            </span>
            <xsl:choose>
                <xsl:when test="$condition = 'below-max-hp'"> after the caster loses HP</xsl:when>
                <xsl:when test="$condition = 'undead-target'"> against undead</xsl:when>
            </xsl:choose>
        </xsl:if>
    </xsl:template>

    <xsl:template name="field-use">
        <xsl:param name="row" />
        <xsl:choose>
            <xsl:when test="$row/@field-use = 'restore-hp'">Restore <xsl:value-of select="$row/@field-min" />–<xsl:value-of select="$row/@field-max" /> HP</xsl:when>
            <xsl:when test="$row/@field-use = 'restore-mp'">Restore <xsl:value-of select="$row/@field-min" />–<xsl:value-of select="$row/@field-max" /> MP</xsl:when>
            <xsl:when test="$row/@field-use = 'restore-all-hp-mp'">Fully restore HP and MP</xsl:when>
            <xsl:when test="$row/@field-use = 'rest-outdoors'">Fully restore the party's HP and MP outdoors</xsl:when>
            <xsl:when test="$row/@field-use = 'revive'">Revive with 1 HP</xsl:when>
            <xsl:when test="starts-with($row/@field-use, 'cure-')">Cure <xsl:value-of select="substring-after($row/@field-use, 'cure-')" /></xsl:when>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="item-sources">
        <xsl:param name="sources" />
        <xsl:if test="$sources">
            <details>
                <summary><xsl:value-of select="count($sources)" /></summary>
                <ul>
                    <xsl:for-each select="$sources">
                        <li>
                            <xsl:choose>
                                <xsl:when test="@kind = 'shop'">Shop <xsl:value-of select="@id" />, <xsl:value-of select="@price" /> gil</xsl:when>
                                <xsl:when test="@kind = 'treasure'">
                                    Chest <xsl:value-of select="@id" />
                                    <xsl:if test="@battle-id"> (<a href="{$base}Maps/?map={@map-id}#encounter-{@battle-id}">guarded</a>)</xsl:if>
                                </xsl:when>
                                <xsl:when test="@kind = 'drop'">
                                    Drop from <a href="{$base}Enemies/#enemy-{@id}"><xsl:value-of select="@name" /></a>
                                    <xsl:text> (</xsl:text><xsl:value-of select="@rolls" /><xsl:text>/100 rolls)</xsl:text>
                                </xsl:when>
                                <xsl:when test="@kind = 'starting-equipment'">
                                    Starting equipment for
                                    <xsl:choose>
                                        <xsl:when test="@name"><xsl:value-of select="@name" /></xsl:when>
                                        <xsl:otherwise>party member <xsl:value-of select="@id + 1" /></xsl:otherwise>
                                    </xsl:choose>
                                </xsl:when>
                                <xsl:when test="@kind = 'scripted'">
                                    <xsl:value-of select="@label" />
                                    <xsl:if test="@interaction = 'keyword'"> (ask)</xsl:if>
                                    <xsl:if test="@requires-item">
                                        <xsl:variable name="required" select="@requires-item" />
                                        <xsl:text> with </xsl:text><a href="{$base}Items/#item-{$required}"><xsl:value-of select="$catalog/sf2:items/sf2:item[@id = $required]/@name" /></a>
                                    </xsl:if>
                                </xsl:when>
                            </xsl:choose>
                            <xsl:if test="@map-id">, <a href="{$base}Maps/?map={@map-id}#tile-{@x}-{@y}"><xsl:value-of select="@map-name" /></a> (<xsl:value-of select="@x" />, <xsl:value-of select="@y" />)</xsl:if>
                        </li>
                    </xsl:for-each>
                </ul>
            </details>
        </xsl:if>
    </xsl:template>

    <xsl:template name="quest-use">
        <xsl:param name="uses" />
        <xsl:if test="$uses">
            <ul>
                <xsl:for-each select="$uses">
                    <li>
                        <xsl:choose>
                            <xsl:when test="@kind = 'minimap'">Open the world map with B + Select</xsl:when>
                            <xsl:when test="@kind = 'canoe'">Cross rivers</xsl:when>
                            <xsl:when test="@kind = 'snowcraft'">Cross snowfields</xsl:when>
                            <xsl:when test="@interaction = 'show'">Show to <xsl:value-of select="@label" /></xsl:when>
                            <xsl:otherwise>Use on <xsl:value-of select="@label" /></xsl:otherwise>
                        </xsl:choose>
                        <xsl:if test="@map-id">, <a href="{$base}Maps/?map={@map-id}#tile-{@x}-{@y}"><xsl:value-of select="@map-name" /></a></xsl:if>
                    </li>
                </xsl:for-each>
            </ul>
        </xsl:if>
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
                                    <xsl:variable name="value" select="$row/@*[name() = current()/@field]" />
                                    <td>
                                        <xsl:choose>
                                            <xsl:when test="@format = 'elements' or @format = 'families'">
                                                <xsl:call-template name="mask-labels">
                                                    <xsl:with-param name="mask" select="$value" />
                                                    <xsl:with-param name="labels" select="exsl:node-set($enemy-elements)/elements/element[current()/@format = 'elements'] | exsl:node-set($monster-families)/families/family[current()/@format = 'families']" />
                                                </xsl:call-template>
                                            </xsl:when>
                                            <xsl:when test="@format = 'on-hit'"><xsl:call-template name="on-hit"><xsl:with-param name="row" select="$row" /></xsl:call-template></xsl:when>
                                            <xsl:when test="@format = 'bonus' and $row/@bonus-stat">
                                                <xsl:value-of select="$row/@bonus-stat" /> +<xsl:value-of select="$row/@bonus-amount" />
                                            </xsl:when>
                                            <xsl:when test="@format = 'cast'"><xsl:call-template name="battle-use"><xsl:with-param name="row" select="$row" /></xsl:call-template></xsl:when>
                                            <xsl:when test="@format = 'field-use'"><xsl:call-template name="field-use"><xsl:with-param name="row" select="$row" /></xsl:call-template></xsl:when>
                                            <xsl:when test="@format = 'quest-use'"><xsl:call-template name="quest-use"><xsl:with-param name="uses" select="$row/sf2:use" /></xsl:call-template></xsl:when>
                                            <xsl:when test="@format = 'effect'">
                                                <xsl:value-of select="translate($row/@effect-kind, '-', ' ')" />
                                                <br />
                                                <xsl:call-template name="effect-range">
                                                    <xsl:with-param name="minimum" select="$row/@effect-min" />
                                                    <xsl:with-param name="maximum" select="$row/@effect-max" />
                                                    <xsl:with-param name="unit" select="$row/@effect-unit" />
                                                    <xsl:with-param name="condition" select="$row/@effect-condition" />
                                                </xsl:call-template>
                                            </xsl:when>
                                            <xsl:when test="@format = 'sources'"><xsl:call-template name="item-sources"><xsl:with-param name="sources" select="$row/sf2:source" /></xsl:call-template></xsl:when>
                                            <xsl:when test="@format = 'text'"><xsl:value-of select="translate($value, '-', ' ')" /></xsl:when>
                                            <xsl:otherwise>
                                                <xsl:if test="number($value) = number($value)"><xsl:attribute name="class">ff-number</xsl:attribute></xsl:if>
                                                <xsl:value-of select="$value" />
                                            </xsl:otherwise>
                                        </xsl:choose>
                                    </td>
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
