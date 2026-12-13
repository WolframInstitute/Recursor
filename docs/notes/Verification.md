# Verification record

## Update for 0.5.0

Checked on 2026-12-13 with Wolfram Language 15.0 on macOS ARM64, after
replacing TranslateRecursor with FromRecursor and adding the two tutorials,
one of which checks its functions with TypeTheory 0.92.1. The records for
earlier versions follow unchanged.

- `make check` covers 37 source and test files and 49 exported symbols with
  reference pages. Its style check passes 49 files with no issue and 47
  waivers.
- `make test` passed all 406 tests in fourteen files, and the 52 tests of the
  style check. The 30 tests of FromRecursor hold its functions of the
  examples and of five synthesized programs, compare both methods with the
  interpreter on 60 random programs and on 30 with WhileLoop, and keep each
  case below.
- `make check-proofs` checked the twelve theorems and replayed both modules.
  The Lean sources are unchanged.
- `make check-publish` built all 70 documentation pages and the archive in a
  clean checkout. The two new tutorials evaluate TypeTheory 0.92.1 with
  Wolfram/KernelCompiler 0.1.8, installed from the archives that CI pins.
- The built pages were compared with those of the 0.4.2 release, cell by
  cell. Of the 67 pages in both, 60 are the same. The three guides link the
  new tutorials, two pages call FromRecursor and give the same outputs, the
  version page gives 0.5.0, and the proof tutorial shows another file path.
- The archive was installed into an empty user base and passed the checks of
  the interpreter, the lambda backend, the parser and the assets. The archive
  audit passed, and a restored build gave the same archive in a publication
  dry run.
- Both methods of FromRecursor were compared with the interpreter on about
  5,000 random programs of depth 3 to 5, half with WhileLoop, at the inputs 0
  to 24, up to the first input where the interpreter does not finish. They
  agreed, and where the interpreter did not finish, neither did they, but in
  one program whose loop count passed 2^63, which
  [the note on translation](WolframTranslation.md) describes. Each program at
  the depth bound translates in less than a tenth of a second.
- TranslateRecursor, run from the 0.4.2 tree, gave wrong values for five
  programs: `Prime[0]` for a search whose count reaches 0, `DivisorSigma[0, 0]`
  for a number that reaches 0, one too few for a count from index 0, wrong
  values from n = 26 on for a recurrence whose test holds again at index 13,
  and 0 for 0 times a loop that never stops. FromRecursor gives the program's
  values for all five.
- The CI step that installs TypeTheory was run in an empty user base: both
  archives matched their checksums, and TypeTheory read a definition.

Not exercised locally: the CI and Release runs on Linux, which install
TypeTheory and the kernel compiler there for the first time.

## Update for 0.4.2

Checked on 2026-11-30 with Wolfram Language 15.0 on macOS ARM64, after moving
the documentation build to PacletPage 0.3.111 and Wolfram/Parser 1.9.13. The
kernel code is that of 0.4.0 but for the version. The records for earlier
versions follow unchanged.

- `make check` covers 37 source and test files and 49 exported symbols with
  reference pages. Its style check passes 49 files with no issue and 45
  waivers.
- `make test` passed all 394 tests in fourteen files, and the 52 tests of the
  style check.
- `make check-proofs` checked the twelve theorems and replayed both modules.
  The Lean sources are unchanged.
- `make check-publish` built all 68 documentation pages and the archive in a
  clean checkout. The proof tutorial was evaluated in a process of its own
  and the build of all pages took it from the page cache. With the default
  cache key of this PacletPage the tutorial was evaluated a second time, in
  the kernel of the build; the script sets the key to the whole code and
  stops if the page does not come from the cache.
- The built pages were compared with those of the 0.4.0 release, cell by
  cell: the same cells of each style on every page, the same 433 inputs and
  the same 390 outputs, but for the version and one file path.
- The archive was installed into an empty user base and passed the checks of
  the interpreter, the lambda backend, the parser and the assets. The archive
  audit passed, and a restored build gave the same archive in a publication
  dry run.

Not exercised locally: publication, which is the first with this PacletPage,
and the entitlement license, whose kernels PacletPage now starts itself.

## Update for 0.4.0

