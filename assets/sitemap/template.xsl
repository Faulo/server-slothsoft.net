<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns="http://schema.slothsoft.net/farah/sitemap" xmlns:sfs="http://schema.slothsoft.net/farah/sitemap"
                xmlns:sfd="http://schema.slothsoft.net/farah/dictionary" xmlns:sfm="http://schema.slothsoft.net/farah/module" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <xsl:template match="/*">
        <domain name="slothsoft.net" vendor="slothsoft" module="slothsoft.net" ref="home" status-active="" status-public="" sfd:languages="de-de en-us" version="1.1">

            <page name="AboutUs" ref="about-us" title="About us" status-active="" status-public="" />
            <page name="Shoutboxes" ref="chat-list" title="Shoutboxes" status-active="" status-public="" />
            <xsl:apply-templates select="*[@name='minecraft']" />
            <xsl:apply-templates select="*[@name='tales']" />
            <xsl:apply-templates select="*[@name='fire-emblem']" />
            <page name="FinalFantasy" ref="/pages/final-fantasy/home" title="Final Fantasy" status-active="" status-public="">
                <page name="I" redirect="SaveEditor" title="Final Fantasy I" status-active="" status-public="">
                    <page name="SaveEditor" ref="/pages/final-fantasy/editor" title="Save Editor" status-active="" status-public="" />
                    <page name="Weapons" ref="/pages/final-fantasy/weapons" title="Weapons" status-active="" status-public="" />
                    <page name="Armor" ref="/pages/final-fantasy/armor" title="Armor" status-active="" status-public="" />
                    <page name="Spells" ref="/pages/final-fantasy/spells" title="Spells" status-active="" status-public="" />
                    <page name="Abilities" ref="/pages/final-fantasy/abilities" title="Abilities" status-active="" status-public="" />
                    <page name="Enemies" ref="/pages/final-fantasy/enemies" title="Enemies" status-active="" status-public="" />
                    <xsl:apply-templates select="*[@name='ff-maps']/maps/*" mode="ff-maps" />
                </page>
            </page>
            <xsl:apply-templates select="*[@name='dragon-age']" />
            <xsl:apply-templates select="*[@name='amber']" />
            <xsl:apply-templates select="*[@name='vocab']" />
            <page name="VideoChatThing" ref="/vct/html/vct/home" title="VideoChatThing" status-active="">
                <page name="Room" ref="/vct/html/vct/room" title="Room" status-active="" />
            </page>
            <page name="WhatTheHell" title="What The Hell" ref="/pages/whatthehell/home" status-active="">
                <page name="Game" title="Game" ref="/whatthehell/game" status-active="" status-public="" />
            </page>
            <page name="HeartbeatForAll" title="Heartbeat For All" ref="pages/heartbeat-for-all" status-active="">
                <page name="Game" title="Game" ref="static/heartbeat-for-all/unity" status-active="" status-public="" />
            </page>
            <page name="BluePrince" title="Blue Prince" ref="pages/blue-prince/words" status-active="" status-public="">
                <page name="NumericCore" title="Numeric Core" ref="pages/blue-prince/numeric-core" status-active="" />
            </page>
            <page name="UnicodeMapper" title="Unicode Text Converter" ref="unicode-mapper" status-active="" status-public="" />
            <page name="Imprint" title="Impressum" ref="imprint" status-active="" status-public="" />
            <page name="HistorischerSpieleabend" title="HistorischerSpieleabend" redirect="http://historischer-spieleabend.slothsoft.net/" status-active="" />

            <page name="sitemap" ref="//slothsoft@farah/sitemap-generator" status-active="" />
            <file name="favicon.ico" ref="/static/favicon" status-active="" />
        </domain>
    </xsl:template>

    <xsl:template match="sfs:sitemap">
        <xsl:copy-of select="*" />
    </xsl:template>
    <xsl:template match="group | location" mode="ff-maps">
        <page name="{@slug}" title="{@title}" ref="/pages/final-fantasy/maps" status-active="" status-public="">
            <xsl:apply-templates select="location" mode="ff-maps" />
        </page>
    </xsl:template>
</xsl:stylesheet>
