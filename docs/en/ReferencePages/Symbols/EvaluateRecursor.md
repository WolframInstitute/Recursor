---
Template: Symbol
Name: EvaluateRecursor
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/ref/EvaluateRecursor
RelatedGuides: [Evaluation, Recursor]
SeeAlso: [CompileRecursor, NormalizeRecursor, RecursorProgramQ, ScoreRecursor]
RelatedTutorials: [HaltingAndBudgets]
---

## Usage

<code>[EvaluateRecursor]()[*program*, *n*]</code> evaluates a program on the natural number *n*.

<code>[EvaluateRecursor]()[*term*, *n*]</code> applies a closed lambda term to the Church numeral of *n* and gives the number of the normal form.

<code>[EvaluateRecursor]()[*term*, {*m*, *n*, ...}]</code> applies the term to the numerals of several numbers, one at a time.

<code>[EvaluateRecursor]()[*program*, *n*, *property*]</code> gives a property of the evaluation.

<!-- #| annotation: This API operates on Recursor syntax and its declared evaluation semantics; standard plotting and arithmetic remain built-in operations. -->

## Details & Options

- n is a natural number. Invalid programs or input types give a Failure with the tag "InvalidArguments".
- Method is Automatic (default), "Interpreter" or "Lambda". For a program, Automatic is the interpreter; "Lambda" compiles it with CompileRecursor and reduces the term applied to the Church numeral of n.
- A lambda term has de Bruijn indices from one, abstractions \[FormalLambda][body] and applications f[a], as CompileRecursor gives. The head \[Lambda] of the Wolfram/Lambda paclet is read as well. The term must be closed.
- The result of a term is the count of a Church numeral \[FormalLambda][\[FormalLambda][2[2[...[1]]]]]. The term \[FormalLambda][1], which is the numeral one up to eta conversion, gives 1. Another normal form gives a Failure with the tag "InvalidNumeral".
- An empty list of inputs reads the term itself as a numeral.
- The properties are "Value" (default), "Steps", "BetaReductions" and All, which gives an association. "Steps" is the count that "MaxSteps" limits. "BetaReductions" is given for lambda terms and the "Lambda" method.
- "MaxSteps" defaults to 100000 and accepts a nonnegative integer or Infinity. The interpreter counts syntax visits; the reducer counts its transitions, of which a beta reduction takes about three. Budgets are not comparable between methods.
- With "Sharing" -> True (default) the reducer computes an argument once and uses its value again (call by need). With False every use computes it again, and the count of beta reductions is that of leftmost-outermost reduction. The value is the same.
- "TimeLimit" defaults to 5 seconds; "MemoryLimit" defaults to 268435456 bytes. Each accepts a positive value (integer bytes) or Infinity. The reducer keeps what it allocates until it ends, about 30 megabytes for each million steps.
- Resource exhaustion returns Failure tagged StepLimit, TimeLimit or MemoryLimit. A finite limit cannot decide whether the program would eventually halt.
- The three limits can all be Infinity. Arithmetic has no machine-integer bound. A Church numeral takes steps in proportion to its value, so the lambda method suits small values.


The following options are available:

| | | |
| --- | --- | --- |
| Method | Automatic | Use the direct interpreter or "Lambda" compilation and reduction. |
| "Sharing" | True | Whether the reducer computes an argument once and shares its value. |
| "MaxSteps" | 100000 | Maximum syntax visits or reducer transitions; accepts Infinity. |
| "TimeLimit" | 5 | Seconds per evaluation; accepts Infinity. |
| "MemoryLimit" | 268435456 | Additional bytes per evaluation; accepts Infinity. |

## Basic Examples

Evaluate a small example:

```wl
EvaluateRecursor[RecursorExamples["Factorial"], 6]
```

---

Evaluate the lambda term that the program compiles to:

```wl
EvaluateRecursor[CompileRecursor[RecursorExamples["Factorial"]], 5]
```

## Scope

Evaluate a computation with a natural number beyond machine integer range:

```wl
EvaluateRecursor[Mul[Var, Var], 10^30]
```

---

Apply a lambda term written by hand. A numeral applied to a numeral is a power:

```wl
EvaluateRecursor[\[FormalLambda][\[FormalLambda][1[2]]], {2, 5}]
```

---

Read a term with no inputs as a numeral:

```wl
EvaluateRecursor[\[FormalLambda][\[FormalLambda][2[2[2[1]]]]], {}]
```

---

Give the value with the cost of finding it:

```wl
EvaluateRecursor[RecursorExamples["Fibonacci"], 10, All, Method -> "Lambda"]
```

## Options

Compare the two execution methods on a small program:

```wl
Table[EvaluateRecursor[Mul[Var, Var], 3, Method -> method], {method, {"Interpreter", "Lambda"}}]
```

---

Count the beta reductions of leftmost-outermost reduction, where no value is shared:

```wl
Table[EvaluateRecursor[RecursorExamples["Factorial"], 5, "BetaReductions", Method -> "Lambda", "Sharing" -> sharing], {sharing, {True, False}}]
```

---

Return a structured result when the step budget is exhausted:

```wl
EvaluateRecursor[WhileLoop[Var, Acc, Pred[Acc]], 20, "MaxSteps" -> 10]
```

---

Remove the time and memory limits for a known terminating calculation:

```wl
EvaluateRecursor[RecursorExamples["Factorial"], 10, "TimeLimit" -> Infinity, "MemoryLimit" -> Infinity]
```

## Applications

Compare a computed sequence with an independent reference:

```wl
ListLinePlot[{Table[EvaluateRecursor[RecursorExamples["Fibonacci"], n], {n, 0, 10}], Fibonacci[Range[0,10]]}, DataRange -> {0, 10}, PlotLegends -> {"Recursor", "Reference"}, Frame -> True, FrameLabel -> {"Input", "Output"}, PlotRange -> All ]
```

---

Show residue classes for divisors one through eight:

```wl
ArrayPlot[Table[EvaluateRecursor[Rem[Var,Const[d]], n], {d,1,8}, {n,0,31}], FrameLabel -> {"Divisor", "Input"}, PlotLegends -> Automatic, FrameTicks -> {Range[8], Table[{n+1,n},{n,0,31,4}]} ]
```

---

Compare the steps of the interpreter with the transitions of the reducer in the search for a prime:

```wl
ListLogPlot[Table[EvaluateRecursor[RecursorExamples["Prime"], n, "Steps", Method -> method, "MaxSteps" -> Infinity], {method, {"Interpreter", "Lambda"}}, {n, 0, 8}], DataRange -> {0, 8}, PlotLegends -> {"Interpreter", "Lambda"}, Frame -> True, FrameLabel -> {"Input", "Steps"}]
```

## Possible Issues

A lambda term that does not give a numeral is reported:

```wl
EvaluateRecursor[\[FormalLambda][\[FormalLambda][2]], 3]
```

---

A term with an unbound index is not a closed term:

```wl
Quiet[EvaluateRecursor[\[FormalLambda][2], 3]]
```