Checked on 2026-11-21 with Wolfram Language 15.0 on macOS ARM64, after
replacing the lambda compiler and the reducer, letting EvaluateRecursor and
NormalizeRecursor take lambda terms, and bounding the depth of a program. The
records for earlier versions follow unchanged.

- `make check` covers 37 source and test files and 49 exported symbols with
  reference pages. Its style check passes 49 files with no issue and 46
  waivers, each with its reason.
- `make test` passed all 394 tests in fourteen files, and the 52 tests of the
  style check. The 34 tests of the compiler compare it with the interpreter
  on the examples and on 35 programs that cross the binders, with sharing
  and without, check that a part that never ends keeps the term from ending
  in every position, bound the reductions of four programs and cover
  constants of up to six digits. The 29 tests
  of the reducer hold the step counts of "The Ruliology of Lambdas" for its
  product, its factorial and one of its lambdas, and reduce a numeral of
  300,000. Four tests run the functions on programs at the depth bound and
  refuse deeper ones.
- The compiled terms were compared with the interpreter on every program of
  up to six nodes, on 9,000 random programs and on the 242 programs that
  SynthesizeRecursor found on the OEIS evaluation sample, and the reducer
  with the Wolfram/Lambda paclet on every closed lambda term of size up to
  eight. No run differed. [The note](LambdaReduction.md) gives the counts and names the
  scripts.
- The text round trip, SimplifyRecursor and TranslateRecursor were compared
  with the interpreter on 3,000 random programs of up to 40 nodes.
- `make check-proofs` was not run again. The Lean sources are unchanged.
- `make check-publish` built all 68 documentation pages and the archive.

Not exercised locally: publication. The saved outputs of the walkthrough
notebook predate this version, so its compiled terms are those of 0.3.0;
evaluating the notebook again replaces them. While these checks ran, the
paclet folder of the user account was emptied by another process, so the
Wolfram/Lambda paclet was loaded from the user base of the release tests.

## Update for 0.3.0

Checked on 2026-11-12 with Wolfram Language 15.0 on macOS ARM64, after
extending SynthesizeRecursor, adding the guided method of EvolveRecursor and
adding TranslateRecursor, and after converting every Wolfram Language file to
the [coding guides](../coding-guides/README.md). The records for earlier
versions follow unchanged.

- `make check` covers 36 source and test files and 49 exported symbols with
  reference pages. Its style check passes 48 files with no issue and 42
  waivers, each with its reason.
- `make test` passed all 333 tests in thirteen files, and the 52 tests of the
  style check. The 40 synthesis tests cover the held-out examples, the
  evidence, the four held-out examples that Solved requires, sums, searches,
  counting functions, compositions and joined parts. Twelve tests cover the
  guided method: every backward rule is compared with the interpreter on
  random arguments, and searches are checked for their result, their record
  and their reproducibility. Sixteen tests cover the translator. Three tests
  check that repeated searches leave no local symbols behind. Every public
  function has a test of its catch-all.
- The conversion to the guides was checked against the code before it.
  SynthesizeRecursor gave the same result association on 14 sequences and
  on 37 more under four option sets, in the same time and memory.
  EvolveRecursor gave the same programs, histories and genealogies for the
  same seeds with both methods, and the variation operators the same
  programs. EvaluateRecursor gave the same values and failures on 19 cases;
  long loops take 2 to 5 percent longer and a call 3 percent less.
  TranslateRecursor gave the same functions and messages on 1,700 random
  programs.
- `make check-proofs` passed as for 0.2.0. The Lean sources are unchanged.
- `make check-publish` built all 68 documentation pages and the archive.
- SynthesizeRecursor was rewritten for speed after its measurements. On
  twelve sequences the rewritten search returns the same program and method
  as the first version, in 25 seconds where that took 61, and memory in use
  is the same after forty calls as after eight.
- TranslateRecursor was run on 300 random programs. The literal and the
  rewritten translation were produced for each, and no rewritten function
  disagreed with the interpreter on five inputs beyond the tested ones.
- The guided method of the paclet was compared with the experiment code it
  came from on sixty sequences outside the reported samples: each fitted 44.
