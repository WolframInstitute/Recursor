---
Template: Symbol
Name: NormalizeRecursor
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/ref/NormalizeRecursor
RelatedGuides: [Compilation, Recursor]
SeeAlso: [CompileRecursor, EvaluateRecursor, RecursorProgramQ]
RelatedTutorials: [VisualizingLambdaCompilation, ArithmeticPatterns]
---

## Usage

<code>[NormalizeRecursor]()[*program*]</code> gives the normal form of the lambda term that a program compiles to.

<code>[NormalizeRecursor]()[*term*]</code> gives the normal form of a closed lambda term.

<code>[NormalizeRecursor]()[*term*, *property*]</code> gives a property of the reduction.

<!-- #| annotation: This API operates on Recursor syntax and its declared evaluation semantics; standard plotting and arithmetic remain built-in operations. -->

## Details & Options

- A lambda term has de Bruijn indices from one, abstractions \[FormalLambda][body] and applications f[a]. The head \[Lambda] of the Wolfram/Lambda paclet is read as well. The normal form uses \[FormalLambda]. The term must be closed.
- The reduction is beta reduction to the end, inside abstractions and arguments too. It does not recurse, so a large term or a numeral of many thousands is reduced.
- The properties are "NormalForm" (default), "Steps", "BetaReductions" and All, which gives an association.
- With "Sharing" -> True (default) an argument is reduced once and its value is used again (call by need). With False every use reduces it again, and "BetaReductions" is the number of steps of leftmost-outermost reduction, one less than the number of terms in such a reduction. The normal form is the same.
- Uses "MaxSteps", "TimeLimit" and "MemoryLimit" with the same defaults as EvaluateRecursor. "MaxSteps" counts the transitions of the reducer, of which a beta reduction takes about three.
- Normalizing a function is different from running it on one input. A term with WhileLoop has no normal form even when it ends on particular inputs.
- To get the number that a term gives, use EvaluateRecursor.


The following options are available:

| | | |
| --- | --- | --- |
| "Sharing" | True | Whether an argument is reduced once and its value shared. |
| "MaxSteps" | 100000 | Maximum reducer transitions; accepts Infinity. |
| "TimeLimit" | 5 | Seconds per reduction; accepts Infinity. |
| "MemoryLimit" | 268435456 | Additional bytes per reduction; accepts Infinity. |

## Basic Examples

Normalize the term of a constant program:

```wl
NormalizeRecursor[Const[2]]
```

---

Reduce a term applied to an argument, here squaring applied to the numeral three:

```wl
NormalizeRecursor[\[FormalLambda][\[FormalLambda][2[2[1]]]][\[FormalLambda][\[FormalLambda][2[2[2[1]]]]]]]
```

## Scope

Reduce a compiled program applied to a numeral:

```wl
NormalizeRecursor[CompileRecursor[RecursorExamples["Factorial"]][\[FormalLambda][\[FormalLambda][2[2[2[1]]]]]]]
```

---

Give the normal form with the cost of reaching it:

```wl
NormalizeRecursor[\[FormalLambda][\[FormalLambda][2[2[1]]]][\[FormalLambda][\[FormalLambda][2[2[2[1]]]]]], All]
```

## Options

Count the steps of leftmost-outermost reduction, where an argument is reduced at every use:

```wl
Table[NormalizeRecursor[\[FormalLambda][1[1[1]]][\[FormalLambda][\[FormalLambda][2[2[1][1]]]]], "BetaReductions", "Sharing" -> sharing], {sharing, {True, False}}]
```

---

Bound normalization of a divergent program:

```wl
NormalizeRecursor[RecursorExamples["Nonterminating"], "MaxSteps" -> 100]
```

---

Normalize identity with explicit time and memory budgets:

```wl
NormalizeRecursor[Var, "TimeLimit" -> 1, "MemoryLimit" -> 67108864]
```

## Applications

Count the reductions that a lambda term for the factorial takes on the numerals one to six:

```wl
With[{factorial = \[FormalLambda][\[FormalLambda][2[\[FormalLambda][\[FormalLambda][1[2[\[FormalLambda][\[FormalLambda][3[2][2[1]]]]]]]]][\[FormalLambda][2]][\[FormalLambda][1]]]]}, Table[NormalizeRecursor[factorial[\[FormalLambda][\[FormalLambda][Nest[2, 1, n]]]], "BetaReductions", "Sharing" -> False], {n, 6}]]
```

---

Compare the sizes of compiled terms with their normal forms:

```wl
BarChart[Table[{LeafCount[CompileRecursor[p]], LeafCount[NormalizeRecursor[p]]}, {p, {Monus[Var, Const[2]], Rem[Var, Const[3]], RecursorExamples["Factorial"]}}], ChartLegends -> {"Compiled", "Normal"}, ChartLabels -> {{"Difference", "Remainder", "Factorial"}, None}, Frame -> True, FrameLabel -> {None, "Leaves"}]
```

---

Load the optional Wolfram/Lambda visualization tools:

```wl
Needs["Wolfram`Lambda`"]
```

Draw the normal form of a compiled program:

```wl
LambdaTree[NormalizeRecursor[Mul[Var, Succ[Var]]]]
```

## Possible Issues

A term with an endless reduction reaches a limit:

```wl
NormalizeRecursor[\[FormalLambda][1[1]][\[FormalLambda][1[1]]], "MaxSteps" -> 1000]
```

---

A Church numeral is an expression nested as deep as its value. The normal form of a large numeral is given, but functions such as Level, Hash and Replace with a level specification can end the kernel on an expression a hundred thousand levels deep. EvaluateRecursor gives the number without building the term:

```wl
EvaluateRecursor[\[FormalLambda][\[FormalLambda][2[2[1]]]], 200, "MaxSteps" -> Infinity]
```
