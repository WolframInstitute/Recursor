# Public API names

Actions put the operation before the subject: `MutateRecursor`,
`EvaluateRecursor` and `CompileRecursor`. Use complete words with capitalized
initials, and choose names that describe the specific operation. This follows
the user's requested convention and Wolfram's guidance on
[names](https://reference.wolfram.com/language/tutorial/SomeGeneralNotationsAndConventions.html)
and [specificity](https://resources.wolframcloud.com/FunctionRepository/style-guidelines).

Wolfram does not impose verb-first names universally. Results and properties
remain noun phrases (`RecursorProgramTree`, `RecursorNodeCount`,
`RecursorFreeVariables`); boolean predicates retain `Q` (`RecursorProgramQ`).
`RandomRecursor` follows `RandomInteger` and `RandomGraph`. `ToRecursor`
converts a counter-machine instruction list into a Recursor program, using
the target-type naming pattern of `ToExpression`.

These names replace the initial unpublished draft API. There are no duplicate
public aliases. Original DSL constructors such as `Rec`, `Iter` and `CoRec`
keep their source-language spellings. The optional NotebookCompatibility
asset maps legacy notebook entry points to the current API.

| Initial draft | Current name |
| --- | --- |
| RecursorCompile | CompileRecursor |
| RecursorCrossover | CrossoverRecursor |
| RecursorEvaluate | EvaluateRecursor |
| RecursorEvolve | EvolveRecursor |
| RecursorFormat | FormatRecursor |
| RecursorMutate | MutateRecursor |
| RecursorNormalize | NormalizeRecursor |
| RecursorParse | ParseRecursor |
| RecursorRandom | RandomRecursor |
| RecursorReplace | ReplaceRecursorPart |
| RecursorScore | ScoreRecursor |
| RecursorSimplify | SimplifyRecursor |
| CounterMachineToRecursor | ToRecursor |

The same names are used by kernel exports, usage messages, options, tests,
PacletInfo, Markdown pages and the evaluated walkthrough. Future changes
follow the [API naming skill](../../.agent-skills/wolfram-api-naming/SKILL.md).

## Renamed after publication

`FromRecursor` gives the Wolfram Language function of a program. It follows
`FromDigits`, `FromEntity` and `FromCharacterCode`, which give native Wolfram
Language from another representation, and it is the reverse direction of
`ToRecursor`. The earlier name said neither what the result is nor what it is
in. There is no alias; notebooks that call the old name change it.

| Published name | Versions | Current name |
| --- | --- | --- |
| TranslateRecursor | 0.3.0 to 0.4.2 | FromRecursor |

`FromRecursor` also changed behavior: every rewrite is an identity at every
input, so the old option `"TestInputs"` is gone, and the function of a
program evaluates wherever the program does. See
[the note on translation](WolframTranslation.md).
