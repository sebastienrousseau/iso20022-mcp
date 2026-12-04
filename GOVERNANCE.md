<!-- SPDX-FileCopyrightText: 2023-2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# iso20022-mcp Governance

This document describes how iso20022-mcp is run, how decisions are made,
and how to take on responsibility for it. It exists to make the project
legible and sustainable - and, candidly, to reduce its dependence on any
single person.

## Mission and scope

iso20022-mcp is the routing gateway of the ISO 20022 MCP suite: one
small set of meta-tools (`search`, `list_families`, `list_servers`,
`describe`, `validate`, `generate`, `parse`) that route a message type to
the family server that owns it - [`pain001-mcp`](https://github.com/sebastienrousseau/pain001-mcp),
[`pacs008-mcp`](https://github.com/sebastienrousseau/pacs008-mcp),
[`camt053-mcp`](https://github.com/sebastienrousseau/camt053-mcp),
[`acmt001-mcp`](https://github.com/sebastienrousseau/acmt001-mcp) - so an
agent installs one thing and discovers the whole suite. The gateway does
no message work of its own. Changes are weighed against that scope:
correctness, security, and clarity over feature breadth.

## Roles

| Role | Who | Can |
| :--- | :--- | :--- |
| **Maintainer** | Listed in [`MAINTAINERS.md`](MAINTAINERS.md) | Merge PRs, cut releases, triage, set direction |
| **Contributor** | Anyone with a merged PR | Propose changes, review, discuss |
| **User** | Everyone | File issues, ask questions, request features |

## Decision making

- **Day-to-day changes** (fixes, docs, tests, additive features within
  scope) proceed by **lazy consensus**: open a PR; if no maintainer
  objects and CI is green, a maintainer merges it.
- **Significant changes** (new public APIs, breaking changes, new
  dependencies, new families, new meta-tools/resources/prompts) need
  explicit approval from a maintainer in the PR, and should start as an
  issue or discussion. Decisions that shape the server are written down
  in [`docs/adr/`](docs/adr/index.md).
- **Disagreement** is resolved by discussion aiming for consensus; if
  none is reached, the lead maintainer decides and records the rationale.

Every change must pass the full quality gate (100% line+branch coverage,
mypy --strict, ruff, black, CodeQL, the suite conformance test) before
merge - enforced in CI, not by trust.

## Releases

Releases follow [`RELEASING.md`](RELEASING.md). iso20022-mcp carries its
own version number, incremented by 0.0.1 per release; the family servers
it routes to are optional extras with floors, not lockstep siblings. Only
maintainers publish to PyPI; release authority rests with the lead
maintainer and is expanding to a second maintainer as a standing goal.

## Becoming a maintainer

We actively want more maintainers - it is the single biggest thing that
would de-risk the project.

1. Contribute a few reviewed PRs in an area
   ([`ARCHITECTURE.md`](ARCHITECTURE.md) is the map; good first areas:
   catalogue entries in `registry.py`, framework adapters, examples).
2. Help triage issues and review others' PRs.
3. Open an issue (or email the lead maintainer) expressing interest.

A maintainer proposes you; with no objection from existing maintainers
within a week, you are added to `MAINTAINERS.md` for your area.

## Sustainability (bus factor)

iso20022-mcp today has **one** maintainer, which is a real risk for a
package used in banking. The mitigations in place:

- **The work is legible:** [`ARCHITECTURE.md`](ARCHITECTURE.md) maps the
  codebase, [`RELEASING.md`](RELEASING.md) documents the release process,
  and the tools ship with a runnable example.
- **Quality is enforced by CI,** not by one person's memory.
- **The goal is >= 2 maintainers** with independent release authority.

### Access continuity

If the lead maintainer becomes unavailable, the project must still be able
to triage issues, accept changes and publish a release. Two safeguards
deliver that; their state is recorded here and kept current.

| Safeguard | What it gives a successor | State |
| :--- | :--- | :--- |
| GitHub account successor for the repository owner | Admin access to the repository, its issues, settings and release workflow | Not yet designated |
| A second owner of `iso20022-mcp` on PyPI (or a PyPI organisation with two owners) | The right to manage the project and its trusted publisher | Not yet set up |

Releases need no personal secret: PyPI publishing is bound to
`release.yml` through OIDC trusted publishing, and signatures are keyless
(sigstore), so a successor with repository access can release without any
key handover. Signed tags use the releaser's own SSH key.

## Code of conduct & security

Participation is governed by
[`CODE-OF-CONDUCT.md`](CODE-OF-CONDUCT.md). Security issues follow the
private disclosure process in [`SECURITY.md`](SECURITY.md) - please do
not open public issues for vulnerabilities.
