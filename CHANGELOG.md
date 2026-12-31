<!-- SPDX-FileCopyrightText: 2023-2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.0.19] - 2026-12-06

### Added

- A manual page, `iso20022-mcp(1)`. `make man` builds it from the argument
  parser with `argparse-manpage`; what the parser cannot say (exit status,
  examples, where to report a bug) stands in `man/iso20022-mcp.include`.
  `make install-man` and `make uninstall-man` take `PREFIX` and `DESTDIR`.
  A test compares the page with `--help` both ways, and CI fails when the
  page is missing or `man` warns about it. The wheel does not carry the
  page: poetry-core cannot put files under `share/man`.

### Changed

- The shared suite conformance file is split by theme into
  `tests/test_suite_conformance.py` (versioning, the coverage gate, the
  Python floor) and `tests/test_suite_conformance_tooling.py` (shipped
  files, toolchain, CI), each within the 500-line file ceiling and each
  with its own canonical stamp. Every assertion is unchanged;
  `_dev_spec` is split into helpers to bring it under the complexity
  ceilings, and a new check fails if either file goes missing.
- `tests/test_suite_conformance.py` and
  `tests/test_suite_conformance_tooling.py` take the current canonical
  copies from code-portfolio-compliance (`suite_conformance/`, rolled
  out with `tools/suite_rollout.py`): their docstrings and the
  self-check's failure message now say where to change them. No
  assertion changes. `CONTRIBUTING.md` now say the same, and no longer
  describe one file from one canonical set.

### Security

- `opentelemetry-api` (transitive, via `mcp`) is floored at 1.45.2 in
  `pyproject.toml` and the CI requirement sets, so no release affected
  by GHSA-mf5v-w3w3-f6cg can resolve.
- The release SBOMs (CycloneDX and the pip-licenses manifest) describe
  the locked runtime environment. The SBOM tools are installed outside
  Poetry's venv, so `poetry run` pointed them at their own interpreter
  and the SBOM listed the tooling, not the runtime set; both now take
  the venv's interpreter explicitly.
- The release SBOM job refuses a missing or stale `poetry.lock` before
  installing the runtime set.
- The MCP Inspector conformance job pins `@modelcontextprotocol/inspector`
  to 2.10.1, so a new npm publish cannot change what CI runs.
- `docutils` 0.23.2, `filelock` 4.7.0, `urllib3` 2.8.1 and `virtualenv`
  21.19.0 in the build tools, `opentelemetry-api` 1.46.2, `mypy` 2.5.0 and
  `ruff` 0.17.8.

## [0.0.18] - 2026-10-25

### Added

- `--ssl-certfile` and `--ssl-keyfile` serve the streamable HTTP and SSE
  transports over HTTPS, on mcp 1.x and 2.x. The SDK's `run()` takes no TLS
  options, so the server builds the SDK's ASGI app and runs it under uvicorn.
  On a loopback bind, DNS-rebinding protection admits `https://` origins as
  well as `http://`. Without the flags nothing changes.
- `docs/COMPARISON.md`: tool count and catalogue size of the gateway
  against the four family servers, measured with `list_tools`.
  `docs/BENCHMARKS.md`: routing and cold-import results from
  `benches/bench_gateway.py`. `docs/POLICIES.md`: toolchain policy.
- A complexity gate in CI (`scripts/check_complexity.py` with radon, and
  `complexipy`): per function, cyclomatic at most 10, cognitive at most 15,
  Halstead difficulty at most 30, at most 60 lines; at most 500 lines per
  file. The baseline of accepted offenders is empty.
- `scripts/verify_versions.py` checks `CITATION.cff` as well.

### Changed

- The family floors move to the releases this gateway ships with, in
  lockstep: `pain001-mcp >=0.0.74`, `pacs008-mcp >=0.0.15`,
  `camt053-mcp >=0.0.23` and `acmt001-mcp >=0.0.13` (were 0.0.62, 0.0.9,
  0.0.17 and 0.0.8), in the extras, the Poetry dependencies and
  `requirements/fuzz.in`. `tests/test_extras_resolve.py` asked whether each
  constraint admits the xmlschema-4 release itself, so any floor above it
  failed; it now requires the floor to sit at or above that release and to
  resolve, and still fails on a lower floor or an upper cap.
