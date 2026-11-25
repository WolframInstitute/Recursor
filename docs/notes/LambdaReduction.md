# Lambda compilation and reduction

Written 2026-11-21 for Recursor 0.4.0. It records what was wrong with the
lambda side of the paclet, what replaced it, and how the replacement was
checked. The reference point is
[The Ruliology of Lambdas](https://writings.stephenwolfram.com/2025/09/the-ruliology-of-lambdas/)
(Stephen Wolfram, 2025), whose lambdas, counts and tools a compiled program
should fit.

## What was wrong

These were found by running the lambda side on more than the small cases its
tests used.

- **No way to run a term.** `CompileRecursor` gave a term, and nothing in the
  paclet applied a term to a number. Applying it by hand and decoding it, as
  `FromChurchNumeral[term[ChurchNumeral[n]]]`, fails because nothing reduces
  the application.
- **Compiled terms did not survive ordinary beta reduction.** The compiler
  forced a value with `n I I` and then used the unforced term again, so every
  use of a value repeated its computation. With sharing that costs a
  polynomial factor. Without it, as in leftmost-outermost reduction, the cost
  doubles at every binding: 26,731 reductions for the factorial of 3, 62,666
  for the second Fibonacci number, and no result in two minutes for a
  synthesized prime program at input 0.
- **The reducer was slow and shallow.** Its stack was a flat list, so a step
  cost the depth of the stack: 5 to 33 microseconds. It read a normal form
  back by recursion, so a value above about 2,000 passed the recursion limit.
- **Constants were compiled by recursion.** `CompileRecursor[Const[5000]]`
  ended the whole evaluation with `TerminatedEvaluation["RecursionLimit"]`.
- **A deep program ended the evaluation.** `RecursorProgramQ` and most other
  functions follow the nesting of a program. Past the recursion limit the
  kernel ends the evaluation of the whole input, which no function can catch.
  A chain of 340 successors did it; with the limit lifted, 16,384 levels
  crash the kernel.
- **Compilation left symbols behind.** Each compilation made a few hundred
  variables with `Unique`.
- **A numeral is an expression as deep as its value.** `Replace` with a
  level specification, `Level` and `Hash` crash the kernel on an expression
  nested a hundred thousand deep; `Depth`, `LeafCount`, `FreeQ`, `ReplaceAll`
  and `MatchQ` survive two million. A program that the synthesizer had found
  for an OEIS sequence holds the constant 271,129, and the first version of
  the new term check crashed on its term.

## The compiler

A value is either *canonical*, a variable, a constant or successors of one,
or a *direct combination* of values.

- **Direct terms.** `Succ`, `Pred`, `Add`, `Mul` and `Ifz` of values are the
  usual terms on Church numerals. `Succ[Var]` is the successor of the essay,
  `Mul[Var, Var]` is the term of five leaves that is the smallest to square a
  numeral, and an `Iter` whose step is direct and uses `Acc` once is the
  count applied to the step. Such a term is its own normal form.
- **Computed parts.** `Monus`, `Half`, `Rem`, `Quot`, `CGet`, the loops with
  other steps and `WhileLoop` are written in continuation-passing style. The
  part stands at the head of the term, applied to a step function and to the
  code that follows, and that code receives the result as a numeral built
  from successors of zero. A later use of the result costs its value and
  never repeats the computation, whatever the reduction order.
- **Strictness.** Only a `WhileLoop` can fail to end, and every part that
  contains one is computed, in the order of the interpreter, before the code
  that follows it. Direct terms are total, so leaving one unreduced changes
  nothing that can be observed.
- **Use counts.** A value that is used once may stay a direct combination. A
  value that is used again must be canonical, or each use would repeat the
  work of the combination and a loop would repeat it at every turn, with a
  cost that doubles even when the value stays small. `bindingUses` counts the
  uses of `Var` and `Acc`; a use inside the step of a loop counts as many.
- **Arithmetic in linear time.** The difference, the half, the quotient and
  the remainder each take one pass over an operand. A numeral is turned into
  a chain that is taken apart one step at a time, so a countdown costs a
  constant per step. The earlier remainder took the dividend times the
  square of the divisor. A `CoRec` keeps its history as a list, newest first,
  and `CGet` walks as many entries as the index lies back; the earlier
  history was a chain of comparisons.
- **No host recursion on length.** A construct compiles to a list of frames
  and a value, and the frames are folded together at the end, so the
  compiler recurses on the nesting of a program and not on its length. Named
  terms are numbered by a loop.
- **Constants from digits.** A constant up to 32 is the numeral written out.
  A larger one is built from its decimal digits: ten times a numeral is the
  numeral applied to ten applications of the function. The term of 271,129
  has 101 leaves and constant depth, and costs its value to use, like the
  numeral written out.

Considered and left out: binding each routine once and calling it by a
variable, which would shrink large terms and lengthen small ones; a rebuilt
numeral at every loop turn regardless of use, which is simpler and two to
three times slower on sums.

## The reducer

One transition function moves a state forward. A state looks at a term in an
environment, gives a value to the frame on top of a linked stack, or gives a
finished normal term to that frame. Cells in a dynamic array hold delayed
terms and their values for one run.

- **No recursion.** Reading a value back as a normal term and counting a
  numeral are frames of the same machine. A numeral of 300,000 is read like
  one of 3. The check that a term is closed walks the term with a stack of
  its own, for the same reason.
- **Steps.** Each transition counts itself and `FixedPoint` applies the
  function up to the limit. A wrapper that counted and tested each step took
  as long as the step. A step takes one microsecond.
- **Sharing.** With sharing a cell keeps the value it was reduced to. Without
  it every use reduces the term again, and the number of beta reductions is
  that of leftmost-outermost reduction, which is the count the Lambda paclet
  gives and one less than the number of terms the essay counts.
- **Numerals.** The result is the count of two abstractions around
  applications of the first variable to the second. The term
  `\[FormalLambda][1]` is the numeral one with its second abstraction left
  out, as eta conversion writes it, and counts as one: the factorial of the
  essay gives it for 0 and 1. `FromChurchNumeral` of the Lambda paclet
  refuses it, and the essay's count of lambdas that compute numbers follows
  that rule.
- **Memory.** Cells are kept until the run ends, about 30 megabytes for each
  million steps. Cells that free themselves were tried as temporary symbols
  and as "Value" data structures: both are slower, and freeing a chain of
  200,000 of either crashes the kernel.

## Depth

`RecursorExpressionQ` refuses an expression whose `Depth` is above 200, and
`ParseRecursor` refuses text nested that deeply. Every public function was
run on thirteen kinds of program at that depth. The examples, the translated
counter machines and partial-recursive codes of the documentation and
randomly generated programs have depth 22 at most.

## Measurements

Term leaves and reducer steps at input 6, for the examples of the paclet.
The earlier steps include the read-back of the result.

| Example | Leaves 0.3.0 | Leaves 0.4.0 | Steps 0.3.0 | Steps 0.4.0 |
| --- | ---: | ---: | ---: | ---: |
| Catalan | 346 | 192 | 217,356 | 78,997 |
| Countdown | 60 | 34 | 5,872 | 604 |
| DigitSum | 430 | 310 | 19,777 | 3,923 |
| DivisorCount | 203 | 129 | 9,856 | 1,907 |
| Factorial | 114 | 31 | 82,397 | 23,809 |
| Fibonacci | 305 | 200 | 18,039 | 3,546 |
| PopulationCount | 344 | 241 | 13,955 | 3,315 |
| PowerOfTwo | 54 | 15 | 3,688 | 787 |
| Prime | 439 | 255 | 786,269 | 95,610 |
| Square | 23 | 5 | 343 | 213 |

Beta reductions without sharing, counted by the Lambda paclet for 0.3.0 and
by the reducer for 0.4.0:

| Term | 0.3.0 | 0.4.0 |
| --- | ---: | ---: |
| Factorial of 3 | 26,731 | 84 |
| Fibonacci of 2 | 62,666 | 162 |
| Synthesized primes at input 0 | no result in 120 s | 241 |

The prime program that `SynthesizeRecursor` finds from thirty primes has 34
nodes. Its term has 282 leaves, where it had 465. Through the reducer, input
4 takes 0.013 seconds where it took 0.21, input 12 takes 0.85 seconds, and
the first twenty values, which are the first twenty primes, take 25 seconds.
The example `Prime` at input 8 takes 0.3 seconds where it did not finish in
20.

A Church numeral still costs its value. The lambda method is a second way to
compute a small value and a way to study terms, not a replacement for the
interpreter.

## Checks

All runs compare the interpreter with the compiled term reduced with sharing
and without. A run that the interpreter does not finish must not give a value
through the term.

- **Every small program.** All 19,456 programs of up to five nodes with the
  constants 0, 1 and 2, on the inputs 0 to 3: 74,589 runs agreed, 3,235 did
  not finish on either side, none differed. For 74,510 of them the Lambda
  paclet reduced the same term to the same numeral in the same number of
  reductions. All 224,700 programs of six nodes were run the same way
  without the Lambda paclet: 838,028 runs agreed, 60,772 did not finish,
  none differed.
- **Random programs.** 7,500 programs of up to 60 nodes on the inputs 0 to 5:
  42,118 runs agreed, 2,878 did not finish, 4 passed the budget of the term,
  none differed; 41,769 were confirmed by the Lambda paclet with the same
  number of reductions.
- **Programs found by the synthesizer.** All 242 programs that
  `SynthesizeRecursor` found on the evaluation sample of 1,000 OEIS
  sequences, on the inputs 0 to 9: 2,148 runs agreed, 259 had values above
  2,000 and were left to the interpreter, 13 passed the budget of the term,
  none differed. The programs have up to 104 nodes and their terms up to
  1,390 leaves.
- **Large constants.** 1,500 random programs with constants up to 150, on
  the inputs 0 to 5: 8,323 runs agreed, 660 did not finish, 17 passed the
  budget of the term, none differed; 6,023 were confirmed by the Lambda
  paclet.
- **Every small lambda.** All 49,397 closed lambdas of sizes 2 to 8: the
  reducer without sharing and the Lambda paclet gave the same normal form in
  the same number of reductions for each one that ends, and agreed on which
  do not.
- **The essay's numbers.** 14 and 82 lambdas of sizes 4 and 5; 35 and 44
  percent not inert at sizes 5 and 6; seven lambdas of size 7, 81 of size 8
  and 748 of the 454,283 of size 9 that do not end; a longest chain of 12
  terms at size 8, and of 55 with a runner-up of 44 at size 9; 37 terms for
  three times two; 8, 13, 31, 103, 463 and 2,623 terms for the factorials of
  one to six; 74 terms for `[1(11)][[2(211)]]`; a term of size 65,539 after
  about 200,000 steps for the tower `2[2][2][2]`, here 192,756 reductions; 10
  lambdas of size 5 that compute numbers, for the functions 0, 1, n and n
  squared. Each was reproduced, with terms counted as reductions plus one.
  The reducer goes through the lambdas of size 9 in 93 seconds.
- **The other functions.** On 3,000 random programs of up to 40 nodes, the
  text round trip gave the program back, `SimplifyRecursor` kept the values
  and made 1,323 programs smaller, and `TranslateRecursor` gave a function
  with the same values, each on the inputs 0 to 5.

The scripts are in `build/lambda-gaps`, outside the repository:
`diff-random.wls COUNT SEED MAXNODES OUT [MAXCONSTANT]`, `diff-exhaustive.wls
SIZE FIRST LAST EXTERNAL OUT` with the enumerator `enumerate.wl`,
`diff-corpus.wls`, `post-stats.wls`, `post-numbers.wls` and
`consistency.wls COUNT SEED`. The final runs used the
seeds 201 to 203 and their results are in `build/lambda-gaps/final3`. A
notebook with the same experiments as one-line inputs is built by
`build-notebook.wls` from `Lambdas-01.md`.

These are tests. They do not prove the compiler correct.

A term with a very long chain of curried applications, hundreds of thousands
in one spine, is checked and reduced in time that grows with the square of
the chain, because the kernel evaluates the head of an application again at
each step. No compiled program has such a chain.

## Left open

- A program takes one input. A lambda term can take several, and
  `EvaluateRecursor[term, {m, n}]` applies them one at a time; the language
  has no matching form.
- The reducer keeps every cell until it ends. A collector would let long
  runs fit the default memory limit.
- A reducer compiled to machine code would be faster by a large factor. It
  would need a fallback and a build for each platform.
