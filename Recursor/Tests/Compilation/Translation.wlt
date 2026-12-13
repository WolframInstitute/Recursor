PacletDirectoryLoad[DirectoryName[$TestFileName, 3]]
Needs["WolframInstitute`Recursor`"]

written[function_] := ToString[function, InputForm]

functionsOf[program_] := {FromRecursor[program], FromRecursor[program, Method -> "Literal"]}

(* The values of the interpreter with a budget of steps alone, so that the reference is the same on every machine. *)
referenceValues[program_, inputs_List] := Map[Function[input, EvaluateRecursor[program, input, "MaxSteps" -> 5000000, "TimeLimit" -> Infinity]], inputs]

agrees[program_, inputs_List] := Module[{reference = referenceValues[program, inputs]},
	AllTrue[functionsOf[program], Function[function, MatchQ[function, _Function] && Map[function, inputs] === reference]]
]

unfinishedQ[function_, input_Integer] := TimeConstrained[function[input], 0.5, "Unfinished"] === "Unfinished"

(* The value at each input in order, up to the first on which the interpreter does not finish within its budget. *)
finishedValues[program_] := NestWhile[
	Function[values, Append[values, EvaluateRecursor[program, Length[values], "MaxSteps" -> 100000, "TimeLimit" -> Infinity]]],
	{},
	Function[values, Length[values] <= 12 && (values === {} || IntegerQ[Last[values]])]
]

stopsAlikeQ[program_, function_, input_Integer] := Module[{value = TimeConstrained[function[input], 0.5, "Unfinished"]},
	value === "Unfinished" || value === EvaluateRecursor[program, input, "MaxSteps" -> 5000000, "TimeLimit" -> Infinity]
]

(* The functions agree on the inputs where the interpreter finishes. Where it stops, a function either does not finish
   or gives the value of a longer run. *)
agreesUpToStop[program_] := Module[{functions = functionsOf[program], values = finishedValues[program], finished},
	finished = TakeWhile[values, IntegerQ];
	And[
		AllTrue[functions, Function[function, Map[function, Range[0, Length[finished] - 1]] === finished]],
		Length[finished] === Length[values] || AllTrue[functions, Function[function, stopsAlikeQ[program, function, Length[finished]]]]
	]
]

randomProgram[seed_Integer, while : (True | False)] := BlockRandom[
	SeedRandom[seed];
	RandomRecursor[4, "IncludeWhile" -> while]
]

nonterminating = RecursorExamples["Nonterminating"]

VerificationTest[written[FromRecursor[RecursorExamples["Factorial"]]], "Function[n, n!]", TestID -> "a-product-loop-is-the-factorial"]

VerificationTest[written[FromRecursor[RecursorExamples["PowerOfTwo"]]], "Function[n, 2^n]", TestID -> "an-iterated-product-is-a-power"]

VerificationTest[written[FromRecursor[RecursorExamples["Prime"]]], "Function[n, Prime[1 + n]]", TestID -> "a-search-for-two-divisors-is-the-primes"]

VerificationTest[
	written[FromRecursor[RecursorExamples["DivisorCount"]]],
	"Function[n, If[n >= 1, DivisorSigma[0, n], 0]]",
	TestID -> "a-count-of-divisors-keeps-its-value-at-zero"
]

VerificationTest[written[FromRecursor[RecursorExamples["Fibonacci"]]], "Function[n, Fibonacci[n]]", TestID -> "a-linear-recurrence-is-solved"]

VerificationTest[written[FromRecursor[RecursorExamples["Catalan"]]], "Function[n, CatalanNumber[n]]", TestID -> "a-loop-of-exact-quotients-is-named"]

VerificationTest[
	{written[FromRecursor[RecursorExamples["DigitSum"]]], written[FromRecursor[RecursorExamples["PopulationCount"]]]},
	{"Function[n, Total[IntegerDigits[n]]]", "Function[n, DigitCount[n, 2, 1]]"},
	TestID -> "recursions-on-digits-are-digit-sums"
]

VerificationTest[
	written[FromRecursor[RecursorExamples["Countdown"]]],
	"Function[n, NestWhile[-1 + #1 & , n, #1 != 0 & ]]",
	TestID -> "a-while-loop-is-nestwhile"
]

