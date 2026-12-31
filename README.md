# DITA-OT Mintlify plug-in

DITA-OT plug-in to generate [Mintlify][mintlify] compatible MDX output. Requires a version of [org.lwdita](https://github.com/jelovirt/org.lwdita) that is newer than 6.0.0.

## Site configuration

The plug-in writes the map hierarchy to `navigation.json` each time you build the output. It also creates a `docs.json`
file that refers to the navigation, but only if the output directory doesn't have one. You can customize `docs.json`
and keep your changes when you build again. If you already have a `docs.json` file, refer to the navigation from it:

```json
{
  "navigation": { "$ref": "./navigation.json" }
}
```

## Parameters

| Parameter             | Description                                                                              |
|-----------------------|------------------------------------------------------------------------------------------|
| `mintlify.name`       | Site name in a new `docs.json`. The default value is the title of the root map.          |
| `mintlify.navigation` | Navigation element for top-level topics: `pages` (default), `groups`, or `tabs`.         |

[mintlify]: https://www.mintlify.com/
