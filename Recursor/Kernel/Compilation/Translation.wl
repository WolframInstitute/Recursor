(* ::Package:: *)

(* ::Section:: *)
(*PackageExported*)

PackageExported[FromRecursor]

(* ::Section:: *)
(*PackageScoped*)

PackageScoped[{literalTranslation, readableTranslation, translationName}]

(* ::Section:: *)
(*Usage Messages*)

FromRecursor::usage = "FromRecursor[program] gives the Wolfram Language function of a closed Recursor program: at each natural number it \
gives the value of the program, and where the program does not finish, it does not finish.\n\
FromRecursor[program, f] gives the definition of a function f with the same values, in HoldComplete.\n\
Method -> \"Literal\" keeps the structure of the program. The default writes loops as sums, products, counts, closed forms and known functions \
wherever that is an identity, so that the function is the same for every input."

$nameLetters::usage = "$nameLetters gives, for each kind of name in a translation, the letters its names are written with: \"Input\", \
\"Accumulator\", \"Index\" and \"History\"."

$nameContext::usage = "$nameContext is the context of the symbols that stand for the names of a translation while it is built: the private \
context of this file, which no evaluation puts on the context path."

displayName::usage = "displayName[symbol] gives the name that a name symbol is written with in the caller's context, such as \"a\" for the first \
accumulator and \"a1\" for the fifth, or None for a symbol that is no name."

$translationFacts::usage = "$translationFacts is the list of facts that the rewriting of a translation proves its conditions from: that each name of \
a number stands for a natural number. It is set with Block for one rewriting."

quietly::usage = "quietly[expression] evaluates expression without the messages that Simplify, Reduce and arithmetic issue while a translation is \
built, for a part that a rewrite then drops or a statement that cannot be proved."

$candidateHypergeometric::usage = "$candidateHypergeometric lists the integer-valued functions of a natural number, each 1 at 0, that a loop of \
quotients or a product may compute: for each, the function that checks it and the function that writes it in a translation."

translationName::usage = "translationName[kind, depth] gives the symbol for the depth-th name of a kind, whose name, such as recursorAccumulator1, \
names no symbol a reader types. It is written n, m, p, q for inputs, a, b, c, d for accumulators, i, j, k, l for indices and s, t, u, v for \
histories, then the same letters numbered from 1."

symbolDepth::usage = "symbolDepth[symbol, kind] gives the depth of the name symbol among the names of a kind, or 0 when it is not one of them."

nameDepth::usage = "nameDepth[expression, kind] gives the greatest depth of a name of the kind in expression, or 0 when it has none."

nameSymbols::usage = "nameSymbols[expression] gives the symbols of $nameContext in expression."

numberNames::usage = "numberNames[expression] gives the names in expression that stand for numbers: inputs, accumulators and indices."

formulaQ::usage = "formulaQ[expression] gives True when expression is an exact number, a symbol or a compound expression, which is what a \
translation is made of, and False otherwise."

freshName::usage = "freshName[environment, kind] gives the first name of a kind that the enclosing parts of a translation do not use."

deeper::usage = "deeper[environment, kind] gives environment with one more name of the kind in use."

reserving::usage = "reserving[environment, value] gives environment with every name that value uses counted as in use, so that a part translated \
later takes other names."

knowing::usage = "knowing[environment, facts] gives environment with the list facts added to what is known of its names."

naturalFacts::usage = "naturalFacts[name] gives the facts that name stands for a natural number."

boundFacts::usage = "boundFacts[index, last] gives the fact that index is at most last, when last is small enough to reason with, and no facts \
otherwise."

equalityFacts::usage = "equalityFacts[name, value] gives the fact that name equals value, when value is small enough to reason with, and no facts \
otherwise."

relevantFacts::usage = "relevantFacts[statement, facts] gives the facts that share a name with statement, directly or through other facts."

provedQ::usage = "provedQ[statement, facts] gives True when Simplify proves statement from the facts that share names with it, within a short time, \
and False otherwise."

factProvedQ::usage = "factProvedQ[statement] gives True when statement follows from $translationFacts, and False otherwise."

divergentQ::usage = "divergentQ[source] gives True when the Recursor expression source has a WhileLoop, the one construct that may not finish, and \
False otherwise."

finiteQ::usage = "finiteQ[expression] gives True when the translated expression has no NestWhile, so that evaluating it always finishes, and False \
otherwise."

keepingOperands::usage = "keepingOperands[value, inactive, operands, sources] gives value, or the inactive form when value has lost an operand whose \
source may not finish."

monusForm::usage = "monusForm[minuend, subtrahend, environment] gives the translation of a truncated subtraction, without Max when the difference is \
known to be nonnegative."

remainderForm::usage = "remainderForm[dividend, divisor, environment] gives the translation of Rem, without a test for a zero divisor when the \
divisor is known to be positive."

quotientForm::usage = "quotientForm[dividend, divisor, environment, divergent] gives the translation of Quot, without a test for a zero divisor when \
the divisor is known to be positive. divergent is True when the dividend may not finish, which a zero divisor must still evaluate."

inputUses::usage = "inputUses[expression] gives the number of places where the Recursor expression reads the input of its scope."

substitutableQ::usage = "substitutableQ[value, bound, body, method] gives True when the translation bound of the Let value can be written into the \
body wherever it reads the input, and False when the Let becomes a With."

boundBody::usage = "boundBody[bound, body, environment] gives the With that evaluates bound once and translates body with a new input name for it."

earlierQ::usage = "earlierQ[position, index, facts] gives True when position is known to be less than index, and False otherwise."

translate::usage = "translate[expression, environment] gives the translation of a Recursor expression, built from the names of $nameContext and \
inactive heads. environment gives the translations bound to \"Input\", \"Accumulator\" and \"Index\", the \"History\" of the enclosing CoRec, the \
\"Depths\" of the names in use, the \"Facts\" known and the \"Method\"."

literalTranslation::usage = "literalTranslation[program, method] gives the translation of a closed program that keeps its structure, with the first \
input name as its input."

iteratedForm::usage = "iteratedForm[head, term, index, times] gives head[term, {index, 1, times}], or the same sum or product from 0 with the index \
moved down by one when that makes the term shorter."

countForm::usage = "countForm[test, index, times] gives the inactive Count of the indices from 1 to times on which test holds, or of those from 0 to \
times - 1 with the index moved down by one when that makes the test shorter."

powerForm::usage = "powerForm[start, factor, times] gives the translation of start multiplied times times by factor. It tests for a zero count \
unless factor is a positive integer."

stepDifference::usage = "stepDifference[step, accumulator] gives the amount that step adds to accumulator, expanded."

addingQ::usage = "addingQ[step, accumulator] gives True when step adds to accumulator an amount that does not depend on it, and False otherwise."

multiplyingQ::usage = "multiplyingQ[step, accumulator] gives True when step multiplies accumulator by a factor that does not depend on it, and False \
otherwise."

affineStepQ::usage = "affineStepQ[step, accumulator] gives True when step multiplies accumulator by an integer of at least 2 and adds a nonzero \
amount that \
does not depend on it, and False otherwise."

affineForm::usage = "affineForm[start, step, accumulator, times] gives the closed form of iterating the affine step times times from start."

seededFold::usage = "seededFold[fold] gives the Fold of a course-of-values recursion with the branches of its step that hold at one first index \
only moved to its initial association, and the branches that never hold from there on dropped."

