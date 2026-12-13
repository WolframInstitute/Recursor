---
Template: Symbol
Name: FromRecursor
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/ref/FromRecursor
RelatedGuides: [Compilation, Recursor]
SeeAlso: [EvaluateRecursor, CompileRecursor, SynthesizeRecursor, FormatRecursor]
RelatedTutorials: [ProgramsAsWolframFunctions, CheckingTranslationsWithTypeTheory, SynthesizingSequences]
---

## Usage

<code>[FromRecursor]()[*program*]</code> gives the Wolfram Language function of a closed program.

<code>[FromRecursor]()[*program*, *f*]</code> gives the definition of a function *f* with the same values.

<!-- #| annotation: This API operates on Recursor syntax and its declared evaluation semantics; standard plotting and arithmetic remain built-in operations. -->

## Details & Options

- The function has the value of the program at every natural number, and does not finish where the program does not. Its body is held, so it shows as written until it is applied.
- Iter becomes Nest, Rec becomes Fold over Range, WhileLoop becomes NestWhile, and Let becomes With or the value itself. CoRec keeps its values in an association, which Lookup reads with the default 0, as CGet does.
- With `Method -> Automatic`, loops that add, multiply or count become Sum, Product and Count, tests for zero become comparisons, and loops and recursions become closed forms and built-in functions such as Factorial, Prime, PrimePi, DivisorSigma, Fibonacci and CatalanNumber.
- Each rewrite is an identity at every natural number. A closed form that the system finds is kept only when it satisfies the recurrence of the loop it replaces, and a built-in function only where it is defined, so DivisorSigma keeps the value at 0 apart.
- Truncated subtraction is Max[a − b, 0]. Rem[a, 0] is a and Quot[a, 0] is 0, so a divisor that may be zero keeps a test.
- A part of the program that may not finish is evaluated wherever the program evaluates it, even where its value is not needed.
- The function is not limited by the budgets of [EvaluateRecursor](). A loop count of 2^63 or more is beyond what Nest and Range iterate: Nest stays unevaluated, and a Fold or Count over the Range that stays unevaluated gives a value that is not the program's. The program takes at least that many steps there and cannot be run either.
- <code>[FromRecursor]()[*program*, *f*]</code> gives `HoldComplete[f[n_Integer?NonNegative] := body]`. [ReleaseHold]() makes the definition.
- Variable names such as n, i and a are symbols of the current context.

| | | |
| --- | --- | --- |
| Method | Automatic | Automatic, or "Literal" to keep the structure of the program |

## Basic Examples

Translate the factorial program:

```wl
FromRecursor[RecursorExamples["Factorial"]]
```

Apply the function:

```wl
FromRecursor[RecursorExamples["Factorial"]][20]
```

## Scope

A course-of-values recursion is recognized as the Fibonacci numbers:

```wl
FromRecursor[RecursorExamples["Fibonacci"]]
```

---

A search for the numbers with exactly two divisors is recognized as the primes:

```wl
FromRecursor[RecursorExamples["Prime"]]
```

---

The number of divisors is DivisorSigma, with the value of the program at 0:

```wl
FromRecursor[RecursorExamples["DivisorCount"]]
```

---

A WhileLoop becomes NestWhile:

```wl
FromRecursor[RecursorExamples["Countdown"]]
```

---

Give the definition of a named function:

```wl
FromRecursor[RecursorExamples["Catalan"], catalan]
```

Make the definition:

```wl
ReleaseHold[FromRecursor[RecursorExamples["Catalan"], catalan]]
```

Use it:

```wl
catalan /@ Range[0, 10]
```

## Options

### Method

Keep the structure of the program:

```wl
FromRecursor[RecursorExamples["Factorial"], Method -> "Literal"]
```

A course-of-values recursion keeps its values in an association:

```wl
FromRecursor[RecursorExamples["DigitSum"], Method -> "Literal"]
```

## Applications

Translate a synthesized program:

```wl
FromRecursor[SynthesizeRecursor[Table[n (n + 1)/2, {n, 0, 15}]]["Program"]]
```

---

Find what a synthesized program computes beyond its examples. Forty-one terms of the digit sum give a program that adds the last digit to the rest of the number:

```wl
FromRecursor[SynthesizeRecursor[Table[Total[IntegerDigits[n]], {n, 0, 40}]]["Program"]]
```

---

Plot the time to count the divisors of n with the interpreter and with the literal function, which runs the same loop:

```wl
With[{function = FromRecursor[RecursorExamples["DivisorCount"], Method -> "Literal"], inputs = 2^Range[4, 14]}, ListLogLogPlot[{Table[{n, First[AbsoluteTiming[EvaluateRecursor[RecursorExamples["DivisorCount"], n, "MaxSteps" -> Infinity]]]}, {n, inputs}], Table[{n, First[AbsoluteTiming[function[n]]]}, {n, inputs}]}, Joined -> True, PlotLegends -> {"Interpreter", "Function"}, Frame -> True, FrameLabel -> {"n", "Seconds"}]]
```

## Properties and Relations

The literal and the rewritten functions have the same values:

```wl
With[{program = RecursorExamples["Catalan"]}, FromRecursor[program] /@ Range[0, 30] === FromRecursor[program, Method -> "Literal"] /@ Range[0, 30]]
```

---

The function has the values of [EvaluateRecursor]():

```wl
With[{program = RecursorExamples["PopulationCount"]}, FromRecursor[program] /@ Range[0, 100] === Table[EvaluateRecursor[program, n], {n, 0, 100}]]
```

## Possible Issues

A program that does not finish has a function that does not finish:

```wl
TimeConstrained[FromRecursor[RecursorExamples["Nonterminating"]][0], 1]
```
