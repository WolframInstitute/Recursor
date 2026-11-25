PacletDirectoryLoad[DirectoryName[$TestFileName, 3]]
Needs["WolframInstitute`Recursor`"]

(* The lambdas of "The Ruliology of Lambdas" (Stephen Wolfram, 2025), written with the head \[Lambda] as there. *)
successor = \[Lambda][\[Lambda][\[Lambda][2[3[2][1]]]]]

zero = \[Lambda][\[Lambda][1]]

product = \[Lambda][\[Lambda][\[Lambda][3[2[1]]]]]

factorial = \[Lambda][\[Lambda][2[\[Lambda][\[Lambda][1[2[\[Lambda][\[Lambda][3[2][2[1]]]]]]]]][\[Lambda][2]][\[Lambda][1]]]]

selfApplication = \[FormalLambda][1[1]]

numeral[count_Integer] := \[FormalLambda][\[FormalLambda][Nest[2, 1, count]]]

VerificationTest[
	NormalizeRecursor[product[successor[successor[successor[zero]]]][successor[successor[zero]]]],
	numeral[6],
	TestID -> "normal-form-of-three-times-two"
]

(* The essay counts the terms of a reduction, which is one more than the reductions: 37 for this product. *)
VerificationTest[
	NormalizeRecursor[product[successor[successor[successor[zero]]]][successor[successor[zero]]], "BetaReductions", "Sharing" -> False],
	36,
	TestID -> "leftmost-outermost-reductions-of-three-times-two"
]

(* The essay gives 8, 13, 31, 103, 463 and 2623 terms for the factorials of one to six. *)
VerificationTest[
	Table[EvaluateRecursor[factorial, input, "BetaReductions", "Sharing" -> False, "MaxSteps" -> 1000000], {input, 1, 6}],
	{7, 12, 30, 102, 462, 2622},
	TestID -> "leftmost-outermost-reductions-of-the-factorial-lambda"
]

VerificationTest[
	Table[EvaluateRecursor[factorial, input, "MaxSteps" -> 1000000], {input, 0, 6}],
	{1, 1, 2, 6, 24, 120, 720},
	TestID -> "factorial-lambda-values"
]

