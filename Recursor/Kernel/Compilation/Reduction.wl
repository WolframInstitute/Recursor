(* ::Package:: *)

(* Reduction of lambda terms with de Bruijn indices to normal form.

   One transition function moves a state forward. evaluate[term, environment, stack] looks at a term,
   apply[value, stack] gives a value to the frame on top of the stack, normal[term, stack] gives a
   finished normal term to that frame, and done[result] ends the run. The stack is a linked list
   {frame, rest}. Cells hold delayed terms and their values in a dynamic array that lasts for one run.

   Nothing here recurses, so a deep term or a large numeral never meets $RecursionLimit. With sharing,
   the value of an argument is kept in its cell and used again (call by need). Without it, every use
   reduces the argument again, and the count of beta reductions is that of leftmost-outermost reduction.

   Each transition counts itself, and FixedPoint applies the transition function up to the step limit:
   a wrapper that counted and tested each step took as long as the step itself. *)

(* ::Section:: *)
(*PackageScoped*)

PackageScoped[{recursorLambdaTerm, recursorLambdaTermQ, recursorChurchNumeral, recursorLambdaReport}]

(* ::Section:: *)
(*Usage Messages*)

recursorLambdaTerm::usage = "recursorLambdaTerm[term] gives term with every abstraction head named \[Lambda] replaced by \[FormalLambda], \
the head that the reducer reads."

recursorLambdaTermQ::usage = "recursorLambdaTermQ[term] gives True when term is a closed lambda term: positive de Bruijn indices that are each \
bound, abstractions \[FormalLambda][body] or \[Lambda][body], and applications head[argument]. It gives False otherwise."

recursorChurchNumeral::usage = "recursorChurchNumeral[count] gives the Church numeral of the natural number count as a lambda term with de Bruijn indices."

recursorLambdaReport::usage = "recursorLambdaReport[term, goal, sharing, steps, seconds, bytes] reduces a closed lambda term within the three limits \
and gives an association with the keys \"Result\", \"Steps\" and \"BetaReductions\", or the Failure of the limit that was reached. With the goal \
\"NormalForm\" the result is the normal term; with \"Numeral\" it is the natural number of a Church numeral, or a Failure with the tag \
\"InvalidNumeral\". sharing is True for call by need and False for call by name."

$lambdaTerm::usage = "$lambdaTerm is the pattern of a value that can be a lambda term with de Bruijn indices: an integer or an expression with one argument."

$cells::usage = "$cells is the dynamic array of cells of the current run. A cell is delayed[term, environment] or forced[value]."

$sharing::usage = "$sharing is True when the current run keeps the value of a cell that it has reduced, and False when it reduces the cell at every use."

$betaReductions::usage = "$betaReductions is the number of beta reductions of the current run."

$machineSteps::usage = "$machineSteps is the number of transitions of the current run."

lambdaHeadQ::usage = "lambdaHeadQ[symbol] gives True when the held symbol is named \[Lambda] and is not \[FormalLambda] itself, and False otherwise."

closedStep::usage = "closedStep[state] gives the state that follows state in the check of a closed term. A state is pending[stack], with a \
linked stack of {part, depth} pairs still to check, or True or False once the check is decided."

newCell::usage = "newCell[content] stores content, a delayed term or a forced value, in a new cell and gives the number of the cell."

argumentCell::usage = "argumentCell[term, environment] gives the cell that holds the argument term of an application in environment. A variable \
gives its own cell and an abstraction gives a forced cell, so that neither is reduced again."

cellValue::usage = "cellValue[cell, stack] gives the state that continues with the value of cell: it applies a forced value to stack, and \
evaluates a delayed term with a frame that stores its value when the run shares values."

cellContent::usage = "cellContent[content, cell, stack] gives the state that continues with content, which is what cell holds."

machineStep::usage = "machineStep[state] counts one transition and gives the state that follows state. A state is evaluate[term, environment, stack], \
apply[value, stack], normal[term, stack] or done[result]; done[result] follows itself and is not counted."

runMachine::usage = "runMachine[state, limit] gives the state that state reaches after at most limit transitions: done[result] when the run finished."

firstState::usage = "firstState[term, goal] gives the first state of a run that reduces term to its normal form when goal is \"NormalForm\", \
and counts it as a Church numeral when goal is \"Numeral\"."

reduceLambda::usage = "reduceLambda[term, goal, sharing, limit] reduces term in a new set of cells with at most limit transitions and gives an \
association with the keys \"Result\", \"Steps\" and \"BetaReductions\"."

