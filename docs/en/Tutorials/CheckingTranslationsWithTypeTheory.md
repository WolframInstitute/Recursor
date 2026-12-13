---
Template: TechNote
Name: CheckingTranslationsWithTypeTheory
Title: Checking Translations with TypeTheory
Description: Read the functions of programs as definitions of type theory, compute them in its kernel and prove what they compute
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/tutorial/CheckingTranslationsWithTypeTheory
Keywords: [type theory, TypeTheory, proof, induction, primitive recursion, termination, Gauss, Collatz]
RelatedGuides: [Compilation, Recursor]
RelatedTutorials: [ProgramsAsWolframFunctions, FormalVerification, LanguageSemantics]
---

## Two readings of one function

FromRecursor writes a program as a Wolfram Language function. The
Wolfram Language evaluates that function as code.
[TypeTheory](https://www.wolframcloud.com/obj/wolframinstitute/TypeTheory)
reads the same code as a definition of type theory, which a small kernel
checks. A function it reads as a definition is total: it has a value at every
natural number. A theorem it proves about the function holds at every natural
number, not at the inputs tried.

TypeTheory is a paclet of its own. Install it once with
`PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory"]]`.
It reads definitions with the kernel compiler, which installs with
`PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/nikm/DeployedResources/Paclet/Wolfram/KernelCompiler"]]`.

Load TypeTheory:

```wl
Needs["WolframInstitute`TypeTheory`"]
```

Take the environment of number theory. It has the integers, Factorial, Prime,
the digits of a number and theorems about them, all checked by the kernel:

```wl
numberTheory = TypeTheoryEnvironment["NumberTheory"]
```

## A loop is a recursion on the natural numbers

The factorial program is a Rec loop. Its literal function, as the definition
of a named function of a natural number:

```wl
FromRecursor[RecursorExamples["Factorial"], factorialLoop, Method -> "Literal"]
```

Make the definition:

```wl
ReleaseHold[FromRecursor[RecursorExamples["Factorial"], factorialLoop, Method -> "Literal"]]
```

TypeTheoryFormalize reads it. The Fold over Range[n] becomes the recursor of
the natural numbers, ℕ_rec, which starts from 1 and multiplies by each index:

```wl
factorialDefinition = TypeTheoryFormalize[factorialLoop, numberTheory]
```

Add the definition to the environment:

```wl
loops = TypeTheoryEnvironment[numberTheory, factorialDefinition]
```

Its type says that it is a function from the natural numbers to the natural
numbers, defined at every input:

```wl
TypeTheoryType[TypeTheoryTerm[factorialLoop, loops]]
```

The kernel computes it, as the Wolfram Language does:

```wl
TypeTheoryExpression[NormalForm[TypeTheoryTerm[factorialLoop[10], loops]]]
```

The bounded loops Iter and Rec are the recursion that type theory is built on,
so a program made of them reads as a total function. A course-of-values
recursion reads where its function is a closed form or a named function, as
below; TypeTheory does not yet read the Fold over an association that keeps
its values.

## A rewrite is a theorem

The default method writes the loop as a factorial:

```wl
FromRecursor[RecursorExamples["Factorial"]]
```

That the two agree at every natural number is a theorem. The proof is by
induction on n: at 0 both are 1, and at k + 1 both multiply their value at k
by k + 1:

```wl
factorialProof = TypeTheoryProof[ForAll[{Typed[n, Naturals]}, factorialLoop[n] == n!], loops, {"Introduce"[n], "Induction"[n], "RewriteRepeated"[factorialLoop, Factorial], "Introduce"[k, ih], "RewriteRepeated"[factorialLoop, Factorial], "PolynomialReduce"}]
```

The tactics only build the proof. The kernel checks the finished term, which
rests on no axiom:

```wl
TypeTheoryAxiomClosure[factorialProof]
```

## Formulas for programs found from terms

SynthesizeRecursor finds a program from the first terms of a sequence, and
FromRecursor gives its formula. TypeTheory proves the formula for every n.

Synthesize the triangular numbers from sixteen terms:

```wl
triangular = SynthesizeRecursor[Table[n (n + 1)/2, {n, 0, 15}]]
```

The function of the program is Gauss's formula:

```wl
FromRecursor[triangular["Program"]]
```

Define the loop the program runs:

```wl
ReleaseHold[FromRecursor[triangular["Program"], triangularLoop, Method -> "Literal"]]
```

Add it to the environment:

```wl
loops = TypeTheoryEnvironment[loops, TypeTheoryFormalize[triangularLoop, loops]]
```

Prove Gauss's formula for it, multiplied by 2 so that no division is needed:

```wl
TypeTheoryProof[ForAll[{Typed[n, Naturals]}, 2 triangularLoop[n] == n (n + 1)], loops, {"Introduce"[n], "Induction"[n], "RewriteRepeated"[triangularLoop], "Introduce"[k, ih], "RewriteRepeated"[triangularLoop], "PolynomialReduce"}]
```

Synthesize the Mersenne numbers. The program doubles and adds 1 at each step:

```wl
mersenne = SynthesizeRecursor[2^Range[0, 15] - 1]
```

Its function:

```wl
FromRecursor[mersenne["Program"]]
```

Define the loop:

```wl
ReleaseHold[FromRecursor[mersenne["Program"], mersenneLoop, Method -> "Literal"]]
```

Add it to the environment:

```wl
loops = TypeTheoryEnvironment[loops, TypeTheoryFormalize[mersenneLoop, loops]]
```

Prove that one more than the loop is a power of 2:

```wl
TypeTheoryProof[ForAll[{Typed[n, Naturals]}, mersenneLoop[n] + 1 == 2^n], loops, {"Introduce"[n], "Induction"[n], "RewriteRepeated"[mersenneLoop, Power], "Introduce"[k, ih], "RewriteRepeated"[mersenneLoop, Power], "PolynomialReduce"}]
```

A loop that adds 2 i + 1 at each index is a sum of odd numbers. Its function
is the square:

```wl
FromRecursor[Rec[Var, Const[0], Add[Acc, Add[Idx, Succ[Idx]]]]]
```

Define the loop:

```wl
ReleaseHold[FromRecursor[Rec[Var, Const[0], Add[Acc, Add[Idx, Succ[Idx]]]], oddSum, Method -> "Literal"]]
```

Add it to the environment:

```wl
loops = TypeTheoryEnvironment[loops, TypeTheoryFormalize[oddSum, loops]]
```

Prove that the sum of the first n odd numbers is n²:

```wl
TypeTheoryProof[ForAll[{Typed[n, Naturals]}, oddSum[n] == n^2], loops, {"Introduce"[n], "Induction"[n], "RewriteRepeated"[oddSum], "Introduce"[k, ih], "RewriteRepeated"[oddSum], "PolynomialReduce"}]
```

## Named functions

Where the default method finds a built-in function, the definition is a call
of the environment's function of that name. The Fibonacci program is a
course-of-values recursion, and its function is Fibonacci:

```wl
FromRecursor[RecursorExamples["Fibonacci"]]
```

Define it:

```wl
ReleaseHold[FromRecursor[RecursorExamples["Fibonacci"], fibonacci]]
```

Add it to the environment:

```wl
loops = TypeTheoryEnvironment[loops, TypeTheoryFormalize[fibonacci, loops]]
```

Compute the 50th Fibonacci number in the kernel:

```wl
TypeTheoryExpression[NormalForm[TypeTheoryTerm[fibonacci[50], loops]]]
```

The same holds of the Catalan numbers, the primes, the number of divisors and
the sums of digits. A function that gives the kind of declaration TypeTheory
reads a program's function as:

```wl
declarationOf[program_] := (ReleaseHold[FromRecursor[program, readProgram]]; Head[Last[TypeTheoryFormalize[readProgram, loops]]])
```

Each of their functions is a definition:

```wl
AssociationMap[declarationOf[RecursorExamples[#]] &, {"Catalan", "Prime", "DivisorCount", "DigitSum", "PopulationCount"}]
```

## Loops that must be proved to stop

A WhileLoop has no bound on its turns, so a definition must show that it
stops. TypeTheory reads a loop as a recursion on fuel where it proves that a
natural number decreases at each turn. Halving decreases until 0:

```wl
FromRecursor[WhileLoop[Var, Acc, Half[Acc]]]
```

Define the loop:

```wl
ReleaseHold[FromRecursor[WhileLoop[Var, Acc, Half[Acc]], halving]]
```

Read it and add it to the environment:

```wl
loops = TypeTheoryEnvironment[loops, TypeTheoryFormalize[halving, loops]]
```

It is a definition, of the type ℕ → ℕ:

```wl
TypeTheoryType[TypeTheoryTerm[halving, loops]]
```

The 3n + 1 problem counts the steps that n takes to reach 1. The program
searches for the least k at which the k-th iterate of the step is 1:

```wl
collatz = WhileLoop[Const[0], Let[Iter[Acc, Var, Ifz[Rem[Acc, Const[2]], Half[Acc], Succ[Mul[Const[3], Acc]]]], Add[Monus[Var, Const[1]], Monus[Const[1], Var]]], Succ[Acc]]
```

Its function:

```wl
FromRecursor[collatz]
```

Define it:

```wl
ReleaseHold[FromRecursor[collatz, collatzSteps]]
```

No natural number decreases at each turn of the search, so the function is
not read as a definition. It is declared as an axiom that the Wolfram Language
computes. Add it to the environment:

```wl
loops = TypeTheoryEnvironment[loops, TypeTheoryFormalize[collatzSteps, loops]]
```

Its type says only that it takes an expression to an expression, where the
halving loop had the type ℕ → ℕ:

```wl
TypeTheoryType[TypeTheoryTerm[collatzSteps, loops]]
```

That the search stops at every n from 1 on is the Collatz conjecture.

## What is checked

Iter and Rec read as recursion on the natural numbers, so their functions are
total by construction, and a rewrite of the translator is a theorem with a
checked proof. A WhileLoop reads as a definition only with a proof that it
stops. The
reading is of the Wolfram Language code: that this code computes what the
program computes is the translator's construction, which the tests compare with
the interpreter on random programs. The tutorial
[Checking Recursor with Lean](paclet:WolframInstitute/Recursor/tutorial/FormalVerification)
proves properties of the language itself.