seedTest::usage = "seedTest[test, index, from] gives \"Never\" when test holds at no index from from on, \"First\" when it holds there at from only, \
and None otherwise, as Reduce decides over the integers for a test of polynomials."

polynomialTestQ::usage = "polynomialTestQ[test] gives True when test is made of equations and inequalities between polynomials with integer \
coefficients in the names of a translation, and False otherwise."

recurrenceForm::usage = "recurrenceForm[body, history, index, seeds, from, last] gives the closed form at last of the linear recurrence with \
constant coefficients that body reads from history, with the initial values seeds, or None when RSolve gives none that is checked and simple."

recurrenceTerms::usage = "recurrenceTerms[body, history, index] gives the pairs {lag, coefficient} of the earlier values that body adds, or None \
when \
body is not a sum of integer multiples of earlier values."

recurrenceSolution::usage = "recurrenceSolution[terms, index, seeds, last] gives the closed form at last of the recurrence whose pairs {lag, \
coefficient} are terms and whose initial values are the rules seeds, when RSolve gives one that is simple and checked, and None otherwise."

simpleClosedQ::usage = "simpleClosedQ[expression] gives True when a closed form is written with integers, powers and named integer functions only, \
and False otherwise."

closedSum::usage = "closedSum[sum] gives the closed form of an inactive sum or product, when the system finds one that is simple, shorter and \
checked to satisfy the recurrence of the sum, and the sum itself otherwise."

namedProduct::usage = "namedProduct[product] gives the named function that an inactive product from 1 equals, checked by its recurrence, or the \
product itself."

hypergeometricForm::usage = "hypergeometricForm[start, numerator, denominator, accumulator, index, times] gives start times the named function \
whose ratio from one index to the next is numerator over denominator, checked by its recurrence, or None."

ratioFunction::usage = "ratioFunction[ratio, index] gives the pair of $candidateHypergeometric whose function has the ratio ratio at each index \
from 1, or None."

primeForm::usage = "primeForm[start, times] gives the translation of the search for the times-th prime from start, with the value at a zero count \
apart unless the count is known to be positive."

divisorForm::usage = "divisorForm[function, number] gives function, a divisor function of a positive number, with the value 0 where number is \
0, unless number is known to be positive."

digitSumForm::usage = "digitSumForm[number, base] gives the sum of the digits of number in base."

balancedRelation::usage = "balancedRelation[difference, relation] gives relation[difference, 0] written with the integer of difference on the right."

rewriteAll::usage = "rewriteAll[expression, rules] applies rules to all parts of expression, heads included, until nothing changes, at most twelve \
times."

slotForm::usage = "slotForm[expression] gives expression with each one-argument inactive function that has no inner function written with a slot."

nameRule::usage = "nameRule[symbol] gives a rule that replaces a name symbol by the symbol of its display name in the current context."

functionCode::usage = "functionCode[input, body] gives the Function of input and a translation, with active heads and the symbols of the caller's \
context."

translationBody::usage = "translationBody[program, method] gives the translation of program for the method Automatic or \"Literal\", with slots in \
its one-argument functions, or a Failure for another method."

definitionCode::usage = "definitionCode[function, input, body] gives the delayed definition of function at a natural number, in HoldComplete, with \
active heads and the symbols of the caller's context."

$loopRules::usage = "$loopRules lists the rules that rewrite loops of a translation as sums, products, counts, powers and closed forms of affine \
steps, and that move the initial values of a course-of-values recursion to its initial association."

$comparisonRules::usage = "$comparisonRules lists the rules that rewrite tests for zero in a translation as comparisons and tests of divisibility."

$primeRules::usage = "$primeRules lists the rules that rewrite counts of divisors and searches for primes as PrimeQ, CompositeQ, PrimePi, NextPrime \
and Prime."

$divisorRules::usage = "$divisorRules lists the rules that rewrite counts and sums of divisors as DivisorSigma, and products of indices as Factorial."

$closedFormRules::usage = "$closedFormRules lists the rules that rewrite sums, products and recursions as closed forms and named functions."

$cleanupRules::usage = "$cleanupRules lists the rules that join nested quotients and decide tests that the facts settle."

readableTranslation::usage = "readableTranslation[base] gives the rewritten form of the literal translation base with the least readabilityCost. \
Each rule is an identity for the natural numbers its names stand for, so every form has the values of base."

readabilityCost::usage = "readabilityCost[expression] gives the size of a translation with each loop, sum, product, count, With and Lookup weighted \
as twelve leaves, so that a closed form is preferred to a loop of the same size."

boundNames::usage = "boundNames[expression] gives the names that expression binds: the parameters of its functions, the indices of its sums, \
products and counts, and the names of its With."

agreeingAtQ::usage = "agreeingAtQ[special, general, name, value] gives True when the two branches, free of inactive heads, have the same value \
where name is value, and False otherwise."

inlinableQ::usage = "inlinableQ[name, value, body] gives True when value can be written for name in body without a binder of body capturing a name \
of \
value, and False otherwise."

firstCounted::usage = "firstCounted[test] gives the count, 0, 1 or a Boole, that the first index of a count adds, with test decided from the facts \
where they settle it."

(* ::Section:: *)
(*Function Definitions*)

Options[FromRecursor] = {Method -> Automatic}

(* ::Subsection:: *)
(*Names and facts*)

(* The translation is built from symbols of a context of its own and inactive heads, so nothing runs while it is put
   together. Each binder takes the next name of its kind, so no name is bound twice where one binder is inside another:
   Sum and Count, which the rewrites make of loops, scope their index dynamically. *)
$nameLetters = <|"Input" -> {"n", "m", "p", "q"}, "Accumulator" -> {"a", "b", "c", "d"}, "Index" -> {"i", "j", "k", "l"}, "History" -> {"s", "t", "u", "v"}|>