reductionResult::usage = "reductionResult[state] gives the result of a run that ended in state: the result of done[result], the Failure with the \
tag \"InvalidNumeral\" for the mark of a term that is not a Church numeral, and the Failure with the tag \"StepLimit\" for a state that is not done."

finishedReport::usage = "finishedReport[report] gives report, or its result when that is the Failure of the step limit."

(* ::Section:: *)
(*Function Definitions*)

$lambdaTerm = _Integer | _[_]

(* ::Subsection:: *)
(*Terms*)

SetAttributes[lambdaHeadQ, HoldAllComplete]
lambdaHeadQ[\[FormalLambda]] := False
lambdaHeadQ[symbol_Symbol] := SymbolName[Unevaluated[symbol]] === "\[Lambda]"
lambdaHeadQ[___] := False

(* The Wolfram/Lambda paclet writes abstractions with the symbol \[Lambda] of the context in use. *)
recursorLambdaTerm[term : $lambdaTerm] := ReplaceAll[term, symbol_Symbol?lambdaHeadQ :> \[FormalLambda]]

(* The check visits every part with its number of enclosing abstractions, with a stack of its own. A numeral of
   a hundred thousand is a term nested that deep, and Replace with a level specification, Level and Hash crash the
   kernel on such an expression; Depth, FreeQ, ReplaceAll and MatchQ do not. *)
closedStep[pending[{{index_Integer, depth_Integer}, rest_}]] := If[1 <= index <= depth, pending[rest], False]
closedStep[pending[{{\[FormalLambda][body_], depth_Integer}, rest_}]] := pending[{{body, depth + 1}, rest}]
closedStep[pending[{{head_[argument_], depth_Integer}, rest_}]] := pending[{{head, depth}, {{argument, depth}, rest}}]
closedStep[pending[{}]] := True
closedStep[_pending] := False

recursorLambdaTermQ[term : $lambdaTerm] :=
	TrueQ[NestWhile[closedStep, pending[{{recursorLambdaTerm[term], 0}, {}}], Function[state, MatchQ[state, _pending]]]]
recursorLambdaTermQ[___] := False

recursorChurchNumeral[count_Integer?NonNegative] := \[FormalLambda][\[FormalLambda][Nest[2, 1, count]]]

(* ::Subsection:: *)
(*Cells*)

newCell[content : (_delayed | _forced)] := (
	$cells["Append", content];
	$cells["Length"]
)

argumentCell[index_Integer, environment_List] := environment[[index]]
argumentCell[\[FormalLambda][body_], environment_List] := newCell[forced[closure[body, environment]]]
argumentCell[term : _[_], environment_List] := newCell[delayed[term, environment]]

cellValue[cell_Integer, stack_List] := cellContent[$cells["Part", cell], cell, stack]

cellContent[forced[value_], _Integer, stack_List] := apply[value, stack]
cellContent[delayed[term_, environment_], cell_Integer, stack_List] := evaluate[term, environment, If[$sharing, {updateFrame[cell], stack}, stack]]

(* ::Subsection:: *)
(*Transitions*)

machineStep[evaluate[index_Integer, environment_, stack_]] := (
	$machineSteps++;
	cellValue[environment[[index]], stack]
)
machineStep[evaluate[\[FormalLambda][body_], environment_, stack_]] := (
	$machineSteps++;
	apply[closure[body, environment], stack]
)
machineStep[evaluate[head_[argument_], environment_, stack_]] := (
	$machineSteps++;
	evaluate[head, environment, {argumentFrame[argumentCell[argument, environment]], stack}]
)

machineStep[apply[value_, {updateFrame[cell_], rest_}]] := (
	$machineSteps++;
	$cells["SetPart", cell, forced[value]];
	apply[value, rest]
)
machineStep[apply[closure[body_, environment_], {argumentFrame[cell_], rest_}]] := (
	$machineSteps++;
	$betaReductions++;
	evaluate[body, Prepend[environment, cell], rest]
)
machineStep[apply[neutral[head_], {argumentFrame[cell_], rest_}]] := (
	$machineSteps++;
	apply[neutral[neutralApplication[head, cell]], rest]
)

(* A value is read back as a normal term under depth abstractions. An abstraction is entered with a new
   variable, level[depth], and a variable applied to arguments gives its head and then each argument. *)
