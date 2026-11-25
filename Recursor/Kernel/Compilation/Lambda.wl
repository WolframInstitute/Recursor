(* ::Package:: *)

(* Compilation of Recursor programs to lambda terms on Church numerals.

   Sums, products, successors, predecessors and zero tests of values are written directly, as the
   usual terms on Church numerals. Every other construct is computed in the order the interpreter
   uses and hands its result on as a numeral built from successors, so that a later use of the result
   costs its value and never repeats the computation. That holds under any reduction order that
   finds normal forms, with or without sharing, and it keeps a divergent computation divergent. *)

(* ::Section:: *)
(*PackageExported*)

PackageExported[{CompileRecursor, NormalizeRecursor}]

(* ::Section:: *)
(*Usage Messages*)

CompileRecursor::usage = "CompileRecursor[program] compiles a closed Recursor program to a closed lambda term that maps the Church numeral of \
an input to the Church numeral of the value of program. Abstractions have the head \[FormalLambda], variables are one-based de Bruijn indices \
and application is head[argument]."

NormalizeRecursor::usage = "NormalizeRecursor[program] gives the normal form of the lambda term that program compiles to.\n\
NormalizeRecursor[term] gives the normal form of a closed lambda term.\n\
NormalizeRecursor[term, property] gives \"NormalForm\", \"Steps\", \"BetaReductions\" or All. Some terms have no normal form."

$namedTerm::usage = "$namedTerm is the pattern of a lambda term with named variables: variable[number], abstraction[variable, body], \
application[head, argument], constant[count] for a Church numeral, or closedTerm[term] for a closed term with de Bruijn indices."

$inlineConstant::usage = "$inlineConstant is the largest constant that is written out as applications where it is applied, instead of being \
applied as a numeral."

$literalConstant::usage = "$literalConstant is the largest constant that is compiled to the numeral written out. A larger constant is \
compiled from its decimal digits."

numeralConstant::usage = "numeralConstant[count] gives the closed lambda term with de Bruijn indices that a constant compiles to: the Church \
numeral written out for a small constant, and for a larger one a term of the same value built from its decimal digits, whose size and depth \
grow with the number of digits."

$joinSize::usage = "$joinSize is the largest leaf count of a term that receives a result and may be written once in each branch of a choice."

$normalProperty::usage = "$normalProperty is the pattern of a property that NormalizeRecursor gives."

$variableCount::usage = "$variableCount is the number of variables made in the current compilation."

newVariable::usage = "newVariable[] gives a variable that no term of the current compilation has yet."

bindOne::usage = "bindOne[body] gives the abstraction of a new variable over body[variable], where body is a Function."

bindTwo::usage = "bindTwo[body] gives the two nested abstractions of new variables over body[first, second], where body is a Function."

bindThree::usage = "bindThree[body] gives the three nested abstractions of new variables over body[first, second, third], where body is a Function."

curriedCall::usage = "curriedCall[head, argument1, argument2, ...] gives the named term that applies head to the arguments one at a time."

indexStep::usage = "indexStep[state] gives the state that follows state in the conversion of a named term to de Bruijn indices. A state is \
convert[term, depth, scope, stack], built[term, stack] or finished[term]."

convertingQ::usage = "convertingQ[state] gives False when state is finished[term], and True for a state that has a next step."

toIndices::usage = "toIndices[term] gives the lambda term with de Bruijn indices of a closed named term. It does not recurse, so the depth \
of term does not matter."

closedCombinator::usage = "closedCombinator[body] gives closedTerm of the term with de Bruijn indices that the named term body[] has, where \
body is a Function of no arguments."

iterated::usage = "iterated[term, function, start] gives the named term for the numeral term applied to function and start. A small constant \
is written out as that many applications of function."

successorTerm::usage = "successorTerm[term] gives the named term of the successor of the numeral term."

predecessorTerm::usage = "predecessorTerm[term] gives the named term of the predecessor of the numeral term, which is zero for zero."

sumTerm::usage = "sumTerm[left, right] gives the named term of the sum of two numerals."

productTerm::usage = "productTerm[left, right] gives the named term of the product of two numerals."

pairTerm::usage = "pairTerm[left, right] gives the named term of the pair of left and right, which gives both to a function applied to it."

zeroTest::usage = "zeroTest[test, zero, positive] gives the named term that reduces to zero when the numeral test is zero and to positive otherwise."

scottNumeral::usage = "scottNumeral[term] gives the named term that turns the numeral term into a chain that is taken apart one step at a \
time: applied to a function and a value, it gives the value for zero and the function of the chain of the predecessor otherwise."

forcedTerm::usage = "forcedTerm[term, receiver] gives the named term that computes the numeral term to its end and then applies receiver to \
the same numeral, built anew from successors."

$zeroTerm::usage = "$zeroTerm is the Church numeral zero. It is also the chain of zero and the truth value False."

$trueTerm::usage = "$trueTerm is the truth value True, which gives the first of two arguments."

$identityTerm::usage = "$identityTerm is the identity function."