(* [1(11)][[2(211)]] in the essay's bracket notation takes 74 terms there and far fewer steps when values are shared. *)
VerificationTest[
	With[{term = \[Lambda][1[1[1]]][\[Lambda][\[Lambda][2[2[1][1]]]]]},
		{NormalizeRecursor[term, "BetaReductions", "Sharing" -> False], NormalizeRecursor[term, "BetaReductions"]}
	],
	{73, 12},
	TestID -> "sharing-saves-reductions"
]

VerificationTest[
	With[{term = \[Lambda][1[1[1]]][\[Lambda][\[Lambda][2[2[1][1]]]]]},
		NormalizeRecursor[term] === NormalizeRecursor[term, "Sharing" -> False]
	],
	True,
	TestID -> "sharing-does-not-change-the-normal-form"
]

VerificationTest[
	NormalizeRecursor[\[FormalLambda][\[FormalLambda][\[FormalLambda][3[1][2[1]]]]][\[FormalLambda][\[FormalLambda][2]]][\[FormalLambda][\[FormalLambda][2]]]],
	\[FormalLambda][1],
	TestID -> "s-k-k-is-the-identity"
]

VerificationTest[
	NormalizeRecursor[\[Lambda][\[Lambda][2[1]]]],
	\[FormalLambda][\[FormalLambda][2[1]]],
	TestID -> "normal-form-uses-the-formal-head"
]

VerificationTest[
	Keys[NormalizeRecursor[\[FormalLambda][1][\[FormalLambda][1]], All]],
	{"NormalForm", "Steps", "BetaReductions"},
	TestID -> "normalize-all-properties"
]

VerificationTest[
	KeyTake[NormalizeRecursor[\[FormalLambda][1][\[FormalLambda][1]], All], {"NormalForm", "BetaReductions"}],
	<|"NormalForm" -> \[FormalLambda][1], "BetaReductions" -> 1|>,
	TestID -> "normalize-identity-applied-to-itself"
]

(* A numeral applied to a numeral is a power. *)
VerificationTest[
	{EvaluateRecursor[numeral[2][numeral[3]], {}], EvaluateRecursor[numeral[3][numeral[2]], {}], EvaluateRecursor[\[FormalLambda][\[FormalLambda][1[2]]], {2, 5}]},
	{9, 8, 32},
	TestID -> "numerals-applied-to-numerals"
]

VerificationTest[
	Table[EvaluateRecursor[\[FormalLambda][\[FormalLambda][2[2[1]]]], input], {input, 0, 6}],
	Range[0, 6] ^ 2,
	TestID -> "the-size-five-lambda-squares"
]

VerificationTest[
	EvaluateRecursor[\[FormalLambda][\[FormalLambda][\[FormalLambda][2[3[2][1]]]]], 20000, "MaxSteps" -> Infinity],
	20001,
	TestID -> "large-numerals-need-no-recursion"
]

VerificationTest[
	EvaluateRecursor[\[FormalLambda][1], {}],
	1,
	TestID -> "eta-short-numeral-one"
]

VerificationTest[
	{
		EvaluateRecursor[\[FormalLambda][\[FormalLambda][2]], 3]["Tag"], EvaluateRecursor[\[FormalLambda][\[FormalLambda][1[2]]], {}]["Tag"],
		EvaluateRecursor[\[FormalLambda][1[\[FormalLambda][1]]], {}]["Tag"]
	},
	{"InvalidNumeral", "InvalidNumeral", "InvalidNumeral"},
	TestID -> "terms-that-are-not-numerals"
]

VerificationTest[
	EvaluateRecursor[\[FormalLambda][\[FormalLambda][2]], 3, "Steps"] > 0,
	True,
	TestID -> "steps-of-a-finished-reduction-that-is-no-numeral"
]

VerificationTest[
	{NormalizeRecursor[selfApplication[selfApplication], "MaxSteps" -> 1000]["Tag"], NormalizeRecursor[selfApplication[selfApplication], "Sharing" -> False, "MaxSteps" -> 1000]["Tag"]},
	{"StepLimit", "StepLimit"},
	TestID -> "a-looping-lambda-reaches-the-step-limit"
]

VerificationTest[
	NormalizeRecursor[selfApplication[selfApplication], "MaxSteps" -> Infinity, "TimeLimit" -> 0.05, "MemoryLimit" -> Infinity]["Tag"],
	"TimeLimit",
	TestID -> "a-looping-lambda-reaches-the-time-limit"
]

(* The limit counts transitions exactly. *)
VerificationTest[
	Module[{square = \[FormalLambda][\[FormalLambda][2[2[1]]]], steps},
		steps = EvaluateRecursor[square, 4, "Steps"];
		{EvaluateRecursor[square, 4, "MaxSteps" -> steps], EvaluateRecursor[square, 4, "MaxSteps" -> steps - 1]["Tag"]}
	],
	{16, "StepLimit"},
	TestID -> "step-limit-is-exact"
]

VerificationTest[
	EvaluateRecursor[\[FormalLambda][1], 0, "MaxSteps" -> 0]["Tag"],
	"StepLimit",
	TestID -> "zero-step-budget-for-a-lambda-term"
]

VerificationTest[
	Map[
		WolframInstitute`Recursor`PackageScope`recursorLambdaTermQ,
		{
			\[FormalLambda][1], \[Lambda][\[Lambda][2[1]]], \[FormalLambda][1][\[FormalLambda][1]], numeral[5000],
			\[FormalLambda][2], 1, \[FormalLambda][0], \[FormalLambda][1, 1], \[FormalLambda][x], \[FormalLambda][1][2], Succ[Var], "text"
		}
	],
	{True, True, True, True, False, False, False, False, False, False, False, False},
	TestID -> "closed-lambda-terms"
]

VerificationTest[
	{EvaluateRecursor[\[FormalLambda][2], 3]["Tag"], NormalizeRecursor[\[FormalLambda][2]]["Tag"]},
	{"InvalidArguments", "InvalidArguments"},
	{EvaluateRecursor::args, NormalizeRecursor::args},
	TestID -> "open-terms-are-invalid-arguments"
]

VerificationTest[
	{FailureQ[NormalizeRecursor[\[FormalLambda][1], "Sharing" -> Automatic]], FailureQ[EvaluateRecursor[\[FormalLambda][1], 2, "Sharing" -> 1]]},
	{True, True},
	TestID -> "sharing-must-be-a-truth-value"
]

VerificationTest[
	FailureQ[EvaluateRecursor[\[FormalLambda][1], 2, Method -> "Interpreter"]],
	True,
	TestID -> "a-lambda-term-has-no-interpreter"
]

VerificationTest[
	EvaluateRecursor[\[FormalLambda][1], 2, "Property"]["Tag"],
	"InvalidArguments",
	{EvaluateRecursor::args},
	TestID -> "unknown-property-is-invalid"
]

(* A term that the reducer leaves is a term the reducer accepts, and a normal form reduces to itself in no reductions. *)
VerificationTest[
	Module[{normal = NormalizeRecursor[RecursorExamples["Fibonacci"]], again},
		again = NormalizeRecursor[normal, All];
		{WolframInstitute`Recursor`PackageScope`recursorLambdaTermQ[normal], again["NormalForm"] === normal, again["BetaReductions"]}
	],
	{True, True, 0},
	TestID -> "normal-forms-are-fixed"
]

(* The essay's tower 2[2][2] is two to the fourth power, and one more level gives a numeral of 65,536. *)
VerificationTest[
	KeyTake[EvaluateRecursor[numeral[2][numeral[2]][numeral[2]], {}, All, "Sharing" -> False], {"Value", "BetaReductions"}],
	<|"Value" -> 16, "BetaReductions" -> 42|>,
	TestID -> "a-tower-of-numerals"
]

(* A numeral is an expression as deep as its value. Parts of the kernel crash on an expression a hundred thousand
   deep, so the check of a term and the reducer follow it with stacks of their own. *)
VerificationTest[
	{
		WolframInstitute`Recursor`PackageScope`recursorLambdaTermQ[numeral[300000]],
		EvaluateRecursor[numeral[300000], {}, "MaxSteps" -> Infinity, "MemoryLimit" -> Infinity, "TimeLimit" -> 300]
	},
	{True, 300000},
	TestID -> "a-numeral-three-hundred-thousand-deep"
]

VerificationTest[
	EvaluateRecursor[\[FormalLambda][\[FormalLambda][\[FormalLambda][2[3[2][1]]]]], 300000, "MaxSteps" -> Infinity, "MemoryLimit" -> Infinity, "TimeLimit" -> 300],
	300001,
	TestID -> "an-input-of-three-hundred-thousand"
]