(* The names live in the private context of this file under names of their own. A context of the paclet that an
   evaluation puts on its path would otherwise make n, a or i of the reader's code those of a translation. *)
$nameContext = Context[$nameLetters]

$translationFacts = {}

SetAttributes[quietly, HoldFirst]
(* allow BarePattern: the argument is held code of any form, evaluated here *)
quietly[expression_] := Quiet[
	expression,
	{Simplify::cas, Simplify::infd, Reduce::ratnz, Reduce::nsmet, Reduce::useq, Reduce::fexp, Mod::indet, Quotient::indet, Quotient::infy, Power::infy, Power::indet, Infinity::indet}
]

$candidateHypergeometric = {
	{Factorial, Function[count, Inactive[Factorial][count]]},
	{CatalanNumber, Function[count, Inactive[CatalanNumber][count]]},
	{Function[count, Binomial[2 count, count]], Function[count, Inactive[Binomial][2 count, count]]},
	{Function[count, (2 count)!], Function[count, Inactive[Factorial][2 count]]}
}

translationName[kind_String, depth_Integer?Positive] := Symbol[$nameContext <> "recursor" <> kind <> IntegerString[depth]]

symbolDepth[symbol_Symbol, kind_String] := If[Context[symbol] === $nameContext,
	Replace[StringCases[SymbolName[symbol], StartOfString ~~ "recursor" ~~ kind ~~ depth : DigitCharacter .. ~~ EndOfString :> FromDigits[depth]], {{depth_Integer} :> depth, _ -> 0}],
	0
]

displayName[symbol_Symbol] := Module[{kind = SelectFirst[Keys[$nameLetters], Function[name, symbolDepth[symbol, name] > 0], None], letters, depth},
	If[kind === None,
		None,
		letters = $nameLetters[kind];
		depth = symbolDepth[symbol, kind];
		letters[[Mod[depth - 1, Length[letters]] + 1]] <> If[depth > Length[letters], IntegerString[Quotient[depth - 1, Length[letters]]], ""]
	]
]

nameSymbols[expression_?formulaQ] := Union[Cases[
	expression,
	symbol_Symbol /; Context[symbol] === $nameContext && StringStartsQ[SymbolName[symbol], "recursor"],
	{0, Infinity},
	Heads -> True
]]

nameDepth[expression_?formulaQ, kind_String] := Max[0, Map[Function[symbol, symbolDepth[symbol, kind]], nameSymbols[expression]]]

numberNames[expression_?formulaQ] := Select[nameSymbols[expression], Function[symbol, symbolDepth[symbol, "History"] === 0]]

formulaQ[_Integer | _Rational | _Symbol | _[___]] := True
formulaQ[___] := False

freshName[environment_Association, kind_String] := translationName[kind, environment["Depths"][kind] + 1]

deeper[environment_Association, kind_String] := Append[environment, "Depths" -> Append[environment["Depths"], kind -> environment["Depths"][kind] + 1]]

(* A value written into a body may hold names of its own loops; the loops of the body take names after them. *)
reserving[environment_Association, value_?formulaQ] := Append[
	environment,
	"Depths" -> Association[KeyValueMap[Function[{kind, depth}, kind -> Max[depth, nameDepth[value, kind]]], environment["Depths"]]]
]

knowing[environment_Association, facts_List] := Append[environment, "Facts" -> Join[environment["Facts"], facts]]

naturalFacts[name_Symbol] := {Element[name, Integers], name >= 0}

boundFacts[index_Symbol, last_?formulaQ] := If[LeafCount[last] <= 24 && FreeQ[last, _Inactive], {index <= last}, {}]

equalityFacts[name_Symbol, value_?formulaQ] := If[LeafCount[value] <= 24 && FreeQ[value, _Inactive], {name == value}, {}]

relevantFacts[statement_?formulaQ, facts_List] := Module[{symbols},
	symbols = FixedPoint[
		Function[known, Union[known, nameSymbols[Select[facts, Function[fact, IntersectingQ[nameSymbols[fact], known]]]]]],
		nameSymbols[statement]
	];
	Select[facts, Function[fact, IntersectingQ[nameSymbols[fact], symbols]]]
]

(* Simplify warns of facts that contradict each other, as they do in a branch that cannot be taken. A statement too
   large to decide quickly is not proved, so the translation does not depend on how fast the machine is. *)
provedQ[statement_?formulaQ, facts_List] := Module[{assumptions = relevantFacts[statement, facts]},
	And[
		LeafCount[statement] <= 80,
		LeafCount[assumptions] <= 600,
		TrueQ[quietly[TimeConstrained[Simplify[statement, assumptions], 2, False]]]
	]
]

factProvedQ[statement_?formulaQ] := provedQ[statement, $translationFacts]

(* ::Subsection:: *)
(*Strict evaluation*)

(* Every construct of the language but WhileLoop finishes. A part whose source has none can be dropped or moved by a
   rewrite; a part that may not finish must still be evaluated wherever the program evaluates it. *)
divergentQ[source_?formulaQ] := !FreeQ[source, WhileLoop]

finiteQ[expression_?formulaQ] := FreeQ[expression, Inactive[NestWhile]]

(* Plus, Times and Max simplify as they are built: 0 x is 0 and Max[x - x, 0] is 0. An operand that may not finish and
   that its operation drops would make the function finish where the program does not. Such an operation stays inactive,
   and the function evaluates the operand. *)
keepingOperands[value_?formulaQ, inactive_?formulaQ, operands_List, sources_List] := If[
	AnyTrue[Range[Length[sources]], Function[position, divergentQ[sources[[position]]] && FreeQ[value, operands[[position]]]]],
	inactive,
	value
]

monusForm[minuend_?formulaQ, 0, _Association] := minuend
monusForm[minuend_Integer, subtrahend_Integer, _Association] := Max[minuend - subtrahend, 0]
monusForm[minuend_?formulaQ, subtrahend_?formulaQ, environment_Association] :=
	If[provedQ[minuend - subtrahend >= 0, environment["Facts"]], minuend - subtrahend, Max[minuend - subtrahend, 0]]

(* Rem[a, 0] is a and Quot[a, 0] is zero; a divisor known to be positive needs no test. A dividend that may not finish
   is evaluated by a zero divisor too, so Quot keeps it there as 0 times the dividend. *)
remainderForm[dividend_?formulaQ, 0, _Association] := dividend
remainderForm[dividend_?formulaQ, divisor_?formulaQ, environment_Association] := If[
	IntegerQ[divisor] || provedQ[divisor >= 1, environment["Facts"]],
	Mod[dividend, divisor],
	Inactive[If][divisor == 0, dividend, Mod[dividend, divisor]]
]

quotientForm[dividend_?formulaQ, 0, _Association, divergent : (True | False)] := If[divergent, Inactive[Times][0, dividend], 0]
quotientForm[dividend_?formulaQ, divisor_?formulaQ, environment_Association, divergent : (True | False)] := If[
	IntegerQ[divisor] || provedQ[divisor >= 1, environment["Facts"]],
	Quotient[dividend, divisor],
	Inactive[If][divisor == 0, If[divergent, Inactive[Times][0, dividend], 0], Quotient[dividend, divisor]]
]

(* ::Subsection:: *)
(*Literal translation*)

inputUses[Var] := 1
inputUses[Let[value_, _]] := inputUses[value]
inputUses[expression : _[__]] := Total[Map[inputUses, Apply[List, expression]]]
inputUses[_] := 0

(* A Let of a value that may not finish is a With, which evaluates the value as the program does, even where the body
   never reads it. So is a Let of a loop in the literal translation. Otherwise the value is written where the body reads
   it, unless that would repeat a large value many times. *)
substitutableQ[value_?formulaQ, bound_?formulaQ, body_?formulaQ, method : (Automatic | "Literal")] := Or[
	MatchQ[bound, _Integer | _Symbol],
	And[
		!divergentQ[value],
		If[method === "Literal", FreeQ[bound, _Inactive], inputUses[body] <= 1 || LeafCount[bound] * inputUses[body] <= 64]
	]
]

boundBody[bound_?formulaQ, body_?formulaQ, environment_Association] := Module[{input = freshName[environment, "Input"]},
	Inactive[With][
		{Inactive[Set][input, bound]},
		translate[body, knowing[deeper[Append[environment, "Input" -> input], "Input"], Join[naturalFacts[input], equalityFacts[input, bound]]]]
	]
]

earlierQ[Quotient[index_Symbol, divisor_Integer], index_Symbol, facts_List] := divisor >= 2 && provedQ[index >= 1, facts]
earlierQ[position_?formulaQ, index_Symbol, facts_List] := provedQ[position < index, facts]

translate[Var, environment_Association] := environment["Input"]
translate[Acc, environment_Association] := environment["Accumulator"]
translate[Idx, environment_Association] := environment["Index"]
translate[Const[value_Integer], _Association] := value
translate[Succ[operand_], environment_Association] := translate[operand, environment] + 1
translate[Pred[operand_], environment_Association] := monusForm[translate[operand, environment], 1, environment]
translate[Half[operand_], environment_Association] := Quotient[translate[operand, environment], 2]

translate[Add[left_, right_], environment_Association] := Module[{operands = Map[Function[part, translate[part, environment]], {left, right}]},
	keepingOperands[Apply[Plus, operands], Apply[Inactive[Plus], operands], operands, {left, right}]
]

translate[Mul[left_, right_], environment_Association] := Module[{operands = Map[Function[part, translate[part, environment]], {left, right}]},
	keepingOperands[Apply[Times, operands], Apply[Inactive[Times], operands], operands, {left, right}]
]

translate[Monus[left_, right_], environment_Association] := Module[{operands = Map[Function[part, translate[part, environment]], {left, right}]},
	keepingOperands[monusForm[First[operands], Last[operands], environment], Inactive[Max][Apply[Inactive[Subtract], operands], 0], operands, {left, right}]
]

translate[Rem[left_, right_], environment_Association] := Module[{operands = Map[Function[part, translate[part, environment]], {left, right}]},
	keepingOperands[
		remainderForm[First[operands], Last[operands], environment],
		Inactive[If][Last[operands] == 0, First[operands], Apply[Inactive[Mod], operands]],
		operands,
		{left, right}
	]
]

translate[Quot[left_, right_], environment_Association] := Module[{operands = Map[Function[part, translate[part, environment]], {left, right}]},
	keepingOperands[
		quotientForm[First[operands], Last[operands], environment, divergentQ[left]],
		Inactive[If][Last[operands] == 0, Inactive[Times][0, First[operands]], Apply[Inactive[Quotient], operands]],
		operands,
		{left, right}
	]
]

translate[Let[value_, body_], environment_Association] := Module[{bound = translate[value, environment]},
	If[substitutableQ[value, bound, body, environment["Method"]],
		translate[body, reserving[Append[environment, "Input" -> bound], bound]],
		boundBody[bound, body, environment]
	]
]

translate[Ifz[condition_, zero_, positive_], environment_Association] := Module[{test = translate[condition, environment]},
	If[IntegerQ[test],
		translate[If[test === 0, zero, positive], environment],
		Inactive[If][test == 0, translate[zero, knowing[environment, {test == 0}]], translate[positive, knowing[environment, {test >= 1}]]]
	]
]

translate[Iter[count_, base_, step_], environment_Association] := Module[{accumulator = freshName[environment, "Accumulator"], times, start, inner},
	times = translate[count, environment];
	start = translate[base, environment];
	inner = knowing[deeper[Append[environment, "Accumulator" -> accumulator], "Accumulator"], naturalFacts[accumulator]];
	Inactive[Nest][Inactive[Function][accumulator, translate[step, inner]], start, times]
]

(* Rec counts its index from 0. The Fold runs over Range[times], from 1, so the index of the program is i - 1: the
   Fold of a range from 1 is the recursion on the natural numbers that a reader and the type theory read it as. *)
translate[Rec[count_, base_, step_], environment_Association] := Module[{
	accumulator = freshName[environment, "Accumulator"], index = freshName[environment, "Index"], times, start, inner
},
	times = translate[count, environment];
	start = translate[base, environment];
	inner = knowing[
		deeper[deeper[Join[environment, <|"Accumulator" -> accumulator, "Index" -> index - 1|>], "Accumulator"], "Index"],
		Join[naturalFacts[accumulator], {Element[index, Integers], index >= 1}, boundFacts[index, times]]
	];
	Inactive[Fold][Inactive[Function][{accumulator, index}, translate[step, inner]], start, Inactive[Range][times]]
]

(* A course-of-values recursion keeps its values in an association from each index to its value. CGet reads zero at an
   index that has none yet, which is Lookup with the default 0, and a known earlier index directly. *)
translate[CoRec[count_, step_], environment_Association] := Module[{
	history = freshName[environment, "History"], index = freshName[environment, "Index"], last, inner
},
	last = translate[count, environment];
	inner = knowing[
		deeper[deeper[Join[environment, <|"Index" -> index, "History" -> <|"Symbol" -> history, "Index" -> index|>|>], "History"], "Index"],
		Join[naturalFacts[index], boundFacts[index, last]]
	];
	Inactive[Fold][
		Inactive[Function][{history, index}, Inactive[Append][history, Rule[index, translate[step, inner]]]],
		Inactive[Association][],
		Inactive[Range][0, last]
	][last]
]

translate[CGet[argument_], environment_Association] := Module[{position = translate[argument, environment], history = environment["History"]},
	If[provedQ[position >= 0, environment["Facts"]] && earlierQ[position, history["Index"], environment["Facts"]],
		history["Symbol"][position],
		Inactive[Lookup][history["Symbol"], position, 0]
	]
]

(* The step of a WhileLoop runs only where its condition is not zero, which the step may use. *)
translate[WhileLoop[base_, condition_, step_], environment_Association] := Module[{
	accumulator = freshName[environment, "Accumulator"], start, inner, test
},
	start = translate[base, environment];
	inner = knowing[deeper[Append[environment, "Accumulator" -> accumulator], "Accumulator"], naturalFacts[accumulator]];
	test = translate[condition, inner];
	Inactive[NestWhile][
		Inactive[Function][accumulator, translate[step, knowing[inner, If[LeafCount[test] <= 24 && FreeQ[test, _Inactive], {test >= 1}, {}]]]],
		start,
		Inactive[Function][accumulator, test != 0]
	]
]

(* The translation follows the nesting of the program, which the language bounds; the bound needs more than the
   default recursion limit. *)
literalTranslation[program_?RecursorProgramQ, method : (Automatic | "Literal")] := Module[{input = translationName["Input", 1]},
	Block[{$RecursionLimit = Max[$RecursionLimit, 8192]},
		translate[program, <|
			"Input" -> input, "Method" -> method, "Depths" -> <|"Input" -> 1, "Accumulator" -> 0, "Index" -> 0, "History" -> 0|>,
			"Facts" -> naturalFacts[input]
		|>]
	]
]

(* ::Subsection:: *)
(*Loops as sums, products and closed forms*)

iteratedForm[head : Inactive[Sum | Product], term_?formulaQ, index_Symbol, times_?formulaQ] := Module[{moved = Expand[ReplaceAll[term, index -> index + 1]]},
	If[LeafCount[moved] < LeafCount[term], head[moved, {index, 0, times - 1}], head[term, {index, 1, times}]]
]

countForm[test_?formulaQ, index_Symbol, times_?formulaQ] := Module[{moved = ReplaceAll[test, index -> index + 1]},
	If[LeafCount[moved] < LeafCount[test],
		Inactive[Count][Inactive[Range][0, times - 1], Inactive[Condition][Inactive[Pattern][index, Blank[]], moved]],
		Inactive[Count][Inactive[Range][times], Inactive[Condition][Inactive[Pattern][index, Blank[]], test]]
	]
]

powerForm[start_?formulaQ, factor_?formulaQ, times_?formulaQ] :=
	If[IntegerQ[factor] && factor > 0, start * factor ^ times, Inactive[If][times == 0, start, start * factor ^ times]]

stepDifference[step_?formulaQ, accumulator_Symbol] := Expand[step - accumulator]

addingQ[step_?formulaQ, accumulator_Symbol] := FreeQ[stepDifference[step, accumulator], accumulator]

multiplyingQ[step_?formulaQ, accumulator_Symbol] := step =!= 0 && FreeQ[Cancel[step / accumulator], accumulator]

affineStepQ[step_?formulaQ, accumulator_Symbol] := Module[{factor = Coefficient[Expand[step], accumulator]},
	And[
		IntegerQ[factor],
		factor >= 2,
		FreeQ[Expand[step - factor accumulator], accumulator],
		Expand[step - factor accumulator] =!= 0,
		finiteQ[step]
	]
]

(* x -> p x + q, iterated t times from x0, is p^t x0 + q (p^t - 1)/(p - 1), an integer for an integer p of at least 2. *)
affineForm[start_?formulaQ, step_?formulaQ, accumulator_Symbol, times_?formulaQ] := Module[{factor = Coefficient[Expand[step], accumulator], offset},
	offset = Expand[step - factor accumulator];
	start * factor ^ times + offset * (factor ^ times - 1) / (factor - 1)
]

(* Reduce is exact on polynomial equations and inequalities over the integers. With Mod, Quotient or an inactive head it
   may transform the system by rules that are only generically correct, so such a test is left as it is. *)
polynomialTestQ[test_?formulaQ] := And[
	AllTrue[
		Level[test, {-1}, Heads -> True],
		Function[part, Or[
			IntegerQ[part],
			MemberQ[{Plus, Times, Power, Equal, Unequal, Less, LessEqual, Greater, GreaterEqual, And, Or, Not, True, False}, part],
			MatchQ[part, _Symbol] && nameSymbols[part] === {part}
		]]
	],
	FreeQ[test, Power[_, Except[_Integer?NonNegative]]]
]

seedTest[test_?formulaQ, index_Symbol, from_Integer] := Module[{solution},
	solution = If[polynomialTestQ[test], quietly[TimeConstrained[Reduce[test && index >= from, index, Integers], 2, $TimedOut]], None];
	Which[
		solution === False, "Never",
		solution === (index == from), "First",
		True, None
	]
]

(* A branch of the step that holds at the first index left only, with a value of its own, is that index's initial
   value. A branch that holds at no index from there on is never taken, and its test can be dropped where evaluating it
   always finishes. *)
seededFold[
	Inactive[Fold][
		Inactive[Function][{history_Symbol, index_Symbol}, Inactive[Append][history_Symbol, Rule[index_Symbol, Inactive[If][test_, value_, rest_]]]],
		seeds : Inactive[Association][___Rule],
		Inactive[Range][from_Integer, last_]
	]
] /; finiteQ[test] := Module[{kind = seedTest[test, index, from]},
	Which[
		kind === "Never",
			Inactive[Fold][Inactive[Function][{history, index}, Inactive[Append][history, Rule[index, rest]]], seeds, Inactive[Range][from, last]],
		kind === "First" && FreeQ[value, history | index] && finiteQ[value],
			Inactive[Fold][Inactive[Function][{history, index}, Inactive[Append][history, Rule[index, rest]]], Append[seeds, from -> value], Inactive[Range][from + 1, last]],
		True,
			None
	]
]
seededFold[_?formulaQ] := None

$loopRules = {
	(* a loop whose step does not read its index iterates the step *)
	RuleDelayed[
		Condition[Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, step_], start_, Inactive[Range][times_]], FreeQ[step, index]],
		Inactive[Nest][Inactive[Function][accumulator, step], start, times]
	],
	(* steps that add, multiply, count or add under a condition *)
	RuleDelayed[
		Condition[
			Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, step_], start_, Inactive[Range][times_]],
			addingQ[step, accumulator] && finiteQ[{start, times}]
		],
		start + iteratedForm[Inactive[Sum], stepDifference[step, accumulator], index, times]
	],
	RuleDelayed[
		Condition[
			Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, step_], start_, Inactive[Range][times_]],
			multiplyingQ[step, accumulator] && finiteQ[{start, times}]
		],
		start * iteratedForm[Inactive[Product], Cancel[step / accumulator], index, times]
	],
	RuleDelayed[
		Condition[
			Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, Inactive[If][test_, counted_, accumulator_Symbol]], start_, Inactive[Range][times_]],
			stepDifference[counted, accumulator] === 1 && FreeQ[test, accumulator] && finiteQ[{start, times}]
		],
		start + countForm[test, index, times]
	],
	RuleDelayed[
		Condition[
			Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, Inactive[If][test_, accumulator_Symbol, counted_]], start_, Inactive[Range][times_]],
			stepDifference[counted, accumulator] === 1 && FreeQ[test, accumulator] && finiteQ[{start, times}]
		],
		start + countForm[Inactive[Not][test], index, times]
	],
	RuleDelayed[
		Condition[
			Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, Inactive[If][test_, added_, accumulator_Symbol]], start_, Inactive[Range][times_]],
			addingQ[added, accumulator] && FreeQ[test, accumulator] && finiteQ[{start, times}]
		],
		start + iteratedForm[Inactive[Sum], Inactive[If][test, stepDifference[added, accumulator], 0], index, times]
	],
	(* a step that ignores the accumulator gives its value at the last index, where the steps before it finish *)
	RuleDelayed[
		Condition[
			Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, step_], start_, Inactive[Range][times_]],
			FreeQ[step, accumulator] && finiteQ[{step, start, times}]
		],
		Inactive[If][times == 0, start, ReplaceAll[step, index -> times]]
	],
	(* iterations that add, multiply or step affinely; a step that may not finish keeps its loop, since a count of 0 never
	   evaluates it *)
	RuleDelayed[
		Condition[
			Inactive[Nest][Inactive[Function][accumulator_Symbol, step_], start_, times_],
			addingQ[step, accumulator] && finiteQ[{step, start, times}]
		],
		start + times * stepDifference[step, accumulator]
	],
	RuleDelayed[
		Condition[
			Inactive[Nest][Inactive[Function][accumulator_Symbol, step_], start_, times_],
			multiplyingQ[step, accumulator] && finiteQ[{step, start, times}]
		],
		powerForm[start, Cancel[step / accumulator], times]
	],
	RuleDelayed[
		Condition[
			Inactive[Nest][Inactive[Function][accumulator_Symbol, step_], start_, times_],
			affineStepQ[step, accumulator] && finiteQ[{start, times}]
		],
		affineForm[start, step, accumulator, times]
	],
	RuleDelayed[
		Condition[
			Inactive[Nest][Inactive[Function][accumulator_Symbol, step_], start_, times_],
			FreeQ[step, accumulator] && finiteQ[{step, start, times}]
		],
		Inactive[If][times == 0, start, step]
	],
	(* initial values of a course-of-values recursion *)
	RuleDelayed[
		fold : Inactive[Fold][
			Inactive[Function][{_Symbol, _Symbol}, Inactive[Append][_Symbol, Rule[_Symbol, Inactive[If][_, _, _]]]],
			Inactive[Association][___Rule],
			Inactive[Range][_Integer, _]
		],
		Replace[seededFold[fold], None -> fold]
	],
	(* a value that always finishes can be written where its body reads it *)
	RuleDelayed[
		Condition[Inactive[With][{Inactive[Set][name_Symbol, value_]}, body_], finiteQ[value] && inlinableQ[name, value, body]],
		ReplaceAll[body, name -> value]
	],
	(* a branch inside a branch with the same test takes the outer test's side *)
	Inactive[If][test_, then_, Inactive[If][test_, _, else_]] :> Inactive[If][test, then, else],
	Inactive[If][test_, Inactive[If][test_, then_, _], else_] :> Inactive[If][test, then, else],
	(* a branch that agrees with the other at the one value its test picks is not needed *)
	RuleDelayed[
		Condition[Inactive[If][name_Symbol == value_Integer, special_, general_], finiteQ[{special, general}] && agreeingAtQ[special, general, name, value]],
		general
	],
	(* one iteration is the step at the start *)
	RuleDelayed[
		Condition[Inactive[Nest][Inactive[Function][accumulator_Symbol, step_], start_, 1], inlinableQ[accumulator, start, step]],
		ReplaceAll[step, accumulator -> start]
	],
	(* a recursion that reads no earlier value has the value of its step *)
	RuleDelayed[
		Condition[
			Inactive[Fold][
				Inactive[Function][{history_Symbol, index_Symbol}, Inactive[Append][history_Symbol, Rule[index_Symbol, body_]]],
				Inactive[Association][],
				Inactive[Range][0, last_]
			][last_],
			FreeQ[body, history | index] && finiteQ[{body, last}]
		],
		body
	],
	(* a test that the translation or a rewrite has decided keeps one branch *)
	Inactive[If][True, kept_, _] :> kept,
	Inactive[If][False, _, kept_] :> kept,
	Inactive[Sum][0, _] :> 0,
	Inactive[Product][1, _] :> 1
}

