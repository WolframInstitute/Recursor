(* ::Package:: *)

(* ::Section:: *)
(*PackageExported*)

PackageExported[EvaluateRecursor]

(* ::Section:: *)
(*PackageScoped*)

PackageScoped[{recursorBudget, recursorBudgetQ, recursorTick, recursorSteps, recursorFailure, recursorEvaluateNode, recursorReportProperty}]

(* ::Section:: *)
(*Usage Messages*)

EvaluateRecursor::usage = "EvaluateRecursor[program, n] evaluates a closed program on the natural number n. Method is \"Interpreter\" or \"Lambda\".\n\
EvaluateRecursor[term, n] applies a closed lambda term to the Church numeral of n and gives the natural number of the normal form.\n\
EvaluateRecursor[term, {n1, n2, ...}] applies term to the numerals one at a time.\n\
EvaluateRecursor[program, n, property] gives \"Value\", \"Steps\", \"BetaReductions\" or All. Resource exhaustion returns Failure."

recursorFailure::usage = "recursorFailure[tag] gives the Failure with which an evaluation stops, such as the one with the tag \"StepLimit\", \
\"TimeLimit\" or \"MemoryLimit\"."
recursorTick::usage = "recursorTick[] counts one evaluation step. Past the step limit of the enclosing recursorBudget it throws the \
\"StepLimit\" Failure to that budget."
recursorSteps::usage = "recursorSteps[] gives the number of steps counted so far in the enclosing recursorBudget."
recursorReportProperty::usage = "recursorReportProperty[report, name, property] gives a property of a finished evaluation or reduction. report \
has the keys \"Result\" and \"Steps\" and, for a lambda term, \"BetaReductions\"; name is the name of the result, such as \"Value\". A \
report that is a Failure is given as it is."
$evaluationProperty::usage = "$evaluationProperty is the pattern of a property that EvaluateRecursor gives."
$naturalInputs::usage = "$naturalInputs is the pattern of the inputs of a lambda term: a natural number or a list of natural numbers."
interpreterReport::usage = "interpreterReport[program, input, steps, seconds, bytes] evaluates program at input with the interpreter within \
the three limits and gives an association with the keys \"Result\" and \"Steps\", or the Failure of the limit that was reached."
evaluationReport::usage = "evaluationReport[program, input, method, sharing, steps, seconds, bytes] gives the report of evaluating program at \
input with the interpreter or as a lambda term."
recursorBudgetQ::usage = "recursorBudgetQ[steps, seconds, bytes] gives True when the three values are valid limits: a nonnegative integer \
or Infinity steps, a positive number or Infinity seconds, and a positive integer or Infinity bytes."
recursorBudget::usage = "recursorBudget[body, steps, seconds, bytes] evaluates body within the three limits and gives its value, or the \
Failure of the limit that was reached. body is held, and its steps are those that recursorTick counts."
recursorEvaluateNode::usage = "recursorEvaluateNode[expression, environment] counts one step and gives the value of a syntax node in an \
environment, an association with the keys \"Input\", \"Accumulator\", \"Index\" and \"History\" for the bindings in scope."
interpret::usage = "interpret[expression, environment] gives the value of a syntax node in an environment. Its subexpressions are evaluated \
through recursorEvaluateNode, so each node costs one step."
historyStep::usage = "historyStep[step, environment, history] gives the history of a CoRec with the value of step at the next index added."
$steps::usage = "$steps is the number of steps counted in the current recursorBudget."
$maximumSteps::usage = "$maximumSteps is the step limit of the current recursorBudget."
$budgetTag::usage = "$budgetTag is the tag with which recursorTick throws to the current recursorBudget."

(* ::Section:: *)
(*Options*)

Options[EvaluateRecursor] = {
	Method -> Automatic,
	"Sharing" -> True,
	"MaxSteps" -> 100000,
	"TimeLimit" -> 5,
	"MemoryLimit" -> 268435456
}

(* ::Section:: *)
(*Function Definitions*)

recursorFailure[tag_String] := Failure[tag, <|"MessageTemplate" -> Switch[tag,
	"StepLimit", "The evaluation step limit was reached; this does not establish nontermination.",
	"TimeLimit", "The evaluation time limit was reached; this does not establish nontermination.",
	"MemoryLimit", "The evaluation memory limit was reached.",
	"InvalidNumeral", "The normal form is not a Church numeral.",
	_, "The evaluation could not finish."
]|>]