$selfApplication::usage = "$selfApplication is the function that applies its argument to itself. It starts a WhileLoop."

$scottSuccessor::usage = "$scottSuccessor is the function that scottNumeral applies in place of a successor."

$forceStep::usage = "$forceStep is the function that forcedTerm applies for each successor: it adds one to the numeral that the rest receives."

$differenceStep::usage = "$differenceStep is one step of differenceLoop: it removes one step from the chain of the subtrahend, or counts one \
when the chain is used up."

$halfStep::usage = "$halfStep is one step of the loop that halves a numeral: it counts every second step."

$walkStep::usage = "$walkStep is one step of the walk along a history: it goes on with the rest of the list."

differenceLoop::usage = "differenceLoop[left, right, receiver] gives the named term that applies receiver to the rest of a chain and to the \
numeral of left minus right, or zero when right is larger."

countdownStart::usage = "countdownStart[dividend, divisor] gives the named term of the chain that a division counts down between two multiples: \
the chain of one less than divisor, or of dividend when divisor is zero, so that no multiple is met."

divisionStep::usage = "divisionStep[dividend, divisor] gives the named term of one step of a division: it adds one to the remainder, or adds \
one to the quotient and starts the remainder again when the countdown is used up."

divisionLoop::usage = "divisionLoop[dividend, divisor, receiver] gives the named term that applies receiver to the quotient, the remainder and \
the countdown of dividend divided by divisor. A zero divisor gives the quotient zero and the remainder dividend."

valueTerm::usage = "valueTerm[value] gives the named term of a value: canonicalValue[term], which is a variable, a constant or successors of \
one and is cheap to use many times, or lazyValue[term], a direct combination that should be used once."

successorValue::usage = "successorValue[value] gives the value of the successor of value. The successor of a canonical value is canonical."

lightExpressionQ::usage = "lightExpressionQ[expression] gives True when expression is built only from Var, Acc, Idx, Const, Succ, Pred, Add, Mul \
and Ifz, so that it is written as one direct term, and False otherwise."

lightValue::usage = "lightValue[expression, environment] gives the value of a light expression as a direct term. environment gives the values \
bound to \"Input\", \"Accumulator\" and \"Index\"."

bindingUses::usage = "bindingUses[symbol, expression] gives how often one evaluation of expression can use the binding of Var or Acc around it: \
0, 1, or 2 for more than once. A use inside the step of a loop counts as more than once."

canonicalResultQ::usage = "canonicalResultQ[expression, input] gives True when the value of expression is canonical once Acc and Idx are, \
so that handing it on needs no forcing, and False for a direct combination. input says whether Var is canonical."

forcedLoopQ::usage = "forcedLoopQ[step] gives True when a loop with this step keeps its accumulator canonical: the step uses Acc more than \
once, or its value is canonical anyway."

repeatedUses::usage = "repeatedUses[count] gives 2 when count is positive and 0 otherwise: the uses of a binding by a part that runs many times."

compiledFrames::usage = "compiledFrames[code] gives the frames of compiled[frames, value]."

compiledValue::usage = "compiledValue[code] gives the value of compiled[frames, value]."

compiledTerm::usage = "compiledTerm[code] gives the named term of the value of compiled[frames, value]."

assembled::usage = "assembled[code, finish] gives the named term of compiled[frames, value] followed by finish[value]: each frame is wrapped \
around the term of the frames after it."

delivery::usage = "delivery[receiver, value] gives the named term that applies receiver to a canonical numeral of value: at once for a canonical \
value, and after forcing a lazy one."

bindingTerm::usage = "bindingTerm[value, body] gives the named term body[term] for a canonical numeral term of value, forcing a lazy value first. \
body is a Function."

mapValue::usage = "mapValue[code, change] gives compiled code with the same frames and the value change[value]."

combineValues::usage = "combineValues[left, right, combine] gives compiled code with the frames of left and then right and the value \
combine[left value, right value]."

sequenceCompiled::usage = "sequenceCompiled[first, second] gives compiled code with the frames of first and then second and the value of second."

canonicalCompiled::usage = "canonicalCompiled[code] gives compiled code whose value is canonical, with a frame that forces a lazy value."

sharedCompiled::usage = "sharedCompiled[code] gives compiled code whose value is a variable or a small constant, so that its term can be \
written many times: a lazy value is forced and another canonical term is bound to a variable."

monusCompiled::usage = "monusCompiled[left, right] gives the compiled code of the truncated difference of two compiled operands."

halfCompiled::usage = "halfCompiled[code] gives the compiled code of half of a compiled operand."

divisionCompiled::usage = "divisionCompiled[left, right, head] gives the compiled code of the remainder or the quotient of two compiled \
operands with variable or small constant values. head is Rem or Quot."

branchCompiled::usage = "branchCompiled[test, zero, positive] gives the compiled code of a choice between two compiled branches by a compiled test."

smallReceiverQ::usage = "smallReceiverQ[term] gives True when the named term is small enough to be written once in each branch of a choice, \
and False otherwise."