boundNames[expression_?formulaQ] := Union[
	Flatten[Cases[expression, Inactive[Function][parameters_, _] :> parameters, {0, Infinity}, Heads -> True]],
	Cases[expression, Inactive[Pattern][name_Symbol, _] :> name, {0, Infinity}, Heads -> True],
	Cases[expression, Inactive[Sum | Product][_, {name_Symbol, __}] :> name, {0, Infinity}, Heads -> True],
	Cases[expression, Inactive[With][{Inactive[Set][name_Symbol, _]}, _] :> name, {0, Infinity}, Heads -> True]
]

agreeingAtQ[special_?formulaQ, general_?formulaQ, name_Symbol, value_Integer] := And[
	FreeQ[{special, general}, _Inactive],
	TrueQ[quietly[TimeConstrained[Simplify[ReplaceAll[special, name -> value] == ReplaceAll[general, name -> value]], 2, False]]]
]

(* Sum and Count scope their index dynamically, so a value goes into a body only where no binder of the body has one
   of its names. *)
inlinableQ[name_Symbol, value_?formulaQ, body_?formulaQ] := Intersection[nameSymbols[value], DeleteCases[boundNames[body], name]] === {}

(* ::Subsection:: *)
(*Comparisons*)

(* The difference compared with zero, written with its integer on the right. *)
balancedRelation[difference_?formulaQ, relation_Symbol] := Module[{constant, rest},
	constant = Replace[difference, {Plus[integer_Integer, ___] :> integer, _ -> 0}];
	rest = difference - constant;
	If[MatchQ[rest, Times[_?Negative, __]],
		Replace[relation, {LessEqual -> GreaterEqual, Greater -> Less}][-rest, constant],
		relation[rest, -constant]
	]
]

