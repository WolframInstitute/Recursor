PacletDirectoryLoad[DirectoryName[$TestFileName, 3]]
Needs["WolframInstitute`Recursor`"]

closedLambda[index_Integer, depth_] :=
	1 <= index <= depth

closedLambda[\[FormalLambda][body_], depth_] :=
	closedLambda[body, depth + 1]

closedLambda[head_[argument_], depth_] :=
	closedLambda[head, depth] && closedLambda[argument, depth]

closedLambda[_, _] :=
	False

nonterminating = RecursorExamples["Nonterminating"]

arithmeticPrograms = {
	Var, Const[2], Succ[Var], Pred[Var], Half[Var], Add[Var, Var], Mul[Var, Var], Monus[Const[2], Var], Rem[Var, Const[2]], Rem[Var, Const[0]]
}

recurrencePrograms = Lookup[RecursorExamples[], {"Countdown", "Factorial", "Fibonacci", "PopulationCount", "PowerOfTwo"}]

quotientAndLetPrograms = {
	Quot[Var, Const[2]], Quot[Var, Const[3]], Quot[Var, Const[0]], Quot[Const[7], Var], Let[Succ[Var], Mul[Var, Var]],
	Let[Const[2], Let[Succ[Var], Mul[Var, Var]]], Add[Let[Const[5], Var], Var]
}

