<?xml version="1.0" encoding="UTF-8" ?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                version="3.0">

  <xsl:output method="json" indent="yes" use-character-maps="json"/>

  <!-- The JSON output method escapes solidus unless it's in a character map -->
  <xsl:character-map name="json">
    <xsl:output-character character="/" string="/"/>
  </xsl:character-map>

</xsl:stylesheet>