VerificationTest[
	Map[
		Function[program, written[FromRecursor[program]]],
		{
			Rec[Var, Const[0], Add[Succ[Idx], Acc]],
			Rec[Var, Const[0], Add[Mul[Const[2], Acc], Const[1]]],
			CoRec[Var, Ifz[Idx, Const[2], Ifz[Pred[Idx], Const[1], Add[CGet[Pred[Idx]], CGet[Pred[Pred[Idx]]]]]]],
			Rec[Var, Const[1], Quot[Monus[Mul[Const[4], Mul[Succ[Idx], Acc]], Mul[Const[2], Acc]], Succ[Idx]]],
			Half[Half[Mul[Var, Var]]]
		}
	],
	{
		"Function[n, (n*(1 + n))/2]", "Function[n, -1 + 2^n]", "Function[n, LucasL[n]]", "Function[n, Binomial[2*n, n]]",
		"Function[n, Quotient[n^2, 4]]"
	},
	TestID -> "loops-of-synthesized-programs-have-closed-forms"
]

VerificationTest[
	written[FromRecursor[
		Rec[Succ[Var], Const[0], Ifz[Let[Idx, Let[Rec[Var, Const[0], Ifz[Rem[Var, Idx], Succ[Acc], Acc]], Add[Monus[Var, Const[1]], Monus[Const[1], Var]]]], Succ[Acc], Acc]]
	]],
	"Function[n, PrimePi[n]]",
	TestID -> "a-count-of-primes-is-primepi"
]

VerificationTest[
	written[FromRecursor[RecursorExamples["Factorial"], Method -> "Literal"]],
	"Function[n, Fold[Function[{a, i}, a*i], 1, Range[n]]]",
	TestID -> "literal-keeps-the-structure"
]

VerificationTest[
	written[FromRecursor[RecursorExamples["DigitSum"], Method -> "Literal"]],
	"Function[n, Fold[Function[{s, i}, Append[s, i -> If[i == 0, 0, Mod[i, 10] + s[Quotient[i, 10]]]]], Association[], Range[0, n]][n]]",
	TestID -> "a-course-of-values-recursion-keeps-its-values-in-an-association"
]

VerificationTest[
	written[FromRecursor[Let[Iter[Var, Const[0], Succ[Acc]], Mul[Var, Var]], Method -> "Literal"]],
	"Function[n, With[{m = Nest[1 + #1 & , 0, n]}, m^2]]",
	TestID -> "a-let-of-a-loop-is-a-with"
]

VerificationTest[
	AllTrue[Values[KeyDrop[RecursorExamples[], "Nonterminating"]], Function[program, agrees[program, Range[0, 20]]]],
	True,
	TestID -> "translations-of-the-examples-have-their-values"
]

VerificationTest[
	AllTrue[Range[60], Function[seed, agrees[randomProgram[seed, False], Range[0, 20]]]],
	True,
	TestID -> "translations-of-random-programs-have-their-values"
]

VerificationTest[
	AllTrue[Range[30], Function[seed, agreesUpToStop[randomProgram[seed, True]]]],
	True,
	TestID -> "translations-of-random-programs-with-while-loops-agree-where-they-finish"
]

(* Rewrites of TranslateRecursor that agreed on 24 tested inputs and were wrong beyond them: the search for the t-th prime at
   t = 0, a test of the index that holds again at 13 past the inputs tried, a count from 0 of a number that becomes 0, and
   the divisor count of a number that becomes 0. *)
VerificationTest[
	{
		agrees[RecursorExamples["Prime"] /. Iter[Succ[Var], rest__] :> Iter[Monus[Const[30], Var], rest], {0, 5, 29, 30, 31, 40}],
		agrees[CoRec[Half[Var], Ifz[Rem[Idx, Const[13]], Const[7], Succ[CGet[Pred[Idx]]]]], {0, 1, 24, 26, 27, 52}],
		agrees[Rec[Succ[Var], Const[0], Ifz[Rem[Monus[Const[30], Var], Idx], Succ[Acc], Acc]], {0, 1, 29, 30, 31, 35}],
		agrees[Rec[Monus[Const[30], Var], Const[0], Ifz[Rem[Monus[Const[30], Var], Succ[Idx]], Succ[Acc], Acc]], {0, 23, 29, 30, 31}],
		agrees[RecursorExamples["DivisorCount"], {0, 720, 5040, 100000}]
	},
	{True, True, True, True, True},
	TestID -> "rewrites-hold-at-every-input"
]

