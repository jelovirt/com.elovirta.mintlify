<?xml version="1.0" encoding="UTF-8" ?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                version="3.0"
                exclude-result-prefixes="xs">

  <xsl:import href="json-output.xsl"/>

  <!-- Site name, overrides map title -->
  <xsl:param name="mintlify.name" as="xs:string?"/>
  <!-- Site name if the map doesn't have a title -->
  <xsl:param name="default-name" as="xs:string?"/>
  <!-- URI of the navigation file, relative to docs.json -->
  <xsl:param name="navigation-file" as="xs:string" select="'navigation.json'"/>

  <xsl:variable name="site-name" as="xs:string"
                select="(($mintlify.name,
                          /*/*[contains-token(@class, 'topic/title')]//*[contains-token(@class, 'bookmap/mainbooktitle')],
                          /*/*[contains-token(@class, 'topic/title')],
                          /*/@title,
                          $default-name) ! normalize-space(.))[. ne ''][1]"/>

  <xsl:template match="/">
    <xsl:sequence select="map {
      '$schema': 'https://mintlify.com/docs.json',
      'theme': 'mint',
      'name': $site-name,
      'colors': map {
        'primary': '#16A34A'
      },
      'navigation': map {
        '$ref': concat('./', $navigation-file)
      }
    }"/>
  </xsl:template>

</xsl:stylesheet>