(* Each rule is an identity of tests on integers. Mod appears only where its divisor is known to be positive. *)
$comparisonRules = {
	RuleDelayed[Condition[Max[difference_, 0] + Max[opposite_, 0] == 0, Expand[difference + opposite] === 0], balancedRelation[difference, Equal]],
	RuleDelayed[Condition[Max[difference_, 0] + Max[opposite_, 0] != 0, Expand[difference + opposite] === 0], balancedRelation[difference, Unequal]],
	(Max[difference_, 0] == 0) :> balancedRelation[difference, LessEqual],
	(Max[difference_, 0] != 0) :> balancedRelation[difference, Greater],
	(Inactive[If][test_, 1, 0] == 0) :> Inactive[Not][test],
	(Inactive[If][test_, 1, 0] != 0) :> test,
	(Inactive[If][test_, 0, 1] == 0) :> test,
	(Inactive[If][test_, 0, 1] != 0) :> Inactive[Not][test],
	Inactive[Not][left_ == right_] :> (left != right),
	Inactive[Not][left_ != right_] :> (left == right),
	Inactive[Not][Inactive[Not][test_]] :> test,
	RuleDelayed[Condition[difference_ == 0, MatchQ[difference, Plus[_Integer, __]]], balancedRelation[difference, Equal]],
	RuleDelayed[Condition[difference_ != 0, MatchQ[difference, Plus[_Integer, __]]], balancedRelation[difference, Unequal]],
	(relation : Equal | Unequal | Less | LessEqual | Greater | GreaterEqual)[Plus[constant_Integer, terms__], limit_Integer] :> relation[Plus[terms], limit - constant],
	(Mod[dividend_, divisor_] == 0) :> Inactive[Divisible][dividend, divisor],
	(Mod[dividend_, divisor_] != 0) :> Inactive[Not][Inactive[Divisible][dividend, divisor]],
	Inactive[Divisible][dividend_, 2] :> Inactive[EvenQ][dividend],
	Inactive[Not][Inactive[EvenQ][dividend_]] :> Inactive[OddQ][dividend],
	(* the first index of a count from 0, where a remainder by zero is the number itself, counted apart; it is counted only
	   where the range is not empty *)
	RuleDelayed[
		Condition[
			Inactive[Count][
				Inactive[Range][0, last_],
				Inactive[Condition][pattern : Inactive[Pattern][index_Symbol, Blank[]], Inactive[If][index_Symbol == 0, special_, general_] == 0]
			],
			FreeQ[special, index] && finiteQ[{special, last}]
		],
		firstCounted[last >= 0 && special == 0] + Inactive[Count][Inactive[Range][last], Inactive[Condition][pattern, general == 0]]
	],
	RuleDelayed[
		Condition[constant_Integer + Max[0, difference_], constant > 0 && MatchQ[difference, Plus[_Integer, __]] && First[difference] === -constant],
		Max[constant, difference + constant]
	]
}