VerificationTest[
	{
		agrees[Rec[Var, Const[0], Add[Acc, CoRec[Idx, Add[CGet[Pred[Idx]], Idx]]]], Range[0, 12]],
		agrees[Iter[Const[1], Const[9], CoRec[Const[2], Acc]], {0, 1}],
		agrees[Let[Iter[Var, Const[0], Succ[Succ[Acc]]], Rec[Var, Const[0], Add[Acc, Var]]], Range[0, 10]],
		agrees[CoRec[Var, Iter[Idx, Rem[Rec[Const[1], Const[3], Const[2]], Add[Var, Var]], CoRec[Succ[Idx], Mul[Const[3], Idx]]]], Range[0, 6]]
	},
	{True, True, True, True},
	TestID -> "nested-scopes-keep-their-names"
]

VerificationTest[
	agrees[Nest[Iter[Var, Var, #] &, Succ[Acc], 6], {0, 1, 2}],
	True,
	TestID -> "more-loops-than-letters-take-numbered-names"
]

VerificationTest[
	{FromRecursor[Rem[Const[7], Var]] /@ {0, 1, 2, 5}, FromRecursor[Quot[Const[7], Var]] /@ {0, 1, 2, 5}},
	{{7, 0, 1, 2}, {0, 7, 3, 1}},
	TestID -> "a-zero-divisor-keeps-its-meaning"
]

VerificationTest[FromRecursor[CoRec[Var, Succ[CGet[Idx]]]] /@ Range[0, 4], {1, 1, 1, 1, 1}, TestID -> "reading-a-later-index-gives-zero"]

(* A part that may not finish is evaluated wherever the program evaluates it. *)
VerificationTest[
	{
		unfinishedQ[FromRecursor[Mul[Const[0], nonterminating]], 0],
		unfinishedQ[FromRecursor[Let[nonterminating, Const[5]]], 0],
		unfinishedQ[FromRecursor[Quot[nonterminating, Const[0]]], 0],
		unfinishedQ[FromRecursor[Monus[nonterminating, nonterminating]], 0],
		unfinishedQ[FromRecursor[Rec[Rec[WhileLoop[Const[2], Var, Acc], Add[Var, Var], Iter[Acc, Const[1], Const[1]]], Const[3], Acc]], 1],
		unfinishedQ[FromRecursor[Iter[Var, nonterminating, Const[3]]], 2]
	},
	{True, True, True, True, True, True},
	TestID -> "a-part-that-does-not-finish-is-not-dropped"
]

VerificationTest[
	{FromRecursor[Iter[Var, Const[1], nonterminating]][0], unfinishedQ[FromRecursor[Iter[Var, Const[1], nonterminating]], 1]},
	{1, True},
	TestID -> "a-step-that-does-not-finish-runs-only-when-counted"
]

VerificationTest[
	Block[{definedFactorial},
		ReleaseHold[FromRecursor[RecursorExamples["Factorial"], definedFactorial]];
		{Map[definedFactorial, {0, 5, 10}], definedFactorial[-1]}
	],
	{{1, 120, 3628800}, definedFactorial[-1]},
	TestID -> "the-definition-is-a-function-of-natural-numbers"
]

VerificationTest[
	With[{inputSymbol = Symbol["n"]},
		Block[{inputSymbol = 5}, written[FromRecursor[Mul[Var, Var], squareOf]]]
	],
	"HoldComplete[squareOf[(n_Integer)?NonNegative] := n^2]",
	TestID -> "the-definition-holds-its-names"
]

(* The translation is written with the symbol n of the current context; With puts that symbol into Block. *)
VerificationTest[
	With[{inputSymbol = Symbol["n"]},
		Block[{inputSymbol = 5}, FromRecursor[Mul[Var, Var]][3]]
	],
	9,
	TestID -> "a-value-of-the-variable-does-not-leak"
]

VerificationTest[
	Module[{function = FromRecursor[RecursorExamples["DigitSum"], Method -> "Literal"], before},
		before = Length[Names["Global`*"]];
		Scan[function, ConstantArray[500, 20]];
		Length[Names["Global`*"]] - before
	],
	0,
	TestID -> "a-course-of-values-recursion-leaves-no-symbols"
]

VerificationTest[FailureQ[FromRecursor[Var, Method -> "Shortest"]], True, TestID -> "an-unknown-method-fails"]

VerificationTest[FromRecursor[Acc]["Tag"], "InvalidArguments", {FromRecursor::args}, TestID -> "an-open-expression-is-not-translated"]

VerificationTest[FromRecursor[]["Tag"], "InvalidArguments", {FromRecursor::args}, TestID -> "recursorfunction-invalid-arguments"]
