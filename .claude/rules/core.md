---
template: rules/core
template-version: cb26e10c8f6f
---

# Project Rules

Copied from the project-rules template. Project-specific rules go into `project.md` next to this file; where the project deviates from a rule in a template module, change or delete it there, never leave both. Do not read the template unless the user asks to sync the project rules.

## Working style

- Ask when something is unclear or contradictory instead of guessing. When proceeding on an assumption, state it.
- Do what was asked. Propose unrequested features, refactorings or dependencies; don't implement them without agreement.
- Git only when the user asks for it; read-only commands (status, diff, log) are fine. Invoking a skill whose steps include git (e.g. `implement`, `implement-spec`) counts as asking for those steps. Commit messages say what changed and why — git history is where the project's history lives.

## Where information lives

Each piece of information has exactly one home; other places link to it instead of repeating it.

| File | Content |
|---|---|
| README.md | Everything for humans; until the first playable version also the work order with milestones |
| GLOSSARY.md | Binding terms and their names in code |
| docs/konzept/spiel/ | What the game must do: game design, rules, catalog, screens incl. interaction design |
| docs/konzept/technik/Architektur.md | Architecture and technology choices |
| docs/adr/ | Later decisions that are hard to reverse, surprising and the result of a real trade-off |
| GitHub Issues | Specs and tickets for work in progress; not a home for lasting facts |
| CHANGELOG.md | One headline per notable change, grouped by version; no details |
| Code comments | Implementation details: why the code is the way it is, non-obvious constraints |
| CLAUDE.md | Only what an agent needs beyond the above |

- Describe the current state, not how it came about. Keep a past fact only if it prevents a real mistake, and record it as a decision in the document it concerns (e.g. a rejected approach that would otherwise be proposed again).
- A change is done when README, docs, CHANGELOG and comments match the new state, including screenshots.
- Keep CLAUDE.md short; it is loaded in every session.

## README structure

Applies once the first playable version exists; until then README.md stays the work order.

1. Project name and pitch: what it does and for whom. Subsections: description, license (link to LICENSE.md), screenshots (GUI) or usage example (non-GUI), quickstart.
2. User manual: what users need beyond the quickstart, scope agreed with the developer. The software should explain itself; describe what isn't obvious, with screenshots only where they help.
3. Developer guide: prerequisites, build, run, test, project structure, links to docs/.

## Conventions

- English for code, identifiers, comments, commit messages and `.claude/`. German for README.md, GLOSSARY.md, CHANGELOG.md, docs/konzept/ and all texts shown to players.
- Markdown: never hard-wrap prose; one paragraph per line. Line breaks only where Markdown syntax requires them.
- Images in docs/images/. LICENSE.md holds the license the developer chose.

## Architecture

- Domain logic is independent of delivery (GUI, CLI, HTTP API) and infrastructure (database, files, network). Dependencies point inward; where something really varies (e.g. clock, randomness, storage in tests), the outer layer implements an interface the domain defines. No interface for a single implementation.
- Packages, layers and folders follow docs/konzept/technik/Architektur.md §4.
- No duplicated logic: look for existing code before writing new helpers.
- Simplest design that meets the requirements: no speculative abstractions, options or extension points.

## Code

- Small units with one responsibility; names that make "what" comments unnecessary.
- Comments explain why, never what. No commented-out code. No change notes ("now uses X", "fixed …").
- Handle errors explicitly or let them propagate; never swallow them. Validate external input at the boundary.
- Wait for events (callbacks, futures, streams, state changes), not for elapsed time: no sleeps, fixed delays or polling to let something finish. Use time only where it is the behavior itself (timeouts, debounce, scheduling, the specified polling fallback of the live channel).
- No secrets in code or repository.
- Don't reformat or refactor unrelated code in the same change.

## Tests and verification

- Domain logic has tests, written test-first at seams agreed with the developer (skill `tdd`). Tests check behavior, not implementation details, with deterministic data (fixed ids, dates, seeds).
- Tests wait for the event or state they expect, never for a fixed time. Where time itself is under test (e.g. a timeout), use a fake clock.
- Never weaken or delete a test to make it pass; fix the code or ask.
- Before reporting work as done: formatter applied, analyzer clean, tests pass. State plainly what could not be verified.

## Agents

Always pass the model explicitly when starting a subagent, also inside skills that start their own.

| Work | Model | Agent |
|---|---|---|
| Decisions, planning, architecture | opus | main session, because subagents can't ask the developer |
| Investigation (root cause, options, impact) | opus | `analyst` |
| Implementation of an agreed work package | sonnet | `implementer`, also for the implementer subagents of `implement-spec` |
| Review of PKI core, scoring, secrecy, architecture | opus | review subagents of `code-review` |
| Review of anything simpler (formalities, texts, small UI changes) | sonnet | review subagents of `code-review` |

- A work package names goal, affected files, relevant document sections, agreed seams and acceptance criteria.
- Review delegated results against the plan before reporting them as done.
- Handle deviations an `implementer` reports at once: keep an improvement, fix a degradation; if unclear, assess it yourself or ask the developer.

### Saving tokens

- Delegate only when it pays off: every subagent starts cold. Small changes and short lookups directly; no parallel subagents for work that is quick in sequence.
- Pass pointers (file and section, ticket), not copied content. Read the needed section, not the whole document.
- Subagents report results only: a few lines, no logs or code listings.
- Limit command output to what is needed (failures, summaries). Don't re-read what is already known.
- Saving never means skipping agreed tests or reviews.