- [The measurements](OEISSynthesisAndEvolution.md) ran every program with
  EvaluateRecursor. The rerun of corpus v1 with its own source gave the
  recorded program in all 900 runs compared.

Not exercised locally: publication. One measurement run exhausted the
machine's memory before the leak in SynthesizeRecursor was found; its result
files were intact and the run was resumed. The saved outputs of the
walkthrough and the earlier results notebooks predate this version.

## Update for 0.2.1

Checked on 2026-11-10 with Wolfram Language 15.0 on macOS ARM64, after
redesigning RecursorProgramTree, adding the resource page description and
image, and changing releases to start from a pushed tag. The records for
0.2.0 and 0.1.0 follow unchanged.

- `make check` covers 29 source and test files and 48 exported symbols with
  reference pages.
- `make test` passed all 249 tests in eleven files. Four new tests cover the
  tree design: the options it resolves, a width that follows the tree up to a
  limit, boxes that do not overlap on a level, and the parts an option
  replaces. Two earlier tests were adapted: names now sit at the center of
  their boxes, and only the options the design leaves alone are compared
  with TreeGraph's. The tests of SetOptions, explicit precedence, the syntax
  root and edge directions pass unchanged.
- `make check-proofs` passed as for 0.2.0. The Lean sources are unchanged.
- `make check-publish` built all 67 documentation pages and the archive, once
  from an empty cache. It read `docs/Hero.png` and asked the publisher for
  the Basic Description through the replacement that publication uses.
- The new tree was rendered in light and dark appearances: directly, inside
  GraphicsRow, GraphicsGrid and HighlightGraph, and from the saved output
  cells of rebuilt reference and tutorial pages.
- `make hero` drew each of the five designs of `docs/Hero.wl`.
- The release workflow parses as YAML and its shell blocks pass `bash -n`.
  actionlint and ShellCheck run in hosted CI.

Not exercised locally: publication. The description rows and the image reach
the resource page only when a release publishes, so their layout on the live
page is still to be seen. The saved outputs of the walkthrough and results
notebooks predate the new tree.

## Update for 0.2.0

Checked on 2026-11-10 with Wolfram Language 15.0 on macOS ARM64, after adding
Quot, Let and SynthesizeRecursor. The record for 0.1.0 follows unchanged.

- `make check` covers 29 source and test files and 48 exported symbols with
  reference pages.
- `make test` passed all 245 tests in eleven files. The new tests cover both
  constructs in the interpreter, the lambda compiler, the parser, the
  generators and the simplifier, and cover the synthesizer's methods, options
  and failure behavior.
- `make check-proofs` passed with quot and letE in the operational and
  denotational Lean models. LeanLink replayed all 565 declarations of Recursor
  and all 183 of Universality. The twelve designated theorems keep their axiom
  sets.
- `make check-publish` built all 67 documentation pages and the archive. The
  archive audit of the CI workflow was run on that archive.
- The [corpus v2 experiment](OEISCorpusExperimentV2.md) evaluated every
  program proposed by its native search with EvaluateRecursor: 176,182
  proposals in four rounds per protocol. All but eight reproduced their
  training terms. Those eight reached the interpreter's step limit; none
  returned a different value. This compares two implementations on many
  programs; it is not a proof of either.

Not repeated for this update: the TypeTheory bridge check, the workflow
fixtures and the walkthrough refresh. Random generation now also produces Quot
and Let, so the seeded outputs saved in the walkthrough notebook predate this
version.

## Record for 0.1.0

Checked on 2026-11-01 with Wolfram Language 15.0 on macOS ARM64.

## Reproduce

```sh
make check
make test
make check-proofs
make check-publish
```

The proof check requires the external libraries installed by
`InstallRecursorLibraries[{"LeanLink", "MathlibLink"}]`. It uses the packaged
Lean source and MathlibLink's shared, pinned mathlib checkout. Publishing is a
separate command; these checks do not publish to Wolfram Cloud.

## Language and implementation

The source check covers 45 exported symbols and their reference pages.
All 189 Wolfram tests passed, including syntax and scope, parser round trips,
strictness and divergence budgets, both evaluation backends, counter-machine
and partial-recursive translations, genetic operators, seeded search,
visualizations, installation behavior and proof-workspace configuration.
Visualization checks cover inherited native defaults, SetOptions, explicit
option precedence, single-node trees, syntax roots and distinct directed
paths for repeated subexpressions.