branchTerm::usage = "branchTerm[test, zero, positive, result, rest] gives the named term of a choice whose result is bound to the variable result \
in rest. A rest that only returns the result or hands it to a small term needs no join."

lookupCompiled::usage = "lookupCompiled[code, history] gives the compiled code that reads the entry of a history at the compiled index. \
history is historyBinding[index, entries] with the variables of the current index and of the list of earlier values, newest first."

compileNode::usage = "compileNode[expression, environment] gives compiled[frames, value] for a Recursor expression. Each frame is a Function \
that wraps the computation of one part around the term of what follows, and value is the result, which may use variables that the frames bind. \
environment gives the values bound to \"Input\", \"Accumulator\" and \"Index\" and the binding of \"History\"."

computedNode::usage = "computedNode[expression, environment] gives compiled[frames, value] for a Recursor expression that is not one direct term."

occurrences::usage = "occurrences[term, bound] gives the number of times the variable bound occurs in the named term."

nestedOccurrenceQ::usage = "nestedOccurrenceQ[term, bound] gives True when the variable bound occurs inside an abstraction of the named term, \
and False otherwise."

inlineQ::usage = "inlineQ[bound, body, argument] gives True when the application of abstraction[bound, body] to argument can be contracted \
without growing the term or repeating work: the argument is dropped, is a variable, or is used once where it is a value or cannot be repeated."

shrunkTerm::usage = "shrunkTerm[term] gives the named term with every such application contracted."

normalReport::usage = "normalReport[term, property, options] gives the property of the normal form of a closed lambda term within the limits \
that the options of NormalizeRecursor set."

(* ::Section:: *)
(*Options*)

Options[NormalizeRecursor] = {
	"Sharing" -> True,
	"MaxSteps" -> 100000,
	"TimeLimit" -> 5,
	"MemoryLimit" -> 268435456
}

(* ::Section:: *)
(*Function Definitions*)

$namedTerm = _variable | _abstraction | _application | _constant | _closedTerm

$inlineConstant = 3

$literalConstant = 32

$joinSize = 24

$normalProperty = "NormalForm" | "Steps" | "BetaReductions" | All

(* ::Subsection:: *)
(*Named terms*)

(* Named intermediate terms make binding explicit. Only the final pass numbers variables. *)
newVariable[] := variable[++$variableCount]

bindOne[body_Function] := With[{bound = newVariable[]}, abstraction[bound, body[bound]]]
bindTwo[body_Function] := bindOne[Function[first, bindOne[Function[second, body[first, second]]]]]
bindThree[body_Function] := bindOne[Function[first, bindTwo[Function[{second, third}, body[first, second, third]]]]]

curriedCall[head : $namedTerm, arguments__] := Fold[application, head, {arguments}]

(* The index of a variable is the number of abstractions from its use up to its binder. scope gives the
   depth of each binder. A frame on the stack says what to do with the term that was just built. *)
indexStep[convert[abstraction[bound_, body_], depth_, scope_, stack_]] :=
	convert[body, depth + 1, Append[scope, bound -> depth + 1], {abstractionFrame, stack}]
indexStep[convert[application[head_, argument_], depth_, scope_, stack_]] := convert[head, depth, scope, {argumentFrame[argument, depth, scope], stack}]
indexStep[convert[bound_variable, depth_, scope_, stack_]] := built[depth - scope[bound] + 1, stack]
indexStep[convert[constant[count_], _, _, stack_]] := built[numeralConstant[count], stack]
indexStep[convert[closedTerm[term_], _, _, stack_]] := built[term, stack]
indexStep[built[term_, {abstractionFrame, rest_}]] := built[\[FormalLambda][term], rest]
indexStep[built[term_, {argumentFrame[argument_, depth_, scope_], rest_}]] := convert[argument, depth, scope, {applicationFrame[term], rest}]
indexStep[built[term_, {applicationFrame[head_], rest_}]] := built[head[term], rest]
indexStep[built[term_, {}]] := finished[term]

convertingQ[_finished] := False
convertingQ[_] := True

toIndices[term : $namedTerm] := First @ NestWhile[indexStep, convert[term, 0, <||>, {}], convertingQ]

closedCombinator[body_Function] := Block[{$variableCount = 0}, closedTerm[toIndices[body[]]]]

(* A numeral written out is as deep as its value, and a term a hundred thousand deep is more than parts of the
   kernel survive. Ten times a numeral is the numeral applied to ten applications of the function, so each digit
   adds a term of constant depth: the digit as applications, around the higher digits applied to tenfold steps. *)
numeralConstant[count_Integer?NonNegative] /; count <= $literalConstant := recursorChurchNumeral[count]
numeralConstant[count_Integer?NonNegative] := Module[{digits = IntegerDigits[count]},
	Fold[
		Function[{higher, digit}, \[FormalLambda][\[FormalLambda][Nest[2, higher[\[FormalLambda][Nest[3, 1, 10]]][1], digit]]]],
		recursorChurchNumeral[First[digits]],
		Rest[digits]
	]
]

(* ::Subsection:: *)
(*Numerals*)

