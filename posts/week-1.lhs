---
title: W1 - Course Logistics, FP Review & Haskell Intro
published: 2027-01-04
---

> module Lib where
> import System.Random ( mkStdGen, Random(randoms) )
> import Data.List ()

W1A: Course Logistics + FP Review
================================================================================

Course Notes & Logistics
--------------------------------------------------------------------------------

+ Review the [Syllabus](/syllabus.html)
+ Get signed up for
  + [Piazza](https://piazza.com/ubc.ca/mxz4mnfnt4j4mc)
  + [PrairieLearn](https://us.prairielearn.com/pl/course_instance/XXXXXX).
+ **Before the next lecture**
  + Install GHC/GHCi via `/resources.html`
  + Read [CIS 194 Lecture 1](https://www.cis.upenn.edu/~cis194/spring13/lectures/01-intro.html).

Playing With Some Building Blocks
--------------------------------------------------------------------------------

As with most languages, Haskell lets us give names to values:

> x = 42
> y = 'A'
> notTrue = False

Try these in `ghci`:

```haskell
y
:type y
```

Check the other variables' types and values as well.

(*Exercise!*)

> s = "spam"
> doubleS = s <> s

Strings in Haskell are lists of characters (`[Char]`).[^strings]

Definition or Assignment?
--------------------------------------------------------------------------------

A Haskell program is an expression to evaluate, not a sequence of statements to
execute. In C, `x = 5` mutates a memory slot; in Haskell, `x = 5` binds `x`
to the expression `5`.

Try uncommenting and reloading (`:r`):[^ghci]

> {- x = 525600 -}

Why does this fail?

(*Exercise!*)

Values or Expressions
--------------------------------------------------------------------------------

> n = 10 + 2
> m = 25 `div` 3  -- equivalent to div 25 3
> o = (/) 25 3    -- equivalent to 25 / 3

Define a few expressions, inspect their values and types, and try to write a
definition that compiles/loads without error but fails when evaluated
(e.g., using `div` or `head`).

(*Exercise!*)

Type Inference
--------------------------------------------------------------------------------

Haskell infers expression types from constraints. Try the out-of-class
type-inference exercise and post questions on Piazza.

Building Up Functions
--------------------------------------------------------------------------------

> add1 :: Int -> Int
> add1 n = n + 1
>
> add1' :: Int -> Int
> add1' = succ
>
> add1'' :: Int -> Int
> add1'' = \n -> succ n

`nthOdd` (direct and recursive):

> -- >>> nthOdd 1
> -- 1
> --
> -- >>> nthOdd 2
> -- 3
>
> nthOdd :: Int -> Int
> nthOdd n = 2 * n - 1
>
> nthOdd' :: Int -> Int
> nthOdd' 1 = 1
> nthOdd' n = 2 + nthOdd' (n - 1)

`oneTrue` (Boolean combinators):

> oneTrue :: Bool -> Bool -> Bool -> Bool
> oneTrue b1 b2 b3 = (b1 && not (b2 || b3)) ||
>                    (b2 && not (b1 || b3)) ||
>                    (b3 && not (b1 || b2))

Pattern Matching & Guards
--------------------------------------------------------------------------------

> myHead :: [a] -> a
> myHead (x:_) = x
>
> myNot :: Bool -> Bool
> myNot True = False
> myNot False = True
>
> oneTrue' :: Bool -> Bool -> Bool -> Bool
> oneTrue' True False False = True
> oneTrue' False True False = True
> oneTrue' False False True = True
> oneTrue' _ _ _ = False

See [Haskell Guards](https://en.wikibooks.org/wiki/Haskell/Control_structures#if_and_guards_revisited)
for additional branching syntax.

(*Exercise:* Boolean-list interpretation using `[]`, `(x:xs)`, and
`[True, False]`.)

Recursive Functions
--------------------------------------------------------------------------------

> doubleAll :: [Int] -> [Int]
> doubleAll [] = []
> doubleAll (x:xs) = 2*x : doubleAll xs
>
> intersperse :: Char -> [Char] -> [Char]
> intersperse _ [] = []
> intersperse c [c'] = [c']
> intersperse c (c':cs') = c':c:intersperse c cs'

(*Exercise:* Mystery recursive function evaluation & definition in PrairieLearn.)

---

W1B: Haskell — Higher-Order Functions + Lazy Eval
================================================================================

 Showing Off with Higher-Order Functions
--------------------------------------------------------------------------------

Functions are first-class values that can take or return other functions
(e.g., `filter`, `map`, composition `.`, and application `$`).

*Quicksort in English*

1. If the list is empty, return it.
2. Otherwise, let `p` be the first element of the list.
   Construct two sublists: everything else that is `< p` and
   everything else that is `>= p`. Quick sort each sublist
   recursively. Then return the quick-sorted `< p` list,
   followed by a list containing just `p`, followed by
   the quick-sorted `>= p` list.

*Quicksort in Haskell*

> qsort :: Ord a => [a] -> [a]
> qsort [] = []
> qsort (p:ps) = qsort (filter (< p) ps) <>
>                [p] <>
>                qsort (filter (>= p) ps)

Test `qsort` on `[]`, `[2, 4, 6, 0, 1]`, and `"mindblowing"` in `ghci`. Note
the `Ord a` constraint (ad-hoc polymorphism / type classes).

Infinite & Finite Test Data
--------------------------------------------------------------------------------

> -- | @genList cap seed@ returns an unending list of pseudorandom
> -- @Int@s in @[0, cap)@ using @seed@.
> genList :: Int -> Int -> [Int]
> genList cap = map (`mod` cap) . randoms . mkStdGen
>
> infResults :: [Int]
> infResults = qsort $ genList 10000 0
>
> randList :: Int -> [Int]
> randList n = take n $ genList n 0
>
> bigList :: [Int]
> bigList = randList 1000000

`take` has type `Int -> [a] -> [a]` (parametric polymorphism).

```c
void loop() {
  int i = 0;
  while (i < 10) {
    printf("going with i:\n");
    printf("i++\n");  // oops: that's "i++", not i++
  }
}
```

Compare `infResults` against the C `loop()` example: why does defining
`infResults` not hang until forced?

Lazy Evaluation & Caching
--------------------------------------------------------------------------------

In `ghci`:

```haskell
:set +s
last bigList
last bigList
last (qsort bigList)
take 100 (qsort bigList)
```

Haskell delays evaluation until demanded (call-by-need / lazy evaluation) and
memoizes/caches thunk results once forced.[^caching]

*User-Defined Control Structures*

> myIf :: Bool -> a -> a -> a
> myIf True consequent _ = consequent
> myIf False _ alternative = alternative
>
> a = 0
> b = 3
> result = myIf (a /= 0) (b `div` a) 0

Compare this with the strict/eager evaluation in C, where both branches of a
helper call would be evaluated before entry.

Referential Transparency & No Side Effects
--------------------------------------------------------------------------------

Disallowing arbitrary side effects preserves **referential transparency**:
within a context, an expression and its value are interchangeable, aiding
reasoning, refactoring, and testing (and avoiding races in parallel
evaluation).[^no-side-effects][^parallelism][^context]

Before Next Time
--------------------------------------------------------------------------------

+ Read [Haskell Wikibook: Variables and functions](https://en.wikibooks.org/wiki/Haskell/Variables_and_functions#Local_definitions) (especially `where` and local bindings).
+ Continue A1 and In-Class Exercises on PrairieLearn; start thinking about team formation for the Term Project.
+ Optional enrichment: [In-Place QuickSort in Haskell](https://mmhaskell.com/blog/2021/8/20/quicksort-video) (note: monads are covered later in W3).

[^strings]: GHC also supports polymorphic string literals (`OverloadedStrings`)
and dedicated text types.

[^ghci]: Evaluating `x = 525600` directly at the `ghci` prompt behaves
differently from reloading a module due to REPL shadowing rules.

[^caching]: Demanding `last bigList` forces `bigList` to its end and caches the thunk; un-named REPL expressions themselves are not bound as top-level module definitions.

[^no-side-effects]: Real-world effects (I/O, timing, state) are isolated via
types rather than unchecked mutation.

[^parallelism]: "We don't even know when an expression will be evaluated. Expressions might be
evaluated out of order." Does that sound a bit like the hazards of parallelism and concurrency
to you? I wonder if strictly-functional programming is **hugely** valuable in modern programming
because of the growing importance of parallelism and concurrency.

[^context]: Within a particular context, that is. For example `x + 1` in your program
may be very different from in mine, and `x + 1` in one call to a function with `x` as
a parameter may be very different from in a different call to that function.