- `benches/bench_gateway.py` splits `render` (cyclomatic 12, cognitive 16)
  into helpers, with byte-identical output, and `scripts/verify_versions.py`
  splits `main` (cyclomatic 17), so every function is within the limits.
- The README follows `README-TEMPLATE.md` in full: logo, centred title,
  pitch, the template's section order, and the sections it requires
  (requirements, capabilities, comparison, benchmarks, when not to use,
  security, documentation, stability guarantees). Existing content moved
  into those sections; the suite table uses the template's three columns,
  with each server's tool count folded into its purpose.
- The logo is "Computer connected" by glyph.faisalovers from Noun
  Project (CC BY 3.0), credited in the README and `LICENSES/CC-BY-3.0.txt`.

### Fixed

- `CITATION.cff` still named 0.0.12; nothing checked it.
- README badge row follows `README-TEMPLATE.md`: every badge is 28 px high
  in the same style, in the template's order (build, registry, docs,
  scorecard, licence, Python floor), followed by Best Practices and Glama.
  The build badge used a legacy URL that returned 404. The Best Practices
  badge now uses the matching shields.io style, and the Python badge links
  to the new `docs/POLICIES.md`.

### Security

- `certifi` is floored at 2026.10.19 (PYSEC-2026-4320) beside
  `cryptography`; `poetry.lock` and `requirements/fuzz.txt` held
  2026.10.18.
- The release toolchain (`requirements/build.txt`) floors `filelock` at
  4.2.1 (GHSA-9vhv-jxww-xfm5, GHSA-567q-5qvw-pf92, GHSA-v4x8-3wr5-3wq8)
  and `certifi` at 2026.10.19 (PYSEC-2026-4320); it pinned filelock
  4.0.10 and certifi 2026.7.22. filelock 4.2.1 needs Python 3.11, so the
  file is compiled for 3.12, the Python of the publish and SBOM jobs.
- The same tree floors `virtualenv` at 21.14.13 (GHSA-cx6f-vjhg-g3cc: from
  21.14.9, the bash activator leaves `--prompt` unescaped in `PS1`); it
  pinned 21.14.11.

## [0.0.17] - 2026-10-20

### Changed