iterated[constant[count_Integer], function : $namedTerm, start : $namedTerm] /; count <= $inlineConstant :=
	Nest[Function[inner, application[function, inner]], start, count]
iterated[term : $namedTerm, function : $namedTerm, start : $namedTerm] := curriedCall[term, function, start]

successorTerm[term : $namedTerm] := bindTwo[Function[{function, start}, application[function, iterated[term, function, start]]]]

predecessorTerm[term : $namedTerm] := bindTwo[Function[{function, start},
	curriedCall[term,
		bindTwo[Function[{pending, selector}, application[selector, application[pending, function]]]],
		bindOne[Function[ignored, start]],
		$identityTerm
	]
]]

sumTerm[left : $namedTerm, right : $namedTerm] := bindTwo[Function[{function, start}, iterated[left, function, iterated[right, function, start]]]]

productTerm[left : $namedTerm, right : $namedTerm] := bindOne[Function[function, application[left, application[right, function]]]]

pairTerm[left : $namedTerm, right : $namedTerm] := bindOne[Function[selector, curriedCall[selector, left, right]]]

zeroTest[test : $namedTerm, zero : $namedTerm, positive : $namedTerm] := curriedCall[test, bindOne[Function[ignored, positive]], zero]

$zeroTerm = closedCombinator[Function[{}, bindTwo[Function[{function, start}, start]]]]

$trueTerm = closedCombinator[Function[{}, bindTwo[Function[{first, second}, first]]]]

$identityTerm = closedCombinator[Function[{}, bindOne[Function[value, value]]]]

$selfApplication = closedCombinator[Function[{}, bindOne[Function[value, application[value, value]]]]]

$scottSuccessor = closedCombinator[Function[{}, bindThree[Function[{lower, function, start}, application[function, lower]]]]]

scottNumeral[term : $namedTerm] := curriedCall[term, $scottSuccessor, $zeroTerm]

(* A numeral applied to this step and a receiver walks down its successors and hands the receiver the same
   number, built from successors of zero. The numeral is at the head of the term while this happens, so it is
   computed once, here, under any reduction order; the receiver holds a numeral that costs its value to use. *)
$forceStep = closedCombinator[Function[{}, bindTwo[Function[{rest, count}, application[rest, successorTerm[count]]]]]]

forcedTerm[term : $namedTerm, receiver : $namedTerm] := curriedCall[term, $forceStep, receiver, $zeroTerm]

(* ::Subsection:: *)
(*Arithmetic that is computed*)

(* The minuend drives the loop. Each step takes one step off the chain of the subtrahend, and counts one
   once that chain is used up, so the count is the truncated difference after as many steps as the minuend. *)
$differenceStep = closedCombinator[Function[{}, bindThree[Function[{rest, chain, count},
	curriedCall[chain,
		bindOne[Function[lower, curriedCall[rest, lower, count]]],
		curriedCall[rest, $zeroTerm, successorTerm[count]]
	]
]]]]

differenceLoop[left : $namedTerm, right : $namedTerm, receiver : $namedTerm] := curriedCall[left, $differenceStep, receiver, scottNumeral[right], $zeroTerm]

$halfStep = closedCombinator[Function[{}, bindThree[Function[{rest, half, pending},
	curriedCall[pending, curriedCall[rest, successorTerm[half], $zeroTerm], curriedCall[rest, half, $trueTerm]]
]]]]

countdownStart[dividend : $namedTerm, divisor : $namedTerm] := curriedCall[divisor,
	bindOne[Function[ignored, curriedCall[scottNumeral[divisor], $identityTerm, $zeroTerm]]],
	scottNumeral[dividend]
]

divisionStep[dividend : $namedTerm, divisor : $namedTerm] := bindOne[Function[rest, bindThree[Function[{quotient, remainder, countdown},
	curriedCall[countdown,
		bindOne[Function[lower, curriedCall[rest, quotient, successorTerm[remainder], lower]]],
		curriedCall[rest, successorTerm[quotient], $zeroTerm, countdownStart[dividend, divisor]]
	]
]]]]

divisionLoop[dividend : $namedTerm, divisor : $namedTerm, receiver : $namedTerm] :=
	curriedCall[dividend, divisionStep[dividend, divisor], receiver, $zeroTerm, $zeroTerm, countdownStart[dividend, divisor]]

$walkStep = closedCombinator[Function[{}, bindTwo[Function[{rest, entries},
	application[entries, bindTwo[Function[{entry, earlier}, application[rest, earlier]]]]
]]]]

(* ::Subsection:: *)
(*Values*)

valueTerm[canonicalValue[term_]] := term
valueTerm[lazyValue[term_]] := term

successorValue[canonicalValue[term_]] := canonicalValue[successorTerm[term]]
successorValue[lazyValue[term_]] := lazyValue[successorTerm[term]]