(* ::Subsection:: *)
(*Primes and divisors*)

firstCounted[test_?formulaQ] := Module[{decided = quietly[TimeConstrained[Simplify[test, relevantFacts[test, $translationFacts]], 2, test]]},
	Which[decided === False, 0, decided === True, 1, True, Inactive[Boole][decided]]
]

primeForm[start_Integer, times_?formulaQ] := If[factProvedQ[times >= 1],
	Inactive[Prime][times],
	Inactive[If][times == 0, Max[start - 1, 0], Inactive[Prime][times]]
]

divisorForm[function_?formulaQ, number_?formulaQ] := If[factProvedQ[number >= 1], function, Inactive[If][number >= 1, function, 0]]

(* The divisors of a natural number from 1 to itself: none at 0, two exactly at a prime, three or more at a composite. *)
$primeRules = {
	(Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] == 2) :> Inactive[PrimeQ][number],
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] != 2,
		Inactive[Not][Inactive[PrimeQ][number]]
	],
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] >= 3,
		Inactive[CompositeQ][number]
	],
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] > 2,
		Inactive[CompositeQ][number]
	],
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] < 3,
		Inactive[Not][Inactive[CompositeQ][number]]
	],
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] <= 2,
		Inactive[Not][Inactive[CompositeQ][number]]
	],
	(* the divisors below the number: one exactly at a prime *)
	RuleDelayed[
		Condition[
			Inactive[Count][Inactive[Range][last_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] == 1,
			Expand[last - number] === -1
		],
		Inactive[PrimeQ][number]
	],
	RuleDelayed[
		Condition[
			Inactive[Count][Inactive[Range][last_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]] != 1,
			Expand[last - number] === -1
		],
		Inactive[Not][Inactive[PrimeQ][number]]
	],
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_] | Inactive[Range][0 | 1, number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[PrimeQ][index_Symbol]]],
		Inactive[PrimePi][number]
	],
	(* the least prime from start on, which exists for every start *)
	RuleDelayed[
		Inactive[NestWhile][
			Inactive[Function][variable_Symbol, 1 + variable_Symbol],
			start_,
			Inactive[Function][variable_Symbol, Inactive[Not][Inactive[PrimeQ][variable_Symbol]]]
		],
		Inactive[NextPrime][start - 1]
	],
	(* from a start of at most 2, the t-th step past a prime lands one past the t-th prime *)
	RuleDelayed[
		Condition[
			Max[0, -1 + Inactive[Nest][Inactive[Function][accumulator_Symbol, 1 + Inactive[NextPrime][-1 + accumulator_Symbol]], start_Integer, times_]],
			0 <= start <= 2
		],
		primeForm[start, times]
	]
}

