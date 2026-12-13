# Translating programs into the Wolfram Language

`FromRecursor[program]` gives a `Function` that has the value of the program
at every natural number and does not finish where the program does not. This
note records how that is kept and how it was checked.

## The literal translation

Each construct has one form that evaluates as the construct does
([Translation.wl](../../Recursor/Kernel/Compilation/Translation.wl)):
truncated subtraction is `Max[a - b, 0]`, `Rem` and `Quot` keep a test where
the divisor may be 0, `Iter` is `Nest`, `Rec` is `Fold` over `Range[count]`
with the program's index as `i - 1`, `WhileLoop` is `NestWhile`, and `CoRec`
is a `Fold` over `Range[0, count]` that appends each value to an association,
which `CGet` reads with `Lookup[s, j, 0]`. Facts about the names (each is a
natural number, an index of `Rec` is at least 1, a branch of `Ifz` knows its
test) let `Simplify` drop a guard that cannot be needed.

Three choices follow from evaluation:

- Only `WhileLoop` may not finish. `Plus`, `Times` and `Max` simplify as they
  are built, so `0 x` would drop an `x` that never finishes; such an operation
  stays inactive, and a `Let` of such a value is a `With`, which evaluates it.
- `Rec` folds over `Range[count]`, from 1: TypeTheory reads that `Fold` as the
  recursor of the natural numbers, and it does not read `Range[0, count - 1]`,
  whose bound may be negative.
- The earlier form of `CoRec`, a `Module` with a memoized local function, kept
  every symbol it made: 200 calls left 200 symbols and 144 MB. The association
  leaves nothing.

Each binder takes the next name of its kind, numbered past the four letters,
so no name is bound twice where one binder is inside another. `Sum` and
`Count` scope their index dynamically, so a value is written into a body only
where no binder of the body has one of its names. While the translation is
built, a name is a symbol of the file's private context, `recursorAccumulator1`
and so on; it becomes `a` or `i` only in the final code, in the caller's
context. With the short names in a context of the paclet, a full build of the
documentation put that context on its path, and the `a` of a later page became
the translator's.

## The rewrites

The default method rewrites the literal form. Every rule is an identity at
every value its names can take, and its side conditions are proved by
`Simplify` from the facts, not tested on inputs:

- Loops that add, multiply or count are `Sum`, `Product` and `Count`; affine
  iterations and loops of exact quotients have closed forms. A loop is
  rewritten only where its start and its count always finish, since a rewrite
  may drop either.
- A closed form from `Sum`, `Product` or `RSolve` is kept only when it is
  simple and satisfies the recurrence of the loop as a symbolic identity, with
  the right first value. A loop of quotients is named only as a function known
  to be integer valued, so each quotient is exact.
- Initial values of a `CoRec` are decided by `Reduce` over the integers, only
  for tests that are polynomial: on `Quotient` and `Mod` it uses rules that are
  only generically correct, and it once solved a test it could not.
- A built-in function is used only where it is defined: `DivisorSigma` at 0
  and `Prime` at 0 keep their cases apart, written as `If[n >= 1, ...]`, the
  bound TypeTheory reads.

`TranslateRecursor`, the translator of 0.3.0 to 0.4.2, kept a rewrite when it
agreed with the interpreter on 24 inputs. Run on programs whose behavior
changes past those inputs, it gave `Prime[0]` for the search for the t-th prime
where the count reaches 0, `DivisorSigma[0, 0]` for the divisor count of a
number that reaches 0, one too few for a count from index 0, which divides 0,
and wrong values from n = 26 on for a recursion whose test holds again at
index 13, which the index reaches only past n = 25. It also wrote 0 times a
loop that never stops as 0.

## How it was checked

Both methods were compared with the interpreter on 4,800 random programs of
depth 3 to 5, half with `WhileLoop`, at the inputs 0 to 24, up to the first
input where the interpreter does not finish; there the functions either did
not finish or gave the value of a longer run. The comparison found three
errors, all fixed: the `Reduce` above, seed values that named the input
inside an association literal, which `Function` does not substitute into, and
a loop rewrite that dropped a count that never finishes. The tests of
[Translation.wlt](../../Recursor/Tests/Compilation/Translation.wlt) keep a
smaller sample and each of these cases.

## Limits

- A loop count of 2^63 or more is beyond `Nest` and `Range`. `Nest` stays
  unevaluated, but `Range` does too, and `Fold` and `Count` then work on its
  one argument: `Fold[Plus, 0, Range[2^70]]` is `2^70`. A program that reaches
  such a count takes at least that many steps and cannot be run, but there the
  function gives a wrong value instead of none. A random program whose values
  grow doubly exponentially met this at n = 4. Writing `Rec` as a `Do` over a
  `Module` local would run forever instead, and TypeTheory reads that form too;
  it would mean rewriting the loop rules.
- The side conditions trust `Simplify`, and the closed forms trust the
  identities that `Simplify` and `FullSimplify` prove.
- TypeTheory 0.92.1 reads the functions of programs without `WhileLoop`,
  except a `CoRec` that no rewrite names: it does not read a `Fold` over an
  association. It reads a `NestWhile` only where it proves that a natural
  number decreases, which it does for halving but not for a countdown by 1.
