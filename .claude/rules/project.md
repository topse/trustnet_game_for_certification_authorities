# Project-specific rules

- `packages/shared` and `packages/client` are delivered to every browser. Catalog, checking logic, expected verdicts and solutions stay in `packages/server` (Architektur.md §8).
- The client loads nothing from the internet: build with `--no-web-resources-cdn`, bundle every font.
- Clock and randomness are passed in, never called directly.
- Terms come from GLOSSARY.md; add new ones there first.
- docs/konzept/archiv/ is a rejected draft; never use it as a source.