recursorTick[] := If[++$steps > $maximumSteps, Throw[recursorFailure["StepLimit"], $budgetTag]]

recursorSteps[] := $steps

recursorBudgetQ[_Integer?NonNegative | Infinity, _?Positive | Infinity, _Integer?Positive | Infinity] := True
recursorBudgetQ[___] := False

SetAttributes[recursorBudget, HoldFirst]
(* allow BarePattern: body is held code, and the callers have checked the limits with recursorBudgetQ *)
recursorBudget[body_, steps_, seconds_, bytes_] := Block[{
	$steps = 0, $maximumSteps = steps, $budgetTag = Unique["budget"],
	$IterationLimit = Infinity, $RecursionLimit = 4096
},
	Catch[
		TimeConstrained[MemoryConstrained[body, bytes, recursorFailure["MemoryLimit"]], seconds, recursorFailure["TimeLimit"]],
		$budgetTag
	]
]

$evaluationProperty = "Value" | "Steps" | "BetaReductions" | All

$naturalInputs = _Integer?NonNegative | {___Integer?NonNegative}

recursorReportProperty[failure_Failure, _String, _] := failure
recursorReportProperty[report_Association, name_String, name_String] := report["Result"]
recursorReportProperty[report_Association, _String, "Steps"] := report["Steps"]
recursorReportProperty[report_Association, _String, "BetaReductions"] := Lookup[report, "BetaReductions", Missing["NotApplicable"]]
recursorReportProperty[report_Association, name_String, All] :=
	Join[<|name -> report["Result"], "Steps" -> report["Steps"]|>, KeyTake[report, "BetaReductions"]]

(* allow BarePattern: the callers have checked the limits with recursorBudgetQ *)
interpreterReport[program : (_Symbol | _[__]), input_Integer, steps_, seconds_, bytes_] := recursorBudget[
	Module[{value},
		value = recursorEvaluateNode[program, <|"Input" -> input|>];
		<|"Result" -> value, "Steps" -> recursorSteps[]|>
	],
	steps, seconds, bytes
]

(* allow BarePattern: the callers have checked the limits with recursorBudgetQ *)
evaluationReport[program : (_Symbol | _[__]), input_Integer, "Interpreter", _, steps_, seconds_, bytes_] :=
	interpreterReport[program, input, steps, seconds, bytes]
(* allow BarePattern: the callers have checked the limits with recursorBudgetQ *)
evaluationReport[program : (_Symbol | _[__]), input_Integer, "Lambda", sharing : (True | False), steps_, seconds_, bytes_] :=
	recursorLambdaReport[CompileRecursor[program][recursorChurchNumeral[input]], "Numeral", sharing, steps, seconds, bytes]

EvaluateRecursor[program_?RecursorProgramQ, input_Integer?NonNegative, opts : OptionsPattern[]] := EvaluateRecursor[program, input, "Value", opts]
EvaluateRecursor[program_?RecursorProgramQ, input_Integer?NonNegative, property : $evaluationProperty, OptionsPattern[]] := Enclose @ Module[{
	method = Replace[OptionValue[Method], Automatic -> "Interpreter"], sharing, steps = OptionValue["MaxSteps"],
	seconds = OptionValue["TimeLimit"], bytes = OptionValue["MemoryLimit"]
},
	ConfirmAssert[MemberQ[{"Interpreter", "Lambda"}, method], "Method must be Automatic, Interpreter or Lambda."];
	sharing = ConfirmMatch[OptionValue["Sharing"], True | False, "Sharing must be True or False."];
	ConfirmAssert[recursorBudgetQ[steps, seconds, bytes], "Invalid step, time or memory limit."];
	recursorReportProperty[evaluationReport[program, input, method, sharing, steps, seconds, bytes], "Value", property]
]

(* A lambda term is applied to the Church numerals of its inputs, one at a time, and the normal form is read as a numeral. *)
EvaluateRecursor[term_?recursorLambdaTermQ, inputs : $naturalInputs, opts : OptionsPattern[]] := EvaluateRecursor[term, inputs, "Value", opts]
EvaluateRecursor[term_?recursorLambdaTermQ, inputs : $naturalInputs, property : $evaluationProperty, OptionsPattern[]] := Enclose @ Module[{
	method = OptionValue[Method], sharing, steps = OptionValue["MaxSteps"], seconds = OptionValue["TimeLimit"], bytes = OptionValue["MemoryLimit"],
	applied
},
	ConfirmAssert[MemberQ[{Automatic, "Lambda"}, method], "A lambda term is evaluated with Method Automatic or Lambda."];
	sharing = ConfirmMatch[OptionValue["Sharing"], True | False, "Sharing must be True or False."];
	ConfirmAssert[recursorBudgetQ[steps, seconds, bytes], "Invalid step, time or memory limit."];
	applied = Fold[Construct, recursorLambdaTerm[term], Map[recursorChurchNumeral, Flatten[{inputs}]]];
	recursorReportProperty[recursorLambdaReport[applied, "Numeral", sharing, steps, seconds, bytes], "Value", property]
]
EvaluateRecursor[___] := invalidArgumentsFailure[EvaluateRecursor]