VerificationTest[
	AllTrue[Values[RecursorExamples[]], closedLambda[CompileRecursor[#], 0] &],
	True,
	TestID -> "compiled-examples-are-closed-lambda-terms"
]

VerificationTest[CompileRecursor[Var], \[FormalLambda][1], TestID -> "compile-input-is-identity"]

VerificationTest[
	NormalizeRecursor[Const[2]],
	\[FormalLambda][\[FormalLambda][\[FormalLambda][2[2[1]]]]],
	TestID -> "normalize-constant-function"
]

VerificationTest[
	Table[EvaluateRecursor[program, input, Method -> "Lambda", "MaxSteps" -> 500000], {program, arithmeticPrograms}, {input, 0, 3}],
	Table[EvaluateRecursor[program, input], {program, arithmeticPrograms}, {input, 0, 3}],
	TestID -> "interpreter-compiler-arithmetic-agreement"
]

VerificationTest[
	Table[
		EvaluateRecursor[program, input, Method -> "Lambda", "MaxSteps" -> 1000000, "TimeLimit" -> 20],
		{program, recurrencePrograms},
		{input, 0, 3}
	],
	Table[EvaluateRecursor[program, input], {program, recurrencePrograms}, {input, 0, 3}],
	TestID -> "interpreter-compiler-recurrence-agreement"
]

VerificationTest[
	EvaluateRecursor[Ifz[Const[0], Const[7], nonterminating], 0, Method -> "Lambda"],
	7,
	TestID -> "compiler-lazy-branch"
]

VerificationTest[
	AllTrue[
		{
			Mul[Const[0], nonterminating], Monus[Const[0], nonterminating], Ifz[Succ[nonterminating], Const[1], Const[2]],
			WhileLoop[nonterminating, Const[0], Const[0]], Iter[Const[1], nonterminating, Const[0]]
		},
		FailureQ[EvaluateRecursor[#, 0, Method -> "Lambda", "MaxSteps" -> 1000]] &
	],
	True,
	TestID -> "compiler-preserves-strict-divergence"
]

VerificationTest[
	EvaluateRecursor[Rec[Const[2], Const[10], Add[Acc, Iter[Const[1], Const[3], Add[Acc, Idx]]]], 0, Method -> "Lambda", "MaxSteps" -> 1000000],
	17,
	TestID -> "compiler-nested-binders"
]

VerificationTest[
	EvaluateRecursor[CoRec[Const[1], CoRec[Const[0], CGet[Const[0]]]], 0, Method -> "Lambda"],
	0,
	TestID -> "compiler-history-shadowing"
]

VerificationTest[
	EvaluateRecursor[nonterminating, 0, Method -> "Lambda", "MaxSteps" -> 1000]["Tag"],
	"StepLimit",
	TestID -> "lambda-fixed-point-divergence-bounded"
]

VerificationTest[
	FailureQ[NormalizeRecursor[Var, "TimeLimit" -> 0]],
	True,
	TestID -> "normalization-rejects-invalid-resource-options"
]

VerificationTest[
	Table[
		EvaluateRecursor[program, input, Method -> "Lambda", "MaxSteps" -> 2000000, "TimeLimit" -> 30],
		{program, quotientAndLetPrograms},
		{input, 0, 4}
	],
	Table[EvaluateRecursor[program, input], {program, quotientAndLetPrograms}, {input, 0, 4}],
	TestID -> "interpreter-compiler-quotient-and-let-agreement"
]

VerificationTest[
	Table[
		EvaluateRecursor[Rec[Var, Const[0], Add[Acc, Let[Idx, Mul[Var, Var]]]], input, Method -> "Lambda", "MaxSteps" -> 5000000, "TimeLimit" -> 60],
		{input, 0, 4}
	],
	{0, 0, 1, 5, 14},
	TestID -> "compiler-let-inherits-loop-bindings"
]

VerificationTest[
	AllTrue[
		{Let[nonterminating, Const[1]], Quot[Const[0], nonterminating], Quot[nonterminating, Const[0]]},
		FailureQ[EvaluateRecursor[#, 0, Method -> "Lambda", "MaxSteps" -> 1000]] &
	],
	True,
	TestID -> "compiler-keeps-let-and-quotient-strict"
]

VerificationTest[
	EvaluateRecursor[RecursorExamples["Prime"], 2, Method -> "Lambda", "MaxSteps" -> 10000000, "TimeLimit" -> 120],
	5,
	TestID -> "compiler-prime-search-through-let"
]

VerificationTest[
	CompileRecursor[Acc]["Tag"],
	"InvalidArguments",
	{CompileRecursor::args},
	TestID -> "compilerecursor-invalid-arguments"
]

VerificationTest[
	NormalizeRecursor[Acc]["Tag"],
	"InvalidArguments",
	{NormalizeRecursor::args},
	TestID -> "normalizerecursor-invalid-arguments"
]

(* Programs that cross the binders: nested loops, histories, choices whose value is used twice, loops as operands. *)
edgePrograms = {
	Rec[Const[2], Const[10], Add[Acc, Iter[Const[1], Const[3], Add[Acc, Idx]]]],
	CoRec[Const[1], CoRec[Const[0], CGet[Const[0]]]],
	CoRec[Var, Add[CGet[Idx], CGet[Succ[Idx]]]],
	CoRec[Var, Succ[CGet[Pred[Idx]]]],
	CoRec[Var, Ifz[Idx, Const[1], Add[CGet[Pred[Idx]], CGet[Half[Idx]]]]],
	Iter[Const[1], Const[9], CoRec[Const[2], Acc]],
	CoRec[Const[3], Let[Idx, Add[Var, CGet[Pred[Var]]]]],
	Rec[Var, Const[0], Add[Acc, Let[Idx, Mul[Var, Var]]]],
	Let[Ifz[Rem[Var, Const[2]], Var, Const[3]], Iter[Var, Var, Succ[Acc]]],
	Let[Ifz[Rem[Var, Const[2]], Var, Const[3]], Mul[Var, Var]],
	Rec[Var, Const[0], Ifz[Rem[Idx, Const[2]], Add[Acc, Acc], Pred[Acc]]],
	Iter[Var, Const[2], Add[Pred[Acc], Pred[Acc]]],
	Iter[Var, Const[0], Add[Acc, Acc]],
	Iter[Var, Var, Ifz[Acc, Const[3], Pred[Acc]]],
	WhileLoop[Var, Monus[Acc, Const[3]], Half[Acc]],
	WhileLoop[Mul[Var, Var], Rem[Acc, Const[5]], Pred[Acc]],
	Iter[Var, Const[0], Succ[WhileLoop[Acc, Rem[Acc, Const[3]], Succ[Acc]]]],
	Quot[Mul[Var, Var], Succ[Half[Var]]],
	Rem[Mul[Var, Const[7]], Succ[Var]],
	Rem[Var, Const[0]],
	Quot[Var, Const[0]],
	Rem[Const[7], Var],
	Monus[Mul[Var, Const[2]], Add[Var, Const[3]]],
	Monus[Const[4], Var],
	Half[Add[Var, Const[5]]],
	Ifz[Monus[Var, Const[3]], Mul[Var, Var], Ifz[Rem[Var, Const[2]], Const[7], Pred[Var]]],
	Add[Ifz[Var, Const[1], Var], Ifz[Half[Var], Var, Const[2]]],
	Mul[Rec[Var, Const[1], Mul[Acc, Const[2]]], Iter[Var, Const[0], Succ[Acc]]],
	Let[Rec[Var, Const[0], Add[Acc, Idx]], Add[Var, Var]],
	Let[Add[Var, Const[1]], Iter[Const[3], Const[0], Add[Acc, Var]]],
	Pred[Pred[Mul[Var, Const[3]]]],
	Succ[Rem[Var, Const[3]]],
	Half[Half[Mul[Var, Var]]],
	Add[Var, Const[12]],
	Mul[Const[20], Rem[Var, Const[15]]]
}

lambdaValues[program_, sharing : (True | False)] :=
	Table[EvaluateRecursor[program, input, Method -> "Lambda", "Sharing" -> sharing, "MaxSteps" -> 2000000, "TimeLimit" -> 60], {input, 0, 6}]

VerificationTest[
	Map[Function[program, lambdaValues[program, True]], edgePrograms],
	Map[Function[program, Table[EvaluateRecursor[program, input], {input, 0, 6}]], edgePrograms],
	TestID -> "interpreter-compiler-agreement-across-binders"
]

VerificationTest[
	Map[Function[program, lambdaValues[program, False]], edgePrograms],
	Map[Function[program, Table[EvaluateRecursor[program, input], {input, 0, 6}]], edgePrograms],
	TestID -> "interpreter-compiler-agreement-without-sharing"
]

VerificationTest[
	Map[
		Function[program, {lambdaValues[program, True], lambdaValues[program, False]}],
		Values[KeyDrop[RecursorExamples[], "Nonterminating"]]
	],
	Map[
		Function[program, ConstantArray[Table[EvaluateRecursor[program, input], {input, 0, 6}], 2]],
		Values[KeyDrop[RecursorExamples[], "Nonterminating"]]
	],
	TestID -> "interpreter-compiler-agreement-on-the-examples"
]

(* Sums, products, successors and iteration by the count are the terms one writes by hand on Church numerals. *)
VerificationTest[
	{CompileRecursor[Succ[Var]], CompileRecursor[Mul[Var, Var]], CompileRecursor[Add[Var, Const[1]]], CompileRecursor[RecursorExamples["PowerOfTwo"]]},
	{
		\[FormalLambda][\[FormalLambda][\[FormalLambda][2[3[2][1]]]]],
		\[FormalLambda][\[FormalLambda][2[2[1]]]],
		\[FormalLambda][\[FormalLambda][\[FormalLambda][3[2][2[1]]]]],
		\[FormalLambda][1[\[FormalLambda][\[FormalLambda][\[FormalLambda][\[FormalLambda][2[2[1]]]][2[1]]]]][\[FormalLambda][\[FormalLambda][2[1]]]]]
	},
	TestID -> "direct-arithmetic-compiles-to-the-usual-terms"
]

VerificationTest[
	AllTrue[
		Join[Values[RecursorExamples[]], edgePrograms],
		Function[program, WolframInstitute`Recursor`PackageScope`recursorLambdaTermQ[CompileRecursor[program]]]
	],
	True,
	TestID -> "compiled-programs-are-closed-terms-for-the-reducer"
]

(* Every operand that can diverge is computed, on both sides of every operation, and in every part of a loop. *)
VerificationTest[
	AllTrue[
		Join[
			Catenate[Map[Function[head, {head[Const[0], nonterminating], head[nonterminating, Const[0]]}], {Add, Mul, Monus, Rem, Quot}]],
			{
				Succ[nonterminating], Pred[nonterminating], Half[nonterminating], Let[nonterminating, Const[1]], Let[Const[1], nonterminating],
				Ifz[nonterminating, Const[1], Const[2]], Ifz[Const[0], nonterminating, Const[2]], Ifz[Const[1], Const[2], nonterminating],
				Iter[nonterminating, Const[0], Const[0]], Iter[Const[0], nonterminating, Const[0]], Iter[Const[1], Const[0], nonterminating],
				Rec[nonterminating, Const[0], Acc], Rec[Const[0], nonterminating, Acc], Rec[Const[2], Const[0], nonterminating],
				CoRec[nonterminating, Const[0]], CoRec[Const[0], nonterminating], CoRec[Const[1], CGet[nonterminating]],
				WhileLoop[nonterminating, Const[0], Const[0]], WhileLoop[Const[0], nonterminating, Const[0]], WhileLoop[Const[1], Acc, nonterminating],
				Mul[Const[0], Add[Const[1], nonterminating]], Let[Mul[Const[0], nonterminating], Const[3]]
			}
		],
		Function[program,
			And[
				FailureQ[EvaluateRecursor[program, 0, "MaxSteps" -> 2000]],
				FailureQ[EvaluateRecursor[program, 0, Method -> "Lambda", "MaxSteps" -> 5000]],
				FailureQ[EvaluateRecursor[program, 0, Method -> "Lambda", "Sharing" -> False, "MaxSteps" -> 5000]]
			]
		]
	],
	True,
	TestID -> "every-divergent-part-keeps-the-lambda-term-divergent"
]

VerificationTest[
	Map[
		Function[program, EvaluateRecursor[program, 0, Method -> "Lambda"]],
		{
			Ifz[Const[0], Const[7], nonterminating], Ifz[Const[1], nonterminating, Const[5]], Iter[Const[0], Const[4], nonterminating],
			Rec[Const[0], Const[4], nonterminating], WhileLoop[Const[9], Const[0], nonterminating]
		}
	],
	{7, 5, 4, 4, 9},
	TestID -> "parts-that-are-not-reached-are-not-computed"
]

(* The old compiler recursed on a constant and the old reducer on a numeral; both stopped near a few thousand. *)
VerificationTest[
	{
		EvaluateRecursor[Const[5000], 0, Method -> "Lambda"],
		EvaluateRecursor[Mul[Var, Const[100]], 300, Method -> "Lambda", "MaxSteps" -> Infinity, "TimeLimit" -> 120],
		EvaluateRecursor[Add[Var, Const[40000]], 2, Method -> "Lambda", "MaxSteps" -> Infinity, "TimeLimit" -> 120]
	},
	{5000, 30000, 40002},
	TestID -> "large-constants-and-values"
]

(* A computed value is handed on as a numeral, so no use repeats its computation. These counts are near 1,000 and
   25,000; the earlier scheme needed more than 60,000 reductions for the second Fibonacci number alone. *)
VerificationTest[
	{
		EvaluateRecursor[RecursorExamples["Fibonacci"], 10, "BetaReductions", Method -> "Lambda", "Sharing" -> False] < 6000,
		EvaluateRecursor[RecursorExamples["Prime"], 3, "BetaReductions", Method -> "Lambda", "Sharing" -> False] < 8000,
		EvaluateRecursor[Iter[Var, Const[2], Add[Pred[Acc], Pred[Acc]]], 30, "BetaReductions", Method -> "Lambda", "Sharing" -> False] < 4000,
		EvaluateRecursor[Iter[Var, Const[0], Add[Acc, Acc]], 40, "BetaReductions", Method -> "Lambda", "Sharing" -> False] < 4000
	},
	{True, True, True, True},
	TestID -> "reductions-stay-polynomial-without-sharing"
]

VerificationTest[
	LeafCount /@ {CompileRecursor[Var], CompileRecursor[Mul[Var, Var]], CompileRecursor[Succ[Var]], CompileRecursor[RecursorExamples["PowerOfTwo"]]},
	{2, 5, 7, 15},
	TestID -> "sizes-of-directly-compiled-terms"
]

VerificationTest[
	Module[{before = Length[Names["WolframInstitute`Recursor`*`*"]]},
		Scan[CompileRecursor, Join[Values[RecursorExamples[]], edgePrograms]];
		Length[Names["WolframInstitute`Recursor`*`*"]] - before
	],
	0,
	TestID -> "compilation-leaves-no-symbols"
]

VerificationTest[
	KeyTake[NormalizeRecursor[Mul[Var, Var], All], {"NormalForm", "BetaReductions"}],
	<|"NormalForm" -> \[FormalLambda][\[FormalLambda][2[2[1]]]], "BetaReductions" -> 0|>,
	TestID -> "a-directly-compiled-term-is-normal"
]

VerificationTest[
	NormalizeRecursor[CompileRecursor[RecursorExamples["Factorial"]]] === NormalizeRecursor[RecursorExamples["Factorial"]],
	True,
	TestID -> "normalize-accepts-the-compiled-term"
]

VerificationTest[
	Table[EvaluateRecursor[CompileRecursor[RecursorExamples["Prime"]], input, "MaxSteps" -> 1000000], {input, 0, 6}],
	{2, 3, 5, 7, 11, 13, 17},
	TestID -> "evaluate-accepts-the-compiled-term"
]

(* A large constant is compiled from its decimal digits. Written out, the numeral of 271,129 is an expression that
   deep, and LeafCount of the term would be the last thing a kernel did. *)
VerificationTest[
	LeafCount /@ {CompileRecursor[Const[32]], CompileRecursor[Const[33]], CompileRecursor[Const[5000]], CompileRecursor[Const[271129]]},
	{36, 25, 54, 101},
	TestID -> "large-constants-compile-to-small-terms"
]

(* The largest of these takes two million steps, which is half of the default time limit on a fast machine. *)
largeValue[program_, input_Integer, sharing : (True | False)] :=
	EvaluateRecursor[program, input, Method -> "Lambda", "Sharing" -> sharing, "MaxSteps" -> Infinity, "TimeLimit" -> 300]

VerificationTest[
	Map[
		Function[count,
			{
				largeValue[Const[count], 0, True],
				largeValue[Add[Var, Const[count]], 3, False],
				largeValue[Rem[Const[count], Const[7]], 0, True],
				largeValue[Monus[Const[count], Var], 5, True],
				largeValue[Quot[Mul[Var, Const[count]], Const[count]], 4, True],
				EvaluateRecursor[Ifz[Const[count], Const[1], Const[2]], 0, Method -> "Lambda"]
			}
		],
		{33, 40, 99, 100, 101, 999, 1000, 4096, 12345}
	],
	Map[Function[count, {count, count + 3, Mod[count, 7], count - 5, 4, 2}], {33, 40, 99, 100, 101, 999, 1000, 4096, 12345}],
	TestID -> "large-constants-have-their-values"
]

(* A six-digit constant came from a synthesized program. Where it is only compared, counted down or divided by,
   the term costs its other operand. *)
VerificationTest[
	{
		EvaluateRecursor[Ifz[Const[271129], Const[1], Const[2]], 0, Method -> "Lambda"],
		EvaluateRecursor[Rem[Var, Const[271129]], 5, Method -> "Lambda"],
		EvaluateRecursor[Monus[Var, Const[271129]], 9, Method -> "Lambda"],
		EvaluateRecursor[Quot[Var, Const[271129]], 9, Method -> "Lambda", "Sharing" -> False]
	},
	{2, 5, 0, 0},
	TestID -> "a-six-digit-constant"
]
