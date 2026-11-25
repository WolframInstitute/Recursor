---
Template: TechNote
Name: VisualizingLambdaCompilation
Title: From Recursor Programs to Lambda Reductions
Description: Compile programs to lambda terms, run the terms on numbers and count their beta reductions
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/tutorial/VisualizingLambdaCompilation
Keywords: [lambda calculus, compilation, beta reduction, Church numerals, computational essay]
RelatedGuides: [Compilation, Recursor, Visualization]
RelatedTutorials: [LanguageSemantics, UniversalComputation, HaltingAndBudgets]
---

## The terms that programs compile to

What lambda term does a program become, and what does it cost to reduce that
term on a number? A compiled program maps the Church numeral of its input to
the Church numeral of its value. Abstractions have the head \[FormalLambda],
variables are de Bruijn indices from one, and an application is written f[a].

Compile the successor. The result is the successor that one writes by hand:

```wl
CompileRecursor[Succ[Var]]
```

Compile squaring. Among all closed lambda terms, this is the smallest that
squares a numeral:

```wl
CompileRecursor[Mul[Var, Var]]
```

A loop whose step uses its accumulator once is the count applied to the
step, which is what a Church numeral does with a function. Compile the power
of two:

```wl
CompileRecursor[RecursorExamples["PowerOfTwo"]]
```

Constructs that are computed step by step, such as a remainder, a search or
a recurrence over earlier values, give larger terms. Compare the sizes of the
example programs with the sizes of their terms:

```wl
ListPlot[KeyValueMap[Callout[{RecursorNodeCount[#2], LeafCount[CompileRecursor[#2]]}, #1] &, RecursorExamples[]], Frame -> True, FrameLabel -> {"Program nodes", "Term leaves"}]
```

## Running a term

EvaluateRecursor takes a lambda term in place of a program. It applies the
term to the numeral of the input, reduces the result to its normal form and
reads the numeral. Run the compiled factorial on five:

```wl
EvaluateRecursor[CompileRecursor[RecursorExamples["Factorial"]], 5]
```

The term does not have to come from a program. A numeral applied to a numeral
is a power, so this term of two arguments raises its first argument to the
power of its second:

```wl
EvaluateRecursor[\[FormalLambda][\[FormalLambda][1[2]]], {2, 10}]
```

NormalizeRecursor gives the normal form itself. Reduce the compiled square
applied to the numeral three:

```wl
NormalizeRecursor[CompileRecursor[Mul[Var, Var]][\[FormalLambda][\[FormalLambda][2[2[2[1]]]]]]]
```

Check that the compiled examples have the values of their programs on the
inputs zero to six. The example that never ends is left out:

```wl
AllTrue[KeyDrop[RecursorExamples[], "Nonterminating"], Function[program, Table[EvaluateRecursor[CompileRecursor[program], n, "MaxSteps" -> Infinity], {n, 0, 6}] === Table[EvaluateRecursor[program, n], {n, 0, 6}]]]
```

## Following one reduction

The optional [Wolfram/Lambda paclet](https://github.com/WolframInstitute/WolframLambda)
reduces a term one beta reduction at a time and draws terms. Install it with
`InstallRecursorLibraries[{"Lambda"}]` if necessary. The examples were
verified with version 1.2.6. Recursor's compiler and reducer do not depend on it.

Load the tools:

```wl
Needs["Wolfram`Lambda`"]
```

Draw the compiled factorial as a tree of abstractions, applications and
variables:

```wl
LambdaTree[CompileRecursor[RecursorExamples["Factorial"]]]
```

Apply the compiled factorial to the numeral three and reduce it, always at
the leftmost outermost position, until no reduction is left. Count the
reductions:

```wl
Length[reductionPath = BetaReduceList[CompileRecursor[RecursorExamples["Factorial"]][ChurchNumeral[3]], UpTo[500], ProgressReporting -> False]] - 1
```

Decode the last term:

```wl
FromChurchNumeral[Last[reductionPath]]
```

Plot the size of the term along the reduction. Substitution copies an
argument to every place that uses it, so the term grows before it shrinks to
the numeral six:

```wl
ListLinePlot[LeafCount /@ reductionPath, DataRange -> {0, Length[reductionPath] - 1}, Frame -> True, FrameLabel -> {"Beta reduction", "Term leaves"}, PlotRange -> All]
```

Recursor's reducer keeps terms and their environments apart instead of
copying, and reports the number of beta reductions it made. Without sharing
it makes the reductions of the path above, so the two counts agree:

```wl
EvaluateRecursor[RecursorExamples["Factorial"], 3, "BetaReductions", Method -> "Lambda", "Sharing" -> False]
```

## Sharing

With sharing, an argument is reduced once and its value is used wherever the
argument appears. Without it, every use reduces the argument again. For a
term that copies an unreduced argument the difference is large. Count the
reductions of one such term both ways:

```wl
Table[NormalizeRecursor[\[FormalLambda][1[1[1]]][\[FormalLambda][\[FormalLambda][2[2[1][1]]]]], "BetaReductions", "Sharing" -> sharing], {sharing, {True, False}}]
```

A compiled program does not rely on sharing. Each computed value is handed
to the code that follows it as a numeral built from successors, so using the
value again costs its size and never repeats the computation. A direct sum
or product is reduced again at each use when nothing is shared, which costs a
constant factor. Plot the ratio of the two counts for three examples:

```wl
ListLinePlot[Table[EvaluateRecursor[RecursorExamples[name], n, "BetaReductions", Method -> "Lambda", "Sharing" -> False] / EvaluateRecursor[RecursorExamples[name], n, "BetaReductions", Method -> "Lambda"], {name, {"Fibonacci", "Factorial", "PowerOfTwo"}}, {n, 1, 6}], DataRange -> {1, 6}, PlotLegends -> {"Fibonacci", "Factorial", "PowerOfTwo"}, Frame -> True, FrameLabel -> {"Input", "Ratio of reductions"}, PlotRange -> {0, 4}]
```

## What reduction costs

A Church numeral is as large as its value, and adding, comparing or dividing
numerals takes steps in proportion to them. The interpreter counts one step
for each syntax node it visits, whatever the values are. Compare the two
counts for the search for a prime:

```wl
ListLogPlot[Table[EvaluateRecursor[RecursorExamples["Prime"], n, "Steps", Method -> method, "MaxSteps" -> Infinity], {method, {"Interpreter", "Lambda"}}, {n, 0, 8}], DataRange -> {0, 8}, PlotLegends -> {"Interpreter", "Lambda"}, Frame -> True, FrameLabel -> {"Input", "Steps"}]
```

The lambda method is a second, independent way to compute the value of a
program, useful on small values and for studying the terms themselves. A
finite number of agreeing runs is a test, not a proof that the compiler is
correct. A program with WhileLoop compiles to a term with no normal form of
its own; applied to an input on which the loop ends, the term reduces to a
numeral, and on an input on which it does not, no reduction order ends.
