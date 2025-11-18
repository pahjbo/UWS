<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet
        xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
        xmlns="http://www.w3.org/1999/xhtml"
        xmlns:h="http://www.w3.org/1999/xhtml"
        exclude-result-prefixes="h"
        version="1.0">

   <xsl:template match="h:body">
       <xsl:apply-templates select="h:div[@class='head']/h:h2[text()='Acknowledgements']"/>
       <xsl:apply-templates select="h:div[@class='head']/h:h2[text()='Acknowledgements']/following-sibling::*"/>
       <xsl:apply-templates select="h:div[@class='body']"/>
   </xsl:template>

    <xsl:template match="h:head"><!--drop --></xsl:template>
    <xsl:template match="h:div[processing-instruction('toc')]"><!--drop --></xsl:template>
    <xsl:template match="h:div[@id='titlehead']"><!--drop --></xsl:template>
    <xsl:template match="h:div[@id='toc']"><!--drop --></xsl:template>
    <xsl:template match="h:span[@class='secnum']"><!--drop --></xsl:template>
    <xsl:template match="h:div[@class='viewxml']"><!--drop --></xsl:template>
    <xsl:template match="@shape[. ='rect']"><!--drop --></xsl:template>
    <xsl:template match="@shape[. ='rect']"><!--drop --></xsl:template>
    <xsl:template match="h:span[@class='xref']/h:a/text()"><xsl:value-of select="parent::h:a/@href"/></xsl:template>
<!--    <xsl:template match="h:a[starts-with(@href,'#')]/text()">xref</xsl:template>-->
    <xsl:template match="h:h2[count(ancestor::h:div[@class='section']) =1]"><h1><xsl:apply-templates select="node()"/></h1></xsl:template>
    <xsl:template match="h:h3[count(ancestor::h:div[@class='section']) =2]"><h2><xsl:apply-templates select="node()"/></h2></xsl:template>
    <xsl:template match="h:h4[count(ancestor::h:div[@class='section']) =3]"><h3><xsl:apply-templates select="node()"/></h3></xsl:template>
    <xsl:template match="h:div[@class='body']"><xsl:apply-templates select="node()"/></xsl:template>
    <xsl:template match="h:div[@class='section']"><xsl:apply-templates select="node()"/></xsl:template>
    <xsl:template match="h:div[@class='head']"><xsl:apply-templates select="node()"/></xsl:template>
    <xsl:template match="h:div[@class='section-nonum']"><xsl:apply-templates select="node()"/></xsl:template>
    <xsl:template match="h:div[@class='appendices']"><xsl:apply-templates select="node()"/></xsl:template>






    <xsl:template match="@*|node()">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
        </xsl:copy>
    </xsl:template>
</xsl:stylesheet>