lightExpressionQ[Var | Acc | Idx | _Const] := True
lightExpressionQ[(Succ | Pred)[argument_]] := lightExpressionQ[argument]
lightExpressionQ[(Add | Mul)[left_, right_]] := lightExpressionQ[left] && lightExpressionQ[right]
lightExpressionQ[Ifz[condition_, zero_, positive_]] := lightExpressionQ[condition] && lightExpressionQ[zero] && lightExpressionQ[positive]
lightExpressionQ[___] := False

lightValue[Var, environment_Association] := environment["Input"]
lightValue[Acc, environment_Association] := environment["Accumulator"]
lightValue[Idx, environment_Association] := environment["Index"]
lightValue[Const[count_], _Association] := canonicalValue[constant[count]]
lightValue[Succ[argument_], environment_Association] := successorValue[lightValue[argument, environment]]
lightValue[Pred[argument_], environment_Association] := lazyValue[predecessorTerm[valueTerm[lightValue[argument, environment]]]]
lightValue[Add[left_, right_], environment_Association] :=
	lazyValue[sumTerm[valueTerm[lightValue[left, environment]], valueTerm[lightValue[right, environment]]]]
lightValue[Mul[left_, right_], environment_Association] :=
	lazyValue[productTerm[valueTerm[lightValue[left, environment]], valueTerm[lightValue[right, environment]]]]
lightValue[Ifz[condition_, zero_, positive_], environment_Association] := lazyValue[zeroTest[
	valueTerm[lightValue[condition, environment]],
	valueTerm[lightValue[zero, environment]],
	valueTerm[lightValue[positive, environment]]
]]

(* A value that is used once may stay a direct term. A value that is used again must be a numeral of
   successors, or every use would repeat the work of the term, and a loop would repeat it at every turn. *)
repeatedUses[count_Integer] := If[count > 0, 2, 0]

bindingUses[symbol : (Var | Acc), atom : (Var | Acc | Idx | _Const)] := Boole[symbol === atom]
bindingUses[symbol : (Var | Acc), Ifz[condition_, zero_, positive_]] :=
	Min[2, bindingUses[symbol, condition] + Max[bindingUses[symbol, zero], bindingUses[symbol, positive]]]
bindingUses[symbol : (Var | Acc), Let[value_, body_]] := Min[2, bindingUses[symbol, value] + If[symbol === Var, 0, bindingUses[symbol, body]]]
bindingUses[symbol : (Var | Acc), (Iter | Rec)[count_, base_, step_]] :=
	Min[2, bindingUses[symbol, count] + bindingUses[symbol, base] + If[symbol === Acc, 0, repeatedUses[bindingUses[symbol, step]]]]
bindingUses[symbol : (Var | Acc), CoRec[count_, step_]] := Min[2, bindingUses[symbol, count] + repeatedUses[bindingUses[symbol, step]]]
bindingUses[symbol : (Var | Acc), WhileLoop[base_, condition_, step_]] := Min[
	2,
	bindingUses[symbol, base] + If[symbol === Acc, 0, repeatedUses[bindingUses[symbol, condition] + bindingUses[symbol, step]]]
]
bindingUses[symbol : (Var | Acc), expression : _[__]] := Min[2, Total[Map[Function[part, bindingUses[symbol, part]], List @@ expression]]]

(* A loop passes its accumulator on as it is when the step uses it once and gives a direct combination. A step
   whose value is canonical anyway keeps the accumulator canonical at no cost. *)
canonicalResultQ[Var, input : (True | False)] := input
canonicalResultQ[Acc | Idx | _Const, True | False] := True
canonicalResultQ[Succ[argument_], input : (True | False)] := canonicalResultQ[argument, input]
canonicalResultQ[(Monus | Half | Rem | Quot | CGet | WhileLoop | CoRec)[__], True | False] := True
canonicalResultQ[Let[value_, body_], input : (True | False)] :=
	canonicalResultQ[body, bindingUses[Var, body] > 1 || canonicalResultQ[value, input]]
canonicalResultQ[expression : Ifz[_, zero_, positive_], input : (True | False)] :=
	! lightExpressionQ[expression] && canonicalResultQ[zero, input] && canonicalResultQ[positive, input]
canonicalResultQ[Iter[_, _, step_], True | False] := forcedLoopQ[step] && ! (bindingUses[Acc, step] <= 1 && lightExpressionQ[step])
canonicalResultQ[Rec[_, _, step_], True | False] := forcedLoopQ[step]
canonicalResultQ[_, True | False] := False

forcedLoopQ[step : (_Symbol | _[__])] := bindingUses[Acc, step] > 1 || canonicalResultQ[step, True]

(* ::Subsection:: *)
(*Compiled code*)

compiledFrames[compiled[frames_List, _]] := frames
compiledValue[compiled[_List, value_]] := value
compiledTerm[compiled[_List, value_]] := valueTerm[value]

assembled[compiled[frames_List, value_], finish : (_Function | valueTerm)] :=
	Fold[Function[{rest, frame}, frame[rest]], finish[value], Reverse[Flatten[frames]]]

delivery[receiver : $namedTerm, canonicalValue[term_]] := application[receiver, term]
delivery[receiver : $namedTerm, lazyValue[term_]] := forcedTerm[term, receiver]