The partial-recursive translator was also reviewed against the formal
translation. Its eight constructors agree, including strict composition,
forcing the base at recursion count zero, and blocking search on an undefined
earlier test. Nested translated programs can require much larger execution
budgets than their mathematical descriptions suggest.

## Lean proofs

Lean is pinned to 4.35.0; mathlib is pinned to commit
56a005855ea17e0b0958f73ec801ae140b0a1679, the v4.35.0 release. LeanLink 1.2.5
replayed all 535 declarations of Recursor and all 175 declarations of
Universality successfully. The following twelve designated theorems have no
axiom dependencies beyond propext, Classical.choice and Quot.sound:

- run_sound, reaches_complete and computes_iff_observed
- run_stable and computes_deterministic
- countdown_correct, pack_address and pack_payload
- compile_correct, translate_correct, translate_scoped and universal

The compiler theorem equates partial denotations for every Nat.Partrec.Code;
it covers both returned values and undefined computations. The scope theorem
establishes lexical closure. The universality theorem combines these facts
with mathlib's representation theorem for partial recursive functions.

TypeTheory 0.16.1 also accepted the imported countdown_correct and
pack_address declarations through LeanLink's independent-checking bridge.
This additional check covers those declarations and their dependencies, not
the entire universality development or all of mathlib.

## Documentation and walkthrough

The documentation contains 286 executable Markdown inputs, plus two resource
examples. PacletPage resets definitions between pages, isolates the proof-import
tutorial in a separate kernel, and rejects failed, unevaluated or flagged
output. A cold build checked all 61 pages with this arrangement. Installation
examples marked `eval: false` are not run as documentation side effects.

The tutorial audit evaluated all 86 inputs without unexpected messages and
rendered 52 computed figures in both light and dark appearances. These include
syntax and scope diagrams, recurrence dependencies, finite orbits, shared
trajectories, search ancestry and theorem-to-axiom graphs. Tutorials have no
tabular computation outputs; the two Markdown tables specify binding rules
and API migration names. Graph orientation and roots were checked against the
represented computation, and crowded ancestry examples were reduced.

The unchanged walkthrough contains 89 Input cells: its 88 computational inputs
were evaluated and the desktop installer invocation was retained for
interactive use. The reference figures and walkthrough outputs also passed
their light and dark rendering review. Its table style applies only to
dedicated output cells and does not override the general Grid style used by
notebook controls. Rendering checks use saved output boxes, since
round-tripping native TreeGraph values through InputForm can lose their roots.

## Packaging

PacletPage 0.3.42, the pinned MarkdownToNotebook and WolframParser sources,
Lambda 1.2.6, LeanLink 1.2.5 and MathlibLink 0.1.0 were used in an isolated
Wolfram profile. The build contains all 61 documentation notebooks, the four
Lean project assets and the MIT license. The archive audit compares packaged
kernel code, assets and stylesheets byte-for-byte with the checkout and
rejects message/code cells and runtime caches.

The installed archive passed interpreter, lambda-evaluation, parser and asset
checks. Restoring its PacletPage build in a clean checkout and running a
publication dry run preserved the archive's SHA-256 exactly.

Workflow validation covers YAML, actionlint, both supported ShellCheck
versions, all 23 shell blocks and embedded Python. Fifteen release fixtures
check provenance and release ordering; eight archive fixtures check the
source, license, page coverage, cell styles and forbidden paths. Twenty-four
automatic-release fixtures check the triggering CI run, stale commits,
existing versions, retries and tag creation without moving tags. Hosted CI
remains a separate check after these workflows are pushed. No cloud
publication was performed during local verification.

## Scope of the result

The universality theorem is about the formal denotational DSL. The separate
operational model has its own checked results, but equivalence between these
two formal models has not been proved. The Wolfram interpreter, its source
translators and its lambda compiler are tested implementations; they are not
certified equivalent to the formal semantics. Finite tests and finite budgets
do not decide general program equivalence or nontermination.