(* The definitions below are the step loop of every search. They take their arguments unchecked: EvaluateRecursor
   has tested the program, and a pattern test here would run once for each node evaluated. *)

(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
recursorEvaluateNode[expression_, environment_] := (
	recursorTick[];
	interpret[expression, environment]
)

(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Var, environment_] := environment["Input"]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Acc, environment_] := environment["Accumulator"]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Idx, environment_] := environment["Index"]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Const[value_], _] := value
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Succ[operand_], environment_] := recursorEvaluateNode[operand, environment] + 1
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Pred[operand_], environment_] := Max[recursorEvaluateNode[operand, environment] - 1, 0]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Half[operand_], environment_] := Quotient[recursorEvaluateNode[operand, environment], 2]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Add[left_, right_], environment_] := recursorEvaluateNode[left, environment] + recursorEvaluateNode[right, environment]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Mul[left_, right_], environment_] := recursorEvaluateNode[left, environment] * recursorEvaluateNode[right, environment]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Monus[left_, right_], environment_] := Max[recursorEvaluateNode[left, environment] - recursorEvaluateNode[right, environment], 0]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Rem[left_, right_], environment_] := With[{
	dividend = recursorEvaluateNode[left, environment], divisor = recursorEvaluateNode[right, environment]
},
	If[divisor === 0, dividend, Mod[dividend, divisor]]
]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Quot[left_, right_], environment_] := With[{
	dividend = recursorEvaluateNode[left, environment], divisor = recursorEvaluateNode[right, environment]
},
	If[divisor === 0, 0, Quotient[dividend, divisor]]
]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Let[value_, body_], environment_] :=
	recursorEvaluateNode[body, Append[environment, "Input" -> recursorEvaluateNode[value, environment]]]
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Ifz[condition_, zero_, positive_], environment_] :=
	recursorEvaluateNode[If[recursorEvaluateNode[condition, environment] === 0, zero, positive], environment]

(* The loops count with explicit counters, so that a count may exceed a machine integer. NestWhile tests before each
   step: the test of Iter counts the step it admits, and the step of Rec counts as it reads its index. *)
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Iter[count_, base_, step_], environment_] := Module[{iterations = recursorEvaluateNode[count, environment], index = 0},
	NestWhile[
		recursorEvaluateNode[step, Append[environment, "Accumulator" -> #]] &,
		recursorEvaluateNode[base, environment],
		index++ < iterations &
	]
]

(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[Rec[count_, base_, step_], environment_] := Module[{iterations = recursorEvaluateNode[count, environment], index = 0},
	NestWhile[
		recursorEvaluateNode[step, Join[environment, <|"Accumulator" -> #, "Index" -> index++|>]] &,
		recursorEvaluateNode[base, environment],
		index < iterations &
	]
]

(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
historyStep[step_, environment_, history_] := Append[history,
	Length[history] -> recursorEvaluateNode[step, Join[environment, <|"Index" -> Length[history], "History" -> history|>]]
]

(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[CoRec[count_, step_], environment_] := With[{last = recursorEvaluateNode[count, environment]},
	Lookup[
		NestWhile[historyStep[step, environment, #] &, <||>, Length[#] <= last &],
		last
	]
]

(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[CGet[index_], environment_] := Lookup[environment["History"], recursorEvaluateNode[index, environment], 0]

(* The state of the loop is the environment of its condition and step, so each turn builds one environment. *)
(* allow BarePattern: step loop; EvaluateRecursor has tested the program *)
interpret[WhileLoop[base_, condition_, step_], environment_] := Lookup[
	NestWhile[
		Append[environment, "Accumulator" -> recursorEvaluateNode[step, #]] &,
		Append[environment, "Accumulator" -> recursorEvaluateNode[base, environment]],
		recursorEvaluateNode[condition, #] =!= 0 &
	],
	"Accumulator"
]