bindingTerm[canonicalValue[term_], body_Function] := body[term]
bindingTerm[lazyValue[term_], body_Function] := forcedTerm[term, bindOne[body]]

mapValue[compiled[frames_List, value_], change : (_Function | successorValue)] := compiled[frames, change[value]]

combineValues[compiled[leftFrames_List, leftValue_], compiled[rightFrames_List, rightValue_], combine_Function] :=
	compiled[{leftFrames, rightFrames}, combine[leftValue, rightValue]]

sequenceCompiled[compiled[firstFrames_List, _], compiled[secondFrames_List, value_]] := compiled[{firstFrames, secondFrames}, value]

canonicalCompiled[code : compiled[_List, _canonicalValue]] := code
canonicalCompiled[compiled[frames_List, lazyValue[term_]]] := With[{bound = newVariable[]},
	compiled[{frames, Function[rest, forcedTerm[term, abstraction[bound, rest]]]}, canonicalValue[bound]]
]

sharedCompiled[code : compiled[_List, canonicalValue[_variable]]] := code
sharedCompiled[code : compiled[_List, canonicalValue[constant[count_]]]] /; count <= $inlineConstant := code
sharedCompiled[compiled[frames_List, canonicalValue[term_]]] := With[{bound = newVariable[]},
	compiled[{frames, Function[rest, application[abstraction[bound, rest], term]]}, canonicalValue[bound]]
]
sharedCompiled[code : compiled[_List, _lazyValue]] := canonicalCompiled[code]

monusCompiled[compiled[leftFrames_List, left_], compiled[rightFrames_List, right_]] := Module[{chain = newVariable[], difference = newVariable[]},
	compiled[
		{leftFrames, rightFrames, Function[rest, differenceLoop[valueTerm[left], valueTerm[right], abstraction[chain, abstraction[difference, rest]]]]},
		canonicalValue[difference]
	]
]

halfCompiled[compiled[frames_List, value_]] := Module[{half = newVariable[], pending = newVariable[]},
	compiled[
		{frames, Function[rest, curriedCall[valueTerm[value], $halfStep, abstraction[half, abstraction[pending, rest]], $zeroTerm, $zeroTerm]]},
		canonicalValue[half]
	]
]

divisionCompiled[compiled[leftFrames_List, canonicalValue[dividend_]], compiled[rightFrames_List, canonicalValue[divisor_]], head : (Rem | Quot)] :=
	Module[{quotient = newVariable[], remainder = newVariable[], countdown = newVariable[]},
		compiled[
			{
				leftFrames, rightFrames,
				Function[rest, divisionLoop[dividend, divisor, abstraction[quotient, abstraction[remainder, abstraction[countdown, rest]]]]]
			},
			canonicalValue[If[head === Rem, remainder, quotient]]
		]
	]

smallReceiverQ[term : $namedTerm] := LeafCount[term] <= $joinSize
smallReceiverQ[___] := False

(* The term after a choice is written once. A choice at the end returns the value of its branch, a small
   receiver is written in both branches, and anything else is bound to a variable that both branches call. *)
branchTerm[test : $namedTerm, zero_compiled, positive_compiled, result_variable, result_variable] :=
	zeroTest[test, assembled[zero, valueTerm], assembled[positive, valueTerm]]
branchTerm[test : $namedTerm, zero_compiled, positive_compiled, result_variable, application[receiver_?smallReceiverQ, result_variable]] /; FreeQ[receiver, result] :=
	zeroTest[test, assembled[zero, Function[value, delivery[receiver, value]]], assembled[positive, Function[value, delivery[receiver, value]]]]
branchTerm[test : $namedTerm, zero_compiled, positive_compiled, result_variable, rest : $namedTerm] := With[{join = newVariable[]},
	application[
		abstraction[join, zeroTest[
			test,
			assembled[zero, Function[value, delivery[join, value]]],
			assembled[positive, Function[value, delivery[join, value]]]
		]],
		abstraction[result, rest]
	]
]

branchCompiled[compiled[frames_List, test_], zero_compiled, positive_compiled] := With[{result = newVariable[]},
	compiled[{frames, Function[rest, branchTerm[valueTerm[test], zero, positive, result, rest]]}, canonicalValue[result]]
]

(* The history of a CoRec is a list of its values, newest first. The entry for an index is as many steps
   down the list as the current index is ahead of it, and one more entry at the front gives zero for an
   index that is not computed yet. *)
lookupCompiled[compiled[frames_List, position_], historyBinding[index_variable, history_variable]] := Module[{
	chain = newVariable[], stepsBack = newVariable[], entries = newVariable[], entry = newVariable[], earlier = newVariable[]
},
	compiled[
		{
			frames,
			Function[rest, differenceLoop[index, valueTerm[position], abstraction[chain, abstraction[stepsBack, rest]]]],
			Function[rest, curriedCall[stepsBack,
				$walkStep,
				abstraction[entries, application[entries, abstraction[entry, abstraction[earlier, rest]]]],
				pairTerm[$zeroTerm, history]
			]]
		},
		canonicalValue[entry]
	]
]