machineStep[apply[closure[body_, environment_], {readFrame[depth_], rest_}]] := (
	$machineSteps++;
	evaluate[body, Prepend[environment, newCell[forced[neutral[level[depth]]]]], {readFrame[depth + 1], {abstractionFrame, rest}}]
)
machineStep[apply[neutral[level[index_]], {readFrame[depth_], rest_}]] := (
	$machineSteps++;
	normal[depth - index, rest]
)
machineStep[apply[neutral[neutralApplication[head_, cell_]], {readFrame[depth_], rest_}]] := (
	$machineSteps++;
	apply[neutral[head], {readFrame[depth], {argumentReadFrame[cell, depth], rest}}]
)
machineStep[normal[term_, {abstractionFrame, rest_}]] := (
	$machineSteps++;
	normal[\[FormalLambda][term], rest]
)
machineStep[normal[term_, {argumentReadFrame[cell_, depth_], rest_}]] := (
	$machineSteps++;
	cellValue[cell, {readFrame[depth], {applicationFrame[term], rest}}]
)
machineStep[normal[term_, {applicationFrame[head_], rest_}]] := (
	$machineSteps++;
	normal[head[term], rest]
)
machineStep[normal[term_, {}]] := (
	$machineSteps++;
	done[term]
)

(* A Church numeral is two abstractions around applications of the first variable to the second. The term is
   given the two variables, level[0] and level[1], and each application found adds one to the count. A term
   that takes only the first variable and returns it is the numeral one with its second abstraction left out,
   as eta conversion writes it, and counts as one. Giving a variable is not a beta reduction of the term. *)
machineStep[apply[closure[body_, environment_], {numeralFrame[cell_], rest_}]] := (
	$machineSteps++;
	evaluate[body, Prepend[environment, cell], rest]
)
machineStep[apply[neutral[head_], {numeralFrame[cell_], rest_}]] := (
	$machineSteps++;
	apply[neutral[neutralApplication[head, cell]], rest]
)
machineStep[apply[neutral[level[1]], {countFrame[count_], _}]] := (
	$machineSteps++;
	done[count]
)
machineStep[apply[neutral[neutralApplication[level[0], cell_]], {countFrame[count_], rest_}]] := (
	$machineSteps++;
	cellValue[cell, {countFrame[count + 1], rest}]
)
machineStep[apply[_, {countFrame[_], _}]] := (
	$machineSteps++;
	done[invalidNumeral]
)

machineStep[state_done] := state

runMachine[state_evaluate, limit : (_Integer | Infinity)] := FixedPoint[machineStep, state, limit]

(* ::Subsection:: *)
(*Runs*)

firstState[term : $lambdaTerm, "NormalForm"] := evaluate[term, {}, {readFrame[0], {}}]
firstState[term : $lambdaTerm, "Numeral"] := Module[{function, start},
	function = newCell[forced[neutral[level[0]]]];
	start = newCell[forced[neutral[level[1]]]];
	evaluate[term, {}, {numeralFrame[function], {numeralFrame[start], {countFrame[0], {}}}}]
]

reductionResult[done[invalidNumeral]] := recursorFailure["InvalidNumeral"]
reductionResult[done[result : (_Integer | _[_])]] := result
reductionResult[_evaluate | _apply | _normal] := recursorFailure["StepLimit"]

reduceLambda[term : $lambdaTerm, goal : ("NormalForm" | "Numeral"), sharing : (True | False), limit : (_Integer | Infinity)] := Block[{
	$cells = CreateDataStructure["DynamicArray"], $sharing = sharing, $betaReductions = 0, $machineSteps = 0
},
	Module[{result},
		result = reductionResult[runMachine[firstState[term, goal], limit]];
		<|"Result" -> result, "Steps" -> $machineSteps, "BetaReductions" -> $betaReductions|>
	]
]

finishedReport[report_Association] := If[MatchQ[report["Result"], Failure["StepLimit", _]], report["Result"], report]
finishedReport[failure_Failure] := failure

(* The reducer counts its own transitions against the step limit, so the budget is asked only for the time and the memory. *)
(* allow BarePattern: the callers have checked the limits with recursorBudgetQ *)
recursorLambdaReport[term : $lambdaTerm, goal : ("NormalForm" | "Numeral"), sharing : (True | False), steps_, seconds_, bytes_] :=
	finishedReport[recursorBudget[reduceLambda[term, goal, sharing, steps], Infinity, seconds, bytes]]