$divisorRules = {
	RuleDelayed[
		Inactive[Count][Inactive[Range][number_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]],
		divisorForm[Inactive[DivisorSigma][0, number], number]
	],
	RuleDelayed[
		Condition[
			Inactive[Count][Inactive[Range][last_], Inactive[Condition][Inactive[Pattern][index_Symbol, Blank[]], Inactive[Divisible][number_, index_Symbol]]],
			Expand[last - number] === -1
		],
		divisorForm[Inactive[DivisorSigma][0, number] - 1, number]
	],
	RuleDelayed[
		Inactive[Sum][Inactive[If][Inactive[Divisible][number_, index_Symbol], index_Symbol, 0], {index_Symbol, 1, number_}],
		divisorForm[Inactive[DivisorSigma][1, number], number]
	],
	RuleDelayed[Condition[Inactive[Product][index_Symbol, {index_Symbol, 1, number_}], factProvedQ[number >= 0]], Inactive[Factorial][number]],
	Inactive[Boole][test_] + Inactive[If][test_, then_, else_] :> Inactive[If][test, then + 1, else],
	RuleDelayed[Condition[Inactive[Boole][number_ == 0] + Inactive[If][number_ >= 1, then_, else_], factProvedQ[number >= 0]], Inactive[If][number >= 1, then, else + 1]]
}

(* ::Subsection:: *)
(*Closed forms*)

simpleClosedQ[expression_?formulaQ] := And[
	FreeQ[expression, Sum | Product | Root | RootSum | DifferenceRoot | Gamma | Pochhammer | PolyGamma | HarmonicNumber | Zeta | Log | Floor | Ceiling],
	FreeQ[expression, Sin | Cos | Tan | Pi | E | Mod | Quotient | ConditionalExpression | Piecewise | _Complex | _Real | _Inactive],
	FreeQ[expression, Power[_, _Rational]]
]

(* A closed form C of the sum of f(i) for i from l to m satisfies C(l - 1) = 0 and C(m) - C(m - 1) = f(m) for every
   integer m, and so equals the sum wherever m >= l - 1, the bounds a loop gives; a product the same with 1 and a
   quotient. The closed form the system finds is kept only where both identities simplify to True. *)
closedSum[iteratedSum : Inactive[head : (Sum | Product)][term_, {index_Symbol, from_Integer, upper_}]] := Module[{bound = Symbol[$nameContext <> "recursorBound"], closed},
	(* the system's closed form is a candidate, computed only to be checked here; its messages are not the caller's *)
	closed = Quiet[TimeConstrained[head[term, {index, from, bound}], 3, Missing["TimedOut"]], All];
	If[
		And[
			FreeQ[term, _Inactive],
			simpleClosedQ[closed],
			quietly[
				If[head === Sum,
					And[
						TrueQ[Simplify[ReplaceAll[closed, bound -> from - 1] == 0]],
						TrueQ[Simplify[closed - ReplaceAll[closed, bound -> bound - 1] == ReplaceAll[term, index -> bound], Element[nameSymbols[{closed, term}], Integers]]]
					],
					And[
						TrueQ[Simplify[ReplaceAll[closed, bound -> from - 1] == 1]],
						TrueQ[Simplify[closed == ReplaceAll[term, index -> bound] * ReplaceAll[closed, bound -> bound - 1], Element[nameSymbols[{closed, term}], Integers]]]
					]
				]
			],
			readabilityCost[ReplaceAll[closed, bound -> upper]] < readabilityCost[iteratedSum]
		],
		ReplaceAll[closed, bound -> upper],
		iteratedSum
	]
]