(* ::Subsection:: *)
(*Constructs*)

compileNode[expression : (_Symbol | _[__]), environment_Association] := If[lightExpressionQ[expression],
	compiled[{}, lightValue[expression, environment]],
	computedNode[expression, environment]
]

computedNode[Succ[argument_], environment_Association] := mapValue[compileNode[argument, environment], successorValue]
computedNode[Pred[argument_], environment_Association] :=
	mapValue[compileNode[argument, environment], Function[value, lazyValue[predecessorTerm[valueTerm[value]]]]]
computedNode[Add[left_, right_], environment_Association] := combineValues[
	compileNode[left, environment], compileNode[right, environment],
	Function[{first, second}, lazyValue[sumTerm[valueTerm[first], valueTerm[second]]]]
]
computedNode[Mul[left_, right_], environment_Association] := combineValues[
	compileNode[left, environment], compileNode[right, environment],
	Function[{first, second}, lazyValue[productTerm[valueTerm[first], valueTerm[second]]]]
]

computedNode[Monus[left_, right_], environment_Association] := monusCompiled[compileNode[left, environment], compileNode[right, environment]]
computedNode[Half[argument_], environment_Association] := halfCompiled[compileNode[argument, environment]]
computedNode[(head : (Rem | Quot))[left_, right_], environment_Association] :=
	divisionCompiled[sharedCompiled[compileNode[left, environment]], sharedCompiled[compileNode[right, environment]], head]

(* Only the selected branch is computed. *)
computedNode[Ifz[condition_, zero_, positive_], environment_Association] :=
	branchCompiled[compileNode[condition, environment], compileNode[zero, environment], compileNode[positive, environment]]

(* The bound value is computed before the body, including when the body ignores it. *)
computedNode[Let[value_, body_], environment_Association] := Module[{bound},
	bound = If[bindingUses[Var, body] <= 1, compileNode[value, environment], sharedCompiled[compileNode[value, environment]]];
	sequenceCompiled[bound, compileNode[body, Append[environment, "Input" -> compiledValue[bound]]]]
]

(* A step that is one direct term and uses Acc once is applied by the count itself, as a Church numeral
   applies a function. Another step passes its result to the next turn: as it is when it uses Acc once and
   gives a direct combination, and as a numeral of successors otherwise. *)
computedNode[Iter[count_, base_, step_], environment_Association] := Module[{
	counted = compileNode[count, environment], initial = compileNode[base, environment], uses = bindingUses[Acc, step],
	lazy = ! forcedLoopQ[step], rest = newVariable[], accumulator = newVariable[], result = newVariable[], body
},
	If[uses <= 1 && lightExpressionQ[step],
		body = lightValue[step, Append[environment, "Accumulator" -> lazyValue[accumulator]]];
		compiled[
			{compiledFrames[counted], compiledFrames[initial]},
			lazyValue[curriedCall[compiledTerm[counted], abstraction[accumulator, valueTerm[body]], compiledTerm[initial]]]
		],
		initial = If[lazy, initial, canonicalCompiled[initial]];
		body = compileNode[step, Append[environment, "Accumulator" -> If[lazy, lazyValue, canonicalValue][accumulator]]];
		compiled[
			{compiledFrames[counted], compiledFrames[initial], Function[after, curriedCall[compiledTerm[counted],
				abstraction[rest, abstraction[accumulator, assembled[body, Function[value,
					If[lazy, application[rest, valueTerm[value]], delivery[rest, value]]
				]]]],
				abstraction[result, after],
				compiledTerm[initial]
			]]},
			If[lazy, lazyValue, canonicalValue][result]
		]
	]
]

computedNode[Rec[count_, base_, step_], environment_Association] := Module[{
	counted = compileNode[count, environment], initial = compileNode[base, environment], lazy = ! forcedLoopQ[step],
	rest = newVariable[], index = newVariable[], accumulator = newVariable[], last = newVariable[], result = newVariable[], body
},
	initial = If[lazy, initial, canonicalCompiled[initial]];
	body = compileNode[
		step,
		Join[environment, <|"Index" -> canonicalValue[index], "Accumulator" -> If[lazy, lazyValue, canonicalValue][accumulator]|>]
	];
	compiled[
		{compiledFrames[counted], compiledFrames[initial], Function[after, curriedCall[compiledTerm[counted],
			abstraction[rest, abstraction[index, abstraction[accumulator, assembled[body, Function[value,
				If[lazy, application[application[rest, successorTerm[index]], valueTerm[value]], delivery[application[rest, successorTerm[index]], value]]
			]]]]],
			abstraction[last, abstraction[result, after]],
			$zeroTerm,
			compiledTerm[initial]
		]]},
		If[lazy, lazyValue, canonicalValue][result]
	]
]

