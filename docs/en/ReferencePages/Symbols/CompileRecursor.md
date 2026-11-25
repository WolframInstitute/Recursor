---
Template: Symbol
Name: CompileRecursor
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/ref/CompileRecursor
RelatedGuides: [Compilation, Recursor]
SeeAlso: [EvaluateRecursor, NormalizeRecursor, RecursorProgramQ]
RelatedTutorials: [VisualizingLambdaCompilation, HaltingAndBudgets]
---

## Usage

<code>[CompileRecursor]()[*program*]</code> gives a closed lambda term that maps the Church numeral of an input to the Church numeral of the value of the program.

<!-- #| annotation: This API operates on Recursor syntax and its declared evaluation semantics; standard plotting and arithmetic remain built-in operations. -->

## Details & Options

- Abstraction uses the protected formal symbol \[FormalLambda]. Variables are one-based de Bruijn indices. Application is represented by f[a].
- EvaluateRecursor and NormalizeRecursor take the term in place of the program. The Wolfram/Lambda paclet reads it as well.
- Sums, products, successors, predecessors and zero tests of values are the usual terms on Church numerals: Succ[Var] is \[FormalLambda][\[FormalLambda][\[FormalLambda][2[3[2][1]]]]] and Mul[Var, Var] is \[FormalLambda][\[FormalLambda][2[2[1]]]]. An Iter whose step uses Acc once is the count applied to the step.
- Every other construct is computed in the order of the interpreter and hands its result on as a numeral built from successors. A later use of the result costs its value and does not repeat the computation, under any reduction order that finds normal forms, with or without sharing.
- A computation that does not end keeps the term from having a normal form: both operands of an operation, the count and the start of a loop and a bound value are computed even when the result does not need them. Ifz computes only the selected branch.
- Monus, Half, Rem and Quot take a number of beta reductions in proportion to their operands. CGet walks the list of earlier values. WhileLoop is a function applied to itself.
- A constant up to 32 is its Church numeral written out. A larger constant is a term of the same value built from its decimal digits, so that the term stays small: Const[271129] has 101 leaves.
- No external Lambda paclet or notebook definitions are needed.

## Basic Examples

Compile the successor:

```wl
CompileRecursor[Succ[Var]]
```

---

Compile squaring, which gives the smallest lambda term that squares a Church numeral:

```wl
CompileRecursor[Mul[Var, Var]]
```

## Scope

Compile a loop. The count is applied to the step, as a Church numeral applies a function:

```wl
CompileRecursor[RecursorExamples["PowerOfTwo"]]
```

---

Run a compiled term on a number:

```wl
EvaluateRecursor[CompileRecursor[RecursorExamples["Fibonacci"]], 12]
```

---

Apply a compiled term to a Church numeral and reduce it to its normal form:

```wl
NormalizeRecursor[CompileRecursor[Mul[Var, Succ[Var]]][\[FormalLambda][\[FormalLambda][2[2[1]]]]]]
```

## Applications

Measure compiled expression sizes:

```wl
BarChart[LeafCount[CompileRecursor[#]] & /@ {Var,Succ[Var],Mul[Var,Var],WhileLoop[Var,Acc,Pred[Acc]]}, ChartLabels->{"Input","Successor","Square","Countdown"}, Frame->True, FrameLabel->{None,"Lambda leaves"} ]
```

---

Compare the two evaluation methods on a small square:

```wl
ListLinePlot[Table[EvaluateRecursor[Mul[Var,Var],n,Method->method], {method,{"Interpreter","Lambda"}},{n,0,4}], DataRange->{0,4}, PlotLegends->{"Interpreter","Lambda"}, Frame->True, FrameLabel->{"Input","Output"} ]
```

---

Count the beta reductions that compiled programs take without sharing, as leftmost-outermost reduction does them:

```wl
ListLogPlot[Table[EvaluateRecursor[CompileRecursor[RecursorExamples[name]], n, "BetaReductions", "Sharing" -> False, "MaxSteps" -> Infinity], {name, {"Fibonacci", "Factorial", "Prime"}}, {n, 0, 6}], DataRange -> {0, 6}, PlotLegends -> {"Fibonacci", "Factorial", "Prime"}, Frame -> True, FrameLabel -> {"Input", "Beta reductions"}]
```

---

Load the optional Wolfram/Lambda visualization tools:

```wl
Needs["Wolfram`Lambda`"]
```

Draw the lambda structure directly:

```wl
LambdaTree[CompileRecursor[Succ[Var]]]
```

Reduce a compiled term on a numeral with the tools of that paclet:

```wl
FromChurchNumeral[BetaReduce[CompileRecursor[RecursorExamples["Factorial"]][ChurchNumeral[4]]]]
```

## Properties and Relations

A compiled program has the values of the program:

```wl
Table[EvaluateRecursor[CompileRecursor[RecursorExamples["Prime"]], n] === EvaluateRecursor[RecursorExamples["Prime"], n], {n, 0, 5}]
```

---

A term that is one direct combination is its own normal form:

```wl
NormalizeRecursor[Add[Var, Var]] === CompileRecursor[Add[Var, Var]]
```
