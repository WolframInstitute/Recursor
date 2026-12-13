---
Template: Guide
Name: Recursor
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/guide/Recursor
Title: Recursor
Description: Recursor tools for computing with natural-number programs
Keywords: [program synthesis, computation, Recursor]
RelatedGuides: [Compilation, Evaluation, Evolution, Language, Synthesis, Visualization]
RelatedTutorials: [ProgramsAsWolframFunctions, CheckingTranslationsWithTypeTheory, FormalVerification, EvolvingLambdaExpressions, VisualizingLambdaCompilation, ArithmeticPatterns, EvolutionaryExperiments, MeasuringOEISSequenceDiscovery, EvolvingPrograms, HaltingAndBudgets, LanguageSemantics, MigratingNotebooks, SynthesizingSequences, UniversalComputation]
---

## Abstract

Recursor is a natural-number language for program synthesis and evolutionary
experiments. It supports unbounded WhileLoop iteration.
Programs have explicit lexical binding and compile to closed lambda terms.
A deterministic synthesizer finds programs from the terms of a sequence.

## Functions

### [Language](paclet:WolframInstitute/Recursor/guide/Language)

- `RecursorExpressionQ` check expression syntax
- `RecursorProgramQ` check syntax and lexical closure
- `ParseRecursor` read portable source text
- `FormatRecursor` serialize a program

### [Evaluation](paclet:WolframInstitute/Recursor/guide/Evaluation)

- `EvaluateRecursor` compute the natural-number result of a program or a lambda term under explicit budgets
- `RecursorExamples` select named example programs

### [Compilation](paclet:WolframInstitute/Recursor/guide/Compilation)

- `ToRecursor` translate a counter machine into DSL syntax
- `CompileRecursor` construct a closed lambda term
- `NormalizeRecursor` reduce a lambda term or a compiled program to normal form
- `FromRecursor` give the Wolfram Language function of a program, with the same values at every input

### [Evolution](paclet:WolframInstitute/Recursor/guide/Evolution)

- `RandomRecursor` generate closed programs
- `MutateRecursor` replace a subtree within its scope
- `CrossoverRecursor` exchange scope-compatible subtrees
- `SimplifyRecursor` simplify with partial computations in mind
- `ScoreRecursor` count exact matches on examples
- `EvolveRecursor` evolve a population against training data

### [Synthesis](paclet:WolframInstitute/Recursor/guide/Synthesis)

- `SynthesizeRecursor` find a program from examples and test it on held-out ones

### [Visualization](paclet:WolframInstitute/Recursor/guide/Visualization)

- `RecursorProgramTree` inspect syntax
- `RecursorEvolutionPlot` compare fitness over generations
- `RecursorGenealogyGraph` inspect recorded parent-child relationships

### External libraries and proofs

- `SetupRecursor` open the library installer
- `RecursorLibraries` inspect external libraries and their status
- `InstallRecursorLibraries` install LeanLink, mathlib or Lambda
- `CheckRecursorProofs` build and check the packaged Lean proofs