computedNode[CoRec[count_, step_], environment_Association] := Module[{
	counted = compileNode[count, environment], rest = newVariable[], index = newVariable[], history = newVariable[],
	last = newVariable[], entries = newVariable[], result = newVariable[], earlier = newVariable[], body
},
	body = compileNode[step, Join[environment, <|"Index" -> canonicalValue[index], "History" -> historyBinding[index, history]|>]];
	compiled[
		{compiledFrames[counted], Function[after, curriedCall[successorTerm[compiledTerm[counted]],
			abstraction[rest, abstraction[index, abstraction[history, assembled[body, Function[value,
				bindingTerm[value, Function[stored, curriedCall[rest, successorTerm[index], pairTerm[stored, history]]]]
			]]]]],
			abstraction[last, abstraction[entries, application[entries, abstraction[result, abstraction[earlier, after]]]]],
			$zeroTerm,
			$zeroTerm
		]]},
		canonicalValue[result]
	]
]

computedNode[CGet[index_], environment_Association] := lookupCompiled[compileNode[index, environment], environment["History"]]

(* The loop function is applied to itself, so that it can call itself again; a condition of zero ends the loop
   with the code that follows it. *)
computedNode[WhileLoop[base_, condition_, step_], environment_Association] := Module[{
	initial = canonicalCompiled[compileNode[base, environment]], loop = newVariable[], accumulator = newVariable[], scope, test, body
},
	scope = Append[environment, "Accumulator" -> canonicalValue[accumulator]];
	test = compileNode[condition, scope];
	body = compileNode[step, scope];
	compiled[
		{compiledFrames[initial], Function[after, curriedCall[$selfApplication,
			abstraction[loop, abstraction[accumulator, assembled[test, Function[value,
				zeroTest[valueTerm[value], after, assembled[body, Function[next, delivery[application[loop, loop], next]]]]
			]]]],
			compiledTerm[initial]
		]]},
		canonicalValue[accumulator]
	]
]

(* ::Subsection:: *)
(*Contraction at compile time*)

(* ReplaceAll is safe on a term of any depth, which Count with a level specification is not. *)
occurrences[term : $namedTerm, bound_variable] := Module[{count = 0},
	ReplaceAll[term, bound :> With[{seen = ++count}, seen /; True]];
	count
]

nestedOccurrenceQ[term : $namedTerm, bound_variable] := ! FreeQ[term, abstraction[_, inner_] /; ! FreeQ[inner, bound]]

inlineQ[bound_variable, body : $namedTerm, argument : $namedTerm] := Module[{count = occurrences[body, bound]},
	Or[
		count === 0,
		MatchQ[argument, _variable],
		count === 1 && (MatchQ[argument, _abstraction | _constant | _closedTerm] || ! nestedOccurrenceQ[body, bound])
	]
]

shrunkTerm[term : $namedTerm] := FixedPoint[
	Function[current,
		ReplaceAll[current, application[abstraction[bound_, body_], argument_] /; inlineQ[bound, body, argument] :> ReplaceAll[body, bound -> argument]]
	],
	term
]

(* ::Subsection:: *)
(*Public functions*)

(* The compiler recurses on the nesting of the program, which RecursorProgramQ bounds; the limit is raised to leave room for it. *)
CompileRecursor[program_?RecursorProgramQ] := Block[{$variableCount = 0, $RecursionLimit = Max[$RecursionLimit, 4096]},
	Module[{input = newVariable[], code},
		code = compileNode[program, <|"Input" -> canonicalValue[input]|>];
		toIndices[shrunkTerm[abstraction[input, assembled[code, valueTerm]]]]
	]
]
CompileRecursor[___] := invalidArgumentsFailure[CompileRecursor]

normalReport[term : (_Integer | _[_]), property : $normalProperty, options_List] := Enclose @ Module[{sharing, steps, seconds, bytes},
	sharing = ConfirmMatch[OptionValue[NormalizeRecursor, options, "Sharing"], True | False, "Sharing must be True or False."];
	steps = OptionValue[NormalizeRecursor, options, "MaxSteps"];
	seconds = OptionValue[NormalizeRecursor, options, "TimeLimit"];
	bytes = OptionValue[NormalizeRecursor, options, "MemoryLimit"];
	ConfirmAssert[recursorBudgetQ[steps, seconds, bytes], "Invalid step, time or memory limit."];
	recursorReportProperty[recursorLambdaReport[term, "NormalForm", sharing, steps, seconds, bytes], "NormalForm", property]
]

NormalizeRecursor[program_?RecursorProgramQ, opts : OptionsPattern[]] := normalReport[CompileRecursor[program], "NormalForm", {opts}]
NormalizeRecursor[program_?RecursorProgramQ, property : $normalProperty, opts : OptionsPattern[]] := normalReport[CompileRecursor[program], property, {opts}]
NormalizeRecursor[term_?recursorLambdaTermQ, opts : OptionsPattern[]] := normalReport[recursorLambdaTerm[term], "NormalForm", {opts}]
NormalizeRecursor[term_?recursorLambdaTermQ, property : $normalProperty, opts : OptionsPattern[]] :=
	normalReport[recursorLambdaTerm[term], property, {opts}]
NormalizeRecursor[___] := invalidArgumentsFailure[NormalizeRecursor]