ratioFunction[ratio_?formulaQ, index_Symbol] := SelectFirst[
	$candidateHypergeometric,
	Function[candidate,
		And[
			First[candidate][0] === 1,
			(* candidate identities, simplified only to be checked; their messages are not the caller's *)
			TrueQ[Quiet[
				TimeConstrained[FullSimplify[FunctionExpand[First[candidate][index] - ratio * First[candidate][index - 1]] == 0, Element[index, Integers] && index >= 1], 3, False],
				All
			]]
		]
	],
	None
]

namedProduct[product : Inactive[Product][ratio_, {index_Symbol, 1, upper_}]] := Module[{candidate = If[FreeQ[ratio, _Inactive], ratioFunction[ratio, index], None]},
	If[candidate === None, product, Last[candidate][upper]]
]

(* A loop a -> Quotient[a p(i), q(i)] from a0 is a0 h(t) where h is integer valued, h(0) = 1 and h(i) q(i) = h(i - 1) p(i):
   by induction each quotient is exact. *)
hypergeometricForm[start_?formulaQ, numerator_?formulaQ, denominator_?formulaQ, accumulator_Symbol, index_Symbol, times_?formulaQ] := Module[{factor, candidate},
	factor = Cancel[numerator / accumulator];
	candidate = If[FreeQ[factor, accumulator] && FreeQ[{factor, denominator}, accumulator | _Inactive], ratioFunction[factor / denominator, index], None];
	If[candidate === None, None, start * Last[candidate][times]]
]

recurrenceTerms[body_?formulaQ, history_Symbol, index_Symbol] := Module[{positions, lags, coefficients},
	positions = Union[Cases[body, history[position_] :> position, {0, Infinity}]];
	lags = Map[Function[position, Expand[index - position]], positions];
	If[positions === {} || !AllTrue[lags, Function[lag, IntegerQ[lag] && lag >= 1]] || LeafCount[body] > 200,
		None,
		coefficients = Map[Function[position, Coefficient[Expand[body], history[position]]], positions];
		If[AllTrue[coefficients, IntegerQ] && Expand[body - Total[coefficients * Map[history, positions]]] === 0, Transpose[{lags, coefficients}], None]
	]
]

recurrenceForm[body_?formulaQ, history_Symbol, index_Symbol, seeds : Inactive[Association][___Rule], from_Integer, last_?formulaQ] := Module[{
	terms = recurrenceTerms[body, history, index], initial = Apply[List, seeds]
},
	If[terms === None || Max[Map[First, terms]] > from || !AllTrue[Map[Last, initial], IntegerQ] || Map[First, initial] =!= Range[0, from - 1] || !finiteQ[last],
		None,
		recurrenceSolution[terms, index, initial, last]
	]
]

recurrenceSolution[terms_List, index_Symbol, seeds : {___Rule}, last_?formulaQ] := Module[{sequence = Symbol[$nameContext <> "recursorSequence"], closed},
	(* the system's solution is a candidate, computed only to be checked here; its messages are not the caller's *)
	closed = Quiet[TimeConstrained[RSolveValue[
		Join[{sequence[index] == Total[Map[Function[term, Last[term] * sequence[index - First[term]]], terms]]}, Map[Function[seed, sequence[First[seed]] == Last[seed]], seeds]],
		sequence[index],
		index
	], 3, Missing["TimedOut"]], All];
	If[
		And[
			simpleClosedQ[closed],
			AllTrue[seeds, Function[seed, TrueQ[Quiet[FullSimplify[ReplaceAll[closed, index -> First[seed]] == Last[seed]], All]]]],
			TrueQ[Quiet[TimeConstrained[FullSimplify[
				closed == Total[Map[Function[term, Last[term] * ReplaceAll[closed, index -> index - First[term]]], terms]],
				Element[index, Integers]
			], 3, False], All]]
		],
		ReplaceAll[closed, index -> last],
		None
	]
]

digitSumForm[number_?formulaQ, 2] := Inactive[DigitCount][number, 2, 1]
digitSumForm[number_?formulaQ, 10] := Inactive[Total][Inactive[IntegerDigits][number]]
digitSumForm[number_?formulaQ, base_Integer] := Inactive[Total][Inactive[IntegerDigits][number, base]]

$closedFormRules = {
	iteratedSum : Inactive[Sum | Product][_, {_Symbol, _Integer, _}] :> closedSum[iteratedSum],
	product : Inactive[Product][_, {_Symbol, 1, _}] :> namedProduct[product],
	RuleDelayed[
		fold : Inactive[Fold][Inactive[Function][{accumulator_Symbol, index_Symbol}, Quotient[numerator_, denominator_]], start_, Inactive[Range][times_]],
		Replace[If[finiteQ[{start, times}], hypergeometricForm[start, numerator, denominator, accumulator, index, times], None], None -> fold]
	],
	(* the sum of the digits: s(0) = 0 and s(i) = s(Quotient[i, b]) + Mod[i, b] *)
	RuleDelayed[
		Condition[
			Inactive[Fold][
				Inactive[Function][
					{history_Symbol, index_Symbol},
					Inactive[Append][history_Symbol, Rule[index_Symbol, history_Symbol[Quotient[index_Symbol, base_Integer]] + Mod[index_Symbol, base_Integer]]]
				],
				Inactive[Association][0 -> 0],
				Inactive[Range][1, last_]
			][last_],
			base >= 2
		],
		digitSumForm[last, base]
	],
	RuleDelayed[
		recursion : Inactive[Fold][
			Inactive[Function][{history_Symbol, index_Symbol}, Inactive[Append][history_Symbol, Rule[index_Symbol, body_]]],
			seeds : Inactive[Association][___Rule],
			Inactive[Range][from_Integer, last_]
		][last_],
		Replace[recurrenceForm[body, history, index, seeds, from, last], None -> recursion]
	]
}

(* ::Subsection:: *)
(*Cleanup*)

$cleanupRules = {
	Quotient[Quotient[dividend_, first_Integer?Positive], second_Integer?Positive] :> Quotient[dividend, first second],
	RuleDelayed[Condition[Inactive[If][test_, then_, _], finiteQ[test] && FreeQ[test, _Inactive] && factProvedQ[test]], then],
	RuleDelayed[Condition[Inactive[If][test_, _, else_], finiteQ[test] && FreeQ[test, _Inactive] && factProvedQ[Not[test]]], else]
}

(* A rewrite can turn a divisor into zero inside a branch whose test then fails; that branch is dropped by the rules for
   If, and the messages of its division are not the caller's. *)
rewriteAll[expression_?formulaQ, rules_List] := quietly[FixedPoint[Function[form, Replace[form, rules, {0, Infinity}, Heads -> True]], expression, 12]]

(* One-argument functions without inner functions are written with slots. *)
slotForm[expression_?formulaQ] :=
	ReplaceRepeated[expression, Inactive[Function][variable_Symbol, body_] /; FreeQ[body, Inactive[Function]] :> Inactive[Function][ReplaceAll[body, variable -> Slot[1]]]]

readabilityCost[expression_?formulaQ] :=
	LeafCount[expression] + 12 * Count[expression, Inactive[Fold | Nest | NestWhile | Sum | Product | Count | With | Lookup], {0, Infinity}, Heads -> True]

readableTranslation[base_?formulaQ] := Module[{stages},
	stages = Block[{$translationFacts = Flatten[Map[naturalFacts, numberNames[base]]]},
		FoldList[
			Function[{form, rules}, rewriteAll[form, rules]],
			base,
			{$loopRules, $comparisonRules, $primeRules, Join[$divisorRules, $comparisonRules], Join[$closedFormRules, $loopRules], $cleanupRules}
		]
	];
	First[MinimalBy[Reverse[stages], readabilityCost]]
]

(* ::Subsection:: *)
(*Function code*)

(* A name becomes the symbol with the same name in the caller's context. *)
nameRule[symbol_Symbol] := Replace[ToExpression[displayName[symbol], InputForm, Hold], Hold[caller_] :> (HoldPattern[symbol] :> caller)]

functionCode[input_Symbol, body_?formulaQ] := Module[{code = ReplaceRepeated[Hold[input, body], Inactive[head_] :> head]},
	Replace[ReplaceAll[code, Map[nameRule, nameSymbols[code]]], Hold[variable_, held_] :> Function[variable, held]]
]

(* The left side is built from the input's name, which has no value, and an inactive head, so that nothing of the
   caller's evaluates; the names become the caller's symbols inside the held code. *)
definitionCode[function_Symbol, input_Symbol, body_?formulaQ] := Module[{code},
	code = ReplaceRepeated[
		Hold[Evaluate[Inactive[SetDelayed][Inactive[function][PatternTest[Construct[Pattern, input, Blank[Integer]], NonNegative]], body]]],
		Inactive[head_] :> head
	];
	Apply[HoldComplete, ReplaceAll[code, Map[nameRule, nameSymbols[code]]]]
]

(* allow BarePattern: ConfirmAssert checks the method, so that any setting gives a Failure *)
translationBody[program_?RecursorProgramQ, method_] := Enclose[
	ConfirmAssert[MemberQ[{Automatic, "Literal"}, method], "Method must be Automatic or \"Literal\"."];
	slotForm[If[method === "Literal", literalTranslation[program, method], readableTranslation[literalTranslation[program, method]]]]
]

FromRecursor[program_?RecursorProgramQ, opts : OptionsPattern[]] := Enclose @ Module[{body},
	body = Confirm[translationBody[program, OptionValue[Method]]];
	functionCode[translationName["Input", 1], body]
]

FromRecursor[program_?RecursorProgramQ, function_Symbol, opts : OptionsPattern[]] := Enclose @ Module[{body},
	body = Confirm[translationBody[program, OptionValue[Method]]];
	definitionCode[function, translationName["Input", 1], body]
]

FromRecursor[___] := invalidArgumentsFailure[FromRecursor]
