# Project-specific rules

- `packages/shared` and `packages/client` are delivered to every browser. Catalog, checking logic, expected verdicts and solutions stay in `packages/server` (Architektur.md §8).
- The client loads nothing from the internet: build with `--no-web-resources-cdn`, bundle every font.
- Clock and randomness are passed in, never called directly.
- Terms come from GLOSSARY.md; add new ones there first.
- docs/konzept/archiv/ is a rejected draft; never use it as a source.
- When something that affects the game or the lessons is unclear and the documents don't settle it, tell the developer that a grilling session (skill `grilling`) is due instead of guessing. What the documents already decide is not up for grilling (Game_Design.md §15). Settle small things in the spirit of the game design and record them in the document they concern.
- Use an existing, maintained package before writing something yourself; own code only where no suitable package exists (e.g. the certificate module, Architektur.md §7.2). TrustNet is planned to be released under the MIT license, so every package, font and asset needs a compatible license (MIT, BSD, Apache 2.0, OFL for fonts; no GPL/AGPL). Check license and maintenance on pub.dev before adding: not discontinued, a release within roughly the last two years, compatible with the current SDK. Prefer what the Dart or Flutter SDK already offers over an unmaintained package.
- Independent work packages may run in parallel agents, each with its own files. Never let two agents run tests at the same time: name in each work package who may run tests; the others only write theirs. Afterwards the main session merges the results and runs the tests for all of them together.
- docs/konzept/ is the specification: checklist, scoring cases and every catalog entry read as tables, each row is a test case (Architektur.md §9). Ideas in Game_Design.md §14 are postponed: don't build them, don't block them.
- Texts for players come verbatim from Katalog.md and Bildschirme.md; improve them there first, not only in the code.
- The developer is a teacher, not a full-time developer: report briefly and without jargon what works in the browser now, what to try and what could not be verified.
