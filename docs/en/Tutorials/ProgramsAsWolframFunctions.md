---
Template: TechNote
Name: ProgramsAsWolframFunctions
Title: Recursor Programs as Wolfram Language Functions
Description: Write any program as the Wolfram Language function it computes, from loops to closed forms and named functions
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/tutorial/ProgramsAsWolframFunctions
Keywords: [translation, FromRecursor, OEIS, closed form, Fibonacci, Catalan numbers, primes, Collatz, 3n + 1]
RelatedGuides: [Compilation, Recursor, Synthesis]
RelatedTutorials: [CheckingTranslationsWithTypeTheory, LanguageSemantics, SynthesizingSequences]
---

## A program and its function

A Recursor program is a small expression in a language of a dozen
constructs: successor, a few kinds of arithmetic, a test for zero, and loops.
It computes a function of a natural number. FromRecursor writes that
function in the Wolfram Language, as FromDigits gives the number of a list of
digits. The function has the program's value at every input, not only at the
inputs tried, and where it can, it is the function a person would write.

Draw the program that computes factorials:

```wl
RecursorProgramTree[RecursorExamples["Factorial"]]
```

Its function:

```wl
FromRecursor[RecursorExamples["Factorial"]]
```

The loop itself is a Fold over the range from 1 to n, which multiplies the
accumulator a by each index i. `Method -> "Literal"` keeps it:

```wl
FromRecursor[RecursorExamples["Factorial"], Method -> "Literal"]
```

Apply the function to 100:

```wl
FromRecursor[RecursorExamples["Factorial"]][100]
```

## One construct, one Wolfram Language form

The literal translation follows the program construct by construct. Each
form evaluates as the construct does, including where the program does not
finish:

| Recursor | Wolfram Language |
| --- | --- |
| Succ[x], Pred[x], Half[x] | x + 1, Max[x − 1, 0], Quotient[x, 2] |
| Add, Mul, Monus | x + y, x y, Max[x − y, 0] |
| Rem, Quot | Mod and Quotient, with a test where the divisor may be 0 |
| Ifz[c, z, p] | If[c == 0, z, p] |
| Let[v, b] | With[{m = v}, b], or v written where b reads it |
| Iter[c, b, s] | Nest[Function[a, s], b, c] |
| Rec[c, b, s] | Fold[Function[{a, i}, s], b, Range[c]], where Idx is i − 1 |
| CoRec[c, s] | a Fold over Range[0, c] that keeps an association of the values so far |
| WhileLoop[b, c, s] | NestWhile[Function[a, s], b, Function[a, c != 0]] |

A course-of-values recursion keeps its earlier values in an association. Its
function reads index j with Lookup[s, j, 0], which gives 0 where j has no value
yet, as CGet does, and an index known to be earlier as s[j]:

```wl
FromRecursor[RecursorExamples["DigitSum"], Method -> "Literal"]
```

The default method then rewrites loops that add, multiply or count as Sum,
Product and Count, recurrences and products as closed forms, and searches as
built-in functions. The digit sum is a recursion on the number with its last
digit removed:

```wl
FromRecursor[RecursorExamples["DigitSum"]]
```

## Famous sequences

The example programs compute sequences of the OEIS. Their functions are the
ones in the Wolfram Language:

```wl
Grid[Prepend[KeyValueMap[{#1, RecursorNodeCount[#2], FromRecursor[#2]} &, <|"Factorials, A000142" -> RecursorExamples["Factorial"], "Powers of 2, A000079" -> RecursorExamples["PowerOfTwo"], "Fibonacci numbers, A000045" -> RecursorExamples["Fibonacci"], "Catalan numbers, A000108" -> RecursorExamples["Catalan"], "Primes, A000040" -> RecursorExamples["Prime"], "Number of divisors, A000005" -> RecursorExamples["DivisorCount"], "Binary weight, A000120" -> RecursorExamples["PopulationCount"], "Digit sum, A007953" -> RecursorExamples["DigitSum"]|>], {"Sequence", "Nodes", "Function"}]]
```

The prime program is the largest. It steps through the numbers and stops at
each one with exactly two divisors, which it counts with another loop:

```wl
RecursorProgramTree[RecursorExamples["Prime"]]
```

The literal function shows the search: from one past each prime, NestWhile
steps up until the count of divisors is 2. The default method recognizes the
count of two divisors as PrimeQ, the stepping up to a prime as NextPrime, and
the whole search as Prime:

```wl
FromRecursor[RecursorExamples["Prime"], Method -> "Literal"]
```

The number of divisors is 0 at 0, where DivisorSigma has no value, so the
function keeps that case apart:

```wl
FromRecursor[RecursorExamples["DivisorCount"]]
```

## From terms to formulas

SynthesizeRecursor finds a program from the first terms of a sequence. Its
function says what the program computes, as a formula where there is one.

Synthesize the triangular numbers from sixteen terms:

```wl
triangular = SynthesizeRecursor[Table[n (n + 1)/2, {n, 0, 15}]]
```

The program adds the indices from 1 to n. Its function is Gauss's formula:

```wl
FromRecursor[triangular["Program"]]
```

The closed form is kept only after it is checked: it is 0 at n = 0, and the
difference of consecutive values is the term the loop adds, as a symbolic
identity. So it equals the loop at every n.

Synthesize the Catalan numbers. The search finds a loop of quotients, all of
them exact:

```wl
catalan = SynthesizeRecursor[CatalanNumber[Range[0, 15]]]
```

The function names the sequence:

```wl
FromRecursor[catalan["Program"]]
```

More programs found from terms, with their functions:

```wl
Grid[KeyValueMap[{#1, FromRecursor[SynthesizeRecursor[#2]["Program"]]} &, <|"Mersenne numbers" -> 2^Range[0, 15] - 1, "Lucas numbers" -> LucasL[Range[0, 15]], "Jacobsthal numbers" -> Table[(2^n - (-1)^n)/3, {n, 0, 15}], "Central binomial coefficients" -> Table[Binomial[2 n, n], {n, 0, 15}], "Prime counting" -> Table[{n, PrimePi[n]}, {n, 1, 40}]|>]]
```

## What a program computes beyond its terms

A program that fits the terms it was given need not be their rule. Synthesize
a program from 41 digit sums:

```wl
digits = SynthesizeRecursor[Table[Total[IntegerDigits[n]], {n, 0, 40}]]
```

The function shows what the search found: the last digit plus the rest of the
number. That is the digit sum only below 100:

```wl
FromRecursor[digits["Program"]]
```

Compare it with the digit sum beyond the terms it was given:

```wl
ListStepPlot[{FromRecursor[digits["Program"]] /@ Range[0, 200], Table[Total[IntegerDigits[n]], {n, 0, 200}]}, DataRange -> {0, 200}, PlotLegends -> {"Program", "Digit sum"}, Frame -> True, FrameLabel -> {"n", "Value"}]
```

## The 3n + 1 problem

The number of steps that n takes to reach 1, halving where n is even and
taking 3n + 1 where it is odd, is A006577. A program can compute it with a
WhileLoop that tries k = 0, 1, 2, … until the k-th iterate of the step is 1.

The step:

```wl
collatzStep = Ifz[Rem[Acc, Const[2]], Half[Acc], Succ[Mul[Const[3], Acc]]]
```

Monus[x, 1] + Monus[1, x] is zero exactly where x is 1, so the loop runs while
the k-th iterate is not 1:

```wl
collatz = WhileLoop[Const[0], Let[Iter[Acc, Var, collatzStep], Add[Monus[Var, Const[1]], Monus[Const[1], Var]]], Succ[Acc]]
```

Draw it:

```wl
RecursorProgramTree[collatz]
```

Its function is the search, written as a person would write it:

```wl
collatzSteps = FromRecursor[collatz]
```

Plot the number of steps of the first 300 numbers:

```wl
ListPlot[collatzSteps /@ Range[300], DataRange -> {1, 300}, Frame -> True, FrameLabel -> {"n", "Steps to reach 1"}]
```

The interpreter counts every step it takes. Compare its time with the
function's at 27, which takes 111 steps:

```wl
{First[AbsoluteTiming[EvaluateRecursor[collatz, 27]]], First[AbsoluteTiming[collatzSteps[27]]]}
```

Like the program, the function does not finish at 0, whose iterates are all 0:

```wl
TimeConstrained[collatzSteps[0], 1]
```

Whether it finishes at every n from 1 on is the Collatz conjecture.

## Exact at every input

Each construct is written in a form that evaluates as the construct does, and
each rewrite is an identity at every natural number, not a formula fitted to
values. A built-in function is used only where it is defined, which is why the
number of divisors keeps its value at 0 apart. A closed form that the system
finds is kept only when it satisfies the recurrence of the loop it replaces.

Make 200 random programs without WhileLoop:

```wl
programs = BlockRandom[SeedRandom[2026]; Table[RandomRecursor[4, "IncludeWhile" -> False], {200}]];
```

Compare their functions with the interpreter at the inputs from 0 to 20:

```wl
AllTrue[programs, Function[program, FromRecursor[program] /@ Range[0, 20] === Table[EvaluateRecursor[program, n], {n, 0, 20}]]]
```

A part that may not finish is kept where the program evaluates it. Here 0
times a loop that never stops does not become 0:

```wl
FromRecursor[Mul[Const[0], RecursorExamples["Nonterminating"]]]
```

## Checking a function with TypeTheory

[TypeTheory](https://www.wolframcloud.com/obj/wolframinstitute/TypeTheory)
reads Wolfram Language definitions as definitions of type theory, which a
small kernel checks. FromRecursor gives the definition of a named function:

```wl
FromRecursor[RecursorExamples["Factorial"], factorialLoop, Method -> "Literal"]
```

Make the definition:

```wl
ReleaseHold[FromRecursor[RecursorExamples["Factorial"], factorialLoop, Method -> "Literal"]]
```

Load TypeTheory:

```wl
Needs["WolframInstitute`TypeTheory`"]
```

Read the definition in the environment of number theory:

```wl
factorials = TypeTheoryEnvironment[TypeTheoryEnvironment["NumberTheory"], TypeTheoryFormalize[factorialLoop, "NumberTheory"]]
```

The loop is a recursion on the natural numbers, so the function is total, of
the type ℕ → ℕ:

```wl
TypeTheoryType[TypeTheoryTerm[factorialLoop, factorials]]
```

Prove by induction that the loop is the factorial at every natural number,
which is the rewrite the default method made:

```wl
TypeTheoryProof[ForAll[{Typed[n, Naturals]}, factorialLoop[n] == n!], factorials, {"Introduce"[n], "Induction"[n], "RewriteRepeated"[factorialLoop, Factorial], "Introduce"[k, ih], "RewriteRepeated"[factorialLoop, Factorial], "PolynomialReduce"}]
```

The tutorial
[Checking Translations with TypeTheory](paclet:WolframInstitute/Recursor/tutorial/CheckingTranslationsWithTypeTheory)
does this for sums, powers, recurrences and loops that must be proved to stop.
