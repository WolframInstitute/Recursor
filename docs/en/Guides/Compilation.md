---
Template: Guide
Name: Compilation
Context: WolframInstitute`Recursor`
Paclet: WolframInstitute/Recursor
URI: WolframInstitute/Recursor/guide/Compilation
Title: Compilation
Description: Compilation tools for computing with natural-number programs
Keywords: [program synthesis, computation, Recursor]
RelatedGuides: [Recursor]
RelatedTutorials: [ProgramsAsWolframFunctions, CheckingTranslationsWithTypeTheory, FormalVerification, VisualizingLambdaCompilation, HaltingAndBudgets, LanguageSemantics, UniversalComputation]
---

## Abstract

Compilation tools for the Recursor natural-number language.

## Functions

- `ToRecursor` translates a counter machine
- `CompileRecursor` gives a closed lambda term
- `NormalizeRecursor` reduces a lambda term or a compiled program to normal form
- `EvaluateRecursor` runs a program or a lambda term on a number
- `FromRecursor` gives the Wolfram Language function of a program
