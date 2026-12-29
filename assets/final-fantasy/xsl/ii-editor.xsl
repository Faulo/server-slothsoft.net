<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://www.w3.org/1999/xhtml"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:sf2="http://schema.slothsoft.net/final-fantasy/ii" exclude-result-prefixes="sf2">
    <xsl:template match="sf2:editor">
        <xsl:variable name="items" select="$catalog/sf2:weapons/sf2:weapon[@kind != 'unarmed'] | $catalog/sf2:armor/* | $catalog/sf2:items/sf2:item | $catalog/sf2:spells/sf2:spell" />
        <xsl:variable name="action" select="concat($base, 'Editor/?user=', @user, '&amp;slot=', @slot)" />
        <fieldset class="ff-panel ff-ui" data-ff-version="{$edition}" style="--ff-scale: 2">
            <legend>Battery Save</legend>
            <xsl:for-each select="sf2:error">
                <p role="alert"><xsl:value-of select="." /></p>
            </xsl:for-each>
            <xsl:if test="@user">
                <form action="{$action}" method="post" enctype="multipart/form-data">
                    <label for="ff2-upload">NES battery save</label>
                    <input type="file" id="ff2-upload" name="ff-save" accept=".sav" required="required" />
                    <button type="submit" name="ff-action" value="upload">Upload</button>
                </form>
            </xsl:if>
            <xsl:if test="@slot">
                <form method="get" action="{$base}Editor/">
                    <input type="hidden" name="user" value="{@user}" />
                    <label for="ff2-save-slot">Save slot</label>
                    <select id="ff2-save-slot" name="slot">
                        <xsl:for-each select="sf2:slot">
                            <option value="{@id}">
                                <xsl:if test="@id = ../@slot"><xsl:attribute name="selected">selected</xsl:attribute></xsl:if>
                                <xsl:value-of select="@id" />
                                <xsl:if test="@leader">. <xsl:value-of select="@leader" /></xsl:if>
                            </option>
                        </xsl:for-each>
                    </select>
                    <button type="submit">Show slot</button>
                </form>
                <form method="post" action="{$action}">
                    <input type="hidden" name="ff-slot" value="{@slot}" />
                    <label>Gil <input type="number" min="0" max="9999999" name="edit[gil]" value="{@gil}" required="required" /></label>
                    <xsl:for-each select="sf2:character[@active = '1']">
                        <xsl:variable name="prefix" select="concat('edit[characters][', @index, ']')" />
                        <details>
                            <summary>
                                <xsl:choose>
                                    <xsl:when test="@name != ''"><xsl:value-of select="@name" /></xsl:when>
                                    <xsl:otherwise>Party member <xsl:value-of select="@index + 1" /></xsl:otherwise>
                                </xsl:choose>
                            </summary>
                            <h2>Stats</h2>
                            <div class="ff-ii-edit-fields">
                                <xsl:for-each select="sf2:stats/@*">
                                    <label><xsl:value-of select="translate(local-name(), '-', ' ')" />
                                        <input type="number" min="0" name="{$prefix}[stats][{local-name()}]" value="{.}" required="required" />
                                    </label>
                                </xsl:for-each>
                            </div>
                            <h2>Equipment</h2>
                            <div class="ff-ii-edit-fields">
                                <xsl:for-each select="sf2:equipment">
                                    <xsl:variable name="slot" select="@slot" />
                                    <label><xsl:value-of select="translate($slot, '-', ' ')" />
                                        <xsl:call-template name="ii-editor-select">
                                            <xsl:with-param name="name" select="concat($prefix, '[equipment][', $slot, ']')" />
                                            <xsl:with-param name="id" select="@id" />
                                            <xsl:with-param name="options" select="$items[self::sf2:piece[@kind = $slot] or ((self::sf2:weapon or self::sf2:shield) and contains($slot, '-hand')) or ((self::sf2:item or self::sf2:spell) and starts-with($slot, 'item-'))]" />
                                        </xsl:call-template>
                                    </label>
                                </xsl:for-each>
                            </div>
                            <h2>Skills</h2>
                            <div class="ff-scroll">
                                <table>
                                    <thead><tr><th scope="col">Skill</th><th scope="col">Level</th><th scope="col">Experience</th></tr></thead>
                                    <tbody>
                                        <xsl:for-each select="sf2:skill">
                                            <tr>
                                                <th scope="row"><xsl:value-of select="translate(@name, '-', ' ')" /></th>
                                                <xsl:call-template name="ii-editor-growth">
                                                    <xsl:with-param name="name" select="concat($prefix, '[skills][', @name, ']')" />
                                                </xsl:call-template>
                                            </tr>
                                        </xsl:for-each>
                                    </tbody>
                                </table>
                            </div>
                            <h2>Spells</h2>
                            <div class="ff-scroll">
                                <table>
                                    <thead><tr><th scope="col">Spell</th><th scope="col">Level</th><th scope="col">Experience</th></tr></thead>
                                    <tbody>
                                        <xsl:for-each select="sf2:spell-slot">
                                            <xsl:variable name="name" select="concat($prefix, '[spells][', @index, ']')" />
                                            <tr>
                                                <td>
                                                    <xsl:call-template name="ii-editor-select">
                                                        <xsl:with-param name="name" select="concat($name, '[id]')" />
                                                        <xsl:with-param name="label" select="concat('Spell slot ', @index + 1)" />
                                                        <xsl:with-param name="id" select="@id" />
                                                        <xsl:with-param name="learned" select="true()" />
                                                        <xsl:with-param name="options" select="$catalog/sf2:spells/sf2:spell" />
                                                    </xsl:call-template>
                                                </td>
                                                <xsl:call-template name="ii-editor-growth"><xsl:with-param name="name" select="$name" /></xsl:call-template>
                                            </tr>
                                        </xsl:for-each>
                                    </tbody>
                                </table>
                            </div>
                        </details>
                    </xsl:for-each>
                    <details>
                        <summary>Inventory</summary>
                        <div class="ff-ii-edit-fields">
                            <xsl:for-each select="sf2:inventory/sf2:slot">
                                <label><xsl:value-of select="@index + 1" />
                                    <xsl:call-template name="ii-editor-select">
                                        <xsl:with-param name="name" select="concat('edit[inventory][', @index, ']')" />
                                        <xsl:with-param name="id" select="@id" />
                                        <xsl:with-param name="options" select="$items" />
                                    </xsl:call-template>
                                </label>
                            </xsl:for-each>
                        </div>
                    </details>
                    <p>
                        <button type="submit" name="ff-action" value="preview">Preview</button>
                        <button type="submit" name="ff-action" value="save">Save</button>
                        <button type="submit" name="ff-action" value="download">Download</button>
                    </p>
                </form>
            </xsl:if>
        </fieldset>
    </xsl:template>

    <xsl:template name="ii-editor-select">
        <xsl:param name="name" />
        <xsl:param name="label" select="''" />
        <xsl:param name="id" />
        <xsl:param name="learned" select="false()" />
        <xsl:param name="options" />
        <select name="{$name}">
            <xsl:if test="$label != ''"><xsl:attribute name="aria-label"><xsl:value-of select="$label" /></xsl:attribute></xsl:if>
            <option value="0">
                <xsl:if test="$id = 0"><xsl:attribute name="selected">selected</xsl:attribute></xsl:if>
                Empty
            </option>
            <xsl:if test="$id != 0 and not($options[(@id = $id and (not(self::sf2:spell) or $learned)) or (@tome-id = $id and not($learned))])">
                <option value="{$id}" selected="selected">Item <xsl:value-of select="$id" /></option>
            </xsl:if>
            <xsl:for-each select="$options">
                <xsl:variable name="tome" select="self::sf2:spell and not($learned)" />
                <xsl:variable name="value" select="@id[not($tome)] | @tome-id[$tome]" />
                <option value="{$value}">
                    <xsl:if test="$id = $value"><xsl:attribute name="selected">selected</xsl:attribute></xsl:if>
                    <xsl:value-of select="@name[not($tome)] | @tome-name[$tome]" />
                </option>
            </xsl:for-each>
        </select>
    </xsl:template>

    <xsl:template name="ii-editor-growth">
        <xsl:param name="name" />
        <td><input type="number" min="1" name="{$name}[level]" value="{@level}" aria-label="Level" required="required" /></td>
        <td><input type="number" min="0" name="{$name}[experience]" value="{@experience}" aria-label="Experience" required="required" /></td>
    </xsl:template>
</xsl:stylesheet>