- Package metadata, the console script and the extras move from
  `[tool.poetry]` to the PEP 621 `[project]` table, so `poetry check`
  reports no deprecations (#73). Runtime dependencies stay in
  `[tool.poetry.dependencies]`, which the vendored conformance test reads;
  `tests/test_extras_resolve.py` fails if an extra drifts from them. The
  wheel now declares `License-Expression: Apache-2.0 OR MIT` and no longer
  carries the `License :: Other/Proprietary License` classifier.
- `CONTRIBUTING.md` lists the small tasks for newcomers.

## [0.0.16] - 2026-10-19

### Added

- `docs/assurance-case.md`: threat model, trust boundaries, design
  principles and the common weaknesses countered, with evidence.
- `docs/security-review.md`: the 2026-10-19 review, its method and
  findings.
- `SECURITY.md`: how a report is handled (acknowledge within 7 days, fix
  medium and above within 60), how to verify a release (`gh attestation
  verify`, `cosign verify-blob`), and what users can and cannot expect.
- `CONTRIBUTING.md`: coding standards, a mandatory test policy and code
  review standards.
- `GOVERNANCE.md`: access continuity, with the state of each safeguard.
- `REUSE.toml` and a `reuse lint` CI step; OpenSSF Best Practices badge in
  the README.

### Changed

- Every file carries SPDX copyright and licence lines for
  `Apache-2.0 OR MIT`. Python files previously carried Apache-2.0 header
  text only, which did not match the declared dual licence.
  `DCO.txt` is attributed to the Linux Foundation.
- `SECURITY.md` lists the supported version (it still said 0.0.11) and
  points to private vulnerability reporting, now enabled.
- README: the Python badge linked to a missing `docs/POLICIES.md`.

## [0.0.15] - 2026-10-19

### Added

- `fuzz/fuzz_tools.py`: coverage-guided Atheris fuzzing of `search`,
  `describe`, `validate`, `generate` and `parse` with every backing family
  installed; each must answer with a dict and never raise. Runs for two
  minutes on every change and 30 minutes weekly (`.github/workflows/fuzz.yml`),
  from the hash-pinned `requirements/fuzz.txt`. OpenSSF Scorecard does not
  count the Hypothesis tests as fuzzing; it does count Atheris.

### Changed

- The lint and MCP Inspector jobs install the package with
  `pip install --no-deps -e .`; Scorecard still flagged the non-editable
  `pip install --no-deps .` as unpinned.
- `release.yml` titles a new GitHub release `iso20022-mcp <version>`, without
  the leading `v`.
- CI lints `fuzz/` with ruff and black.

## [0.0.14] - 2026-10-19

### Fixed

- Tool descriptions no longer set rules for sibling tools. "Do not use ...;
  use 'parse' instead" and "before calling 'validate'" read to a model as
  instructions about another tool, which passmcp fails as
  `catalog.text.shadowing`; each description now says what its own tool is
  not for and names the sibling without an imperative.
- The `generate` tool definition fits the 500-token per-tool budget
  (`catalog.budget.tokens`); its description drops the coverage text it
  repeated.

### Security

- `mcp` is constrained to `>=1.30.0,!=2.0.*,!=2.1.*,<3`, so no release
  affected by GHSA-84m7-p3x7-pcfv (unbounded StreamableHTTP session
  accumulation) can resolve; an install on one must move to 1.30.0+ or
  2.2.0+.

### Changed

- Lock refreshed with every open Dependabot update: `mcp` 2.3.0,
  `cryptography` 50.0.2, `langchain-core` 1.6.12, `black` 26.10.1, `ruff`
  0.17.1, `mypy` 2.4.0, `tomli` 2.5.0, the family servers, and `virtualenv`
  21.14.11 in `requirements/build.txt`. GitHub Actions bumped as a group.
- CI installs come from the hash-pinned `requirements/ci.txt` and install
  the package with `--no-deps`, so every `pip install` in a workflow is
  pinned (OpenSSF Scorecard Pinned-Dependencies).
- `AGENTS.md`: every open Dependabot PR, alert and issue is fixed, merged
  and closed, not left open.

### Added

- `tests/test_catalog_text.py`: gates the catalogue against the same
  shadowing cues and per-tool token budget passmcp applies.
- `tests/test_fuzz.py`: Hypothesis property tests that every meta-tool
  answers arbitrary input with a dict and never raises.

## [0.0.13] - 2026-10-04

### Changed

- Update release version to v0.0.13 across all manifests.
- Update locked dependencies to resolve transitive vulnerabilities.

## [0.0.12] - 2026-10-03

### Added

- Multi-transport support: `--transport streamable-http` and `--transport sse`,
  with `--host` and `--port`. Streamable HTTP serves both current protocol
  revisions (2026-07-28 stateless with `server/discover`, and 2025-11-25 with
  the `initialize` handshake) on one endpoint and streams responses as
  server-sent events; `sse` serves the older HTTP+SSE transport. stdio
  stays the default and is unchanged. `--version` prints the version.
- Dual licensing: Apache-2.0 OR MIT, with canonical `LICENSE-APACHE`,
  `LICENSE-MIT`, and `LICENSES/` directory.
- `AGENTS.md` defining repository invariants, SemVer rules, and verification gates.
- `Makefile` providing standard developer targets (`test`, `lint`, `format`,
  `type-check`, `security`, `check`).
- Enhanced TDQS (Tool Definition Quality Score) tool metadata with explicit
  purpose, usage guidelines, behavioral transparency, and parameter semantics.

### Changed

- Replaced ambiguous `LICENSE` stub with standard license files to resolve
  license detection across package registries and Glama.
- Upgraded MCP SDK compatibility shim so it runs on both supported majors of
  the `mcp` SDK: 2.x (`MCPServer`, the 2026-07-28 stateless revision with
  `server/discover`) and 1.x (`FastMCP`).
- Bumped version to 0.0.12 across all manifests (`pyproject.toml`, `glama.json`,
  `server.json`, `CITATION.cff`).

## [0.0.11] - 2026-08-29

Adds the scheduled release-consistency check this repository was
missing, and refreshes the shared conformance gate.

### Added

- `scripts/check_suite_consistency.py` and a scheduled **Release
  Consistency** workflow compare this tree against what is actually
  published on PyPI. A version bumped in the tree and never released
  breaks nothing — the tree is consistent, the tests pass, the changelog
  is written — and only the index disagrees. That has happened three
  times in this suite, each time stranding a security floor that reached
  nobody.
- The check distinguishes the two directions: a tree ahead of the index
  is the expected transient between merging a bump and pushing its tag,
  while a tree *behind* it means a release was cut from somewhere other
  than this branch.

### Changed

- Refreshed `tests/test_suite_conformance.py` to the current canonical
  copy. This repository was carrying a 24-invariant version; the
  twenty-fifth is the one that requires the check added above, so it had
  been conformant only against an older bar.

## [0.0.10] - 2026-08-29

### Fixed

- **`poetry install` no longer fails on Python 3.14.** The optional
  `crewai` extra caps Python at `<3.14` and carried no marker of its own,
  while this project allows `<4.0`. On a 3.14 interpreter the resolver
  therefore refused to solve at all — even though `crewai` is optional and
  nothing in the package imports it.

  That broke the **SBOM job** in the release workflow, which runs
  `poetry install --only main`. The 0.0.9 release published to PyPI
  successfully and the SBOM step failed beside it, which is the confusing
  combination this fixes: a green package and a red workflow.

  The fault was pre-existing rather than introduced by 0.0.9 — it
  reproduces on the previous commit — but it surfaced when 0.0.9's release
  ran on a 3.14 runner.

## [0.0.9] - 2026-08-29

Brings this repository onto the suite conformance gate. It had no
`CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `docs/` or `benches/`.

### Added

- **`benches/bench_gateway.py`**, which answers the only question a gateway
  has to: how much does the indirection add?

  **Routing is free.** The dearest step is about **11 µs** — negligible
  beside a family server parsing XML or compiling a schema. The gateway
  costs nothing to have.

  **The first call into a family is not.** Family servers are imported
  lazily, so the first request for each pays roughly **550–630 ms**, and
  about **2.3 s** to load all four. Thereafter it is ~6 µs.

  That is a deployment decision. A long-lived server pays each import once
  and can ignore it; a short-lived worker handling one message pays for
  whichever family it touches, every time, and should preload rather than
  discover families one request at a time.

  Measured in fresh interpreters — timing it in-process reports a warm
  cache and misses the point.

- **`docs/index.md`**, including a table of what each family actually
  offers. **Capabilities are not uniform**: `camt.053` declares no
  generator, `pain.001` and `acmt.001` no parse. A caller assuming
  uniformity meets an exception, which is the right way round but deserves
  writing down.

- **`SECURITY.md`**, recording that this package's posture is mostly its
  dependencies' posture, and the one property that keeps `resolve()` safe:
  the module and function names come from the registry table, never from
  the caller.

- **`CONTRIBUTING.md`**, which says to install `[all]` — without the family
  extras both the tests and the benchmark measure a degraded path.

- **`tests/test_suite_conformance.py`** — invariants shared across the
  suite, vendored from one canonical copy and checksummed by its own test.

### Changed

- CI lints, formats and runs `benches/` alongside everything else.

## [0.0.8] - 2026-08-28

### Fixed

- **`iso20022-mcp[all]` resolves again.** The `pain001-mcp` cap at
  `<0.0.61` is gone, because the reason for it is: `camt053` 0.0.17 and
  `acmt001` 0.0.5 both moved to `xmlschema >=4.3.2`, so the whole family
  now installs on a single `xmlschema` 4.x.

- **`__version__` matched the distribution.** 0.0.7 published to PyPI with
  `__version__` still reading `0.0.6`, so a client asking the server which
  version it was talking to got the wrong answer for a whole release.

### Added

- `tests/test_extras_resolve.py`, guarding both failures above.

[0.0.13]: https://github.com/sebastienrousseau/iso20022-mcp/releases/tag/v0.0.13
[0.0.12]: https://github.com/sebastienrousseau/iso20022-mcp/releases/tag/v0.0.12
[0.0.9]: https://github.com/sebastienrousseau/iso20022-mcp/releases/tag/v0.0.9
[0.0.8]: https://github.com/sebastienrousseau/iso20022-mcp/releases/tag/v0.0.8
