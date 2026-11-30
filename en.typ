#import "notes.typ": note, sample, resulttable, refs, ring
#show: note.with(title:[Context-dependent exchanges in a seven-cycle zero-error code])

*Result.* We modify auxiliary codebooks in E. Inan’s explicit 700-dimensional construction [4]. The resulting independent set in the 700th strong power of the seven-cycle gives
$ Theta(C_7) > 3.2588405908346459. $
The increase in the 700th root is approximately $3.17 times 10^(-9)$. This is an arithmetic improvement to a lower bound, not a determination of the capacity. The construction uses the same final dimension, the same substitution rules and the same sizes of the modified auxiliary codebooks. What changes is which of their words are confusable with the neutral part of a gadget.

= 1. What is being optimized?
The alphabet is $ZZ/7 ZZ$. Equal or cyclically adjacent letters can be confused. Two different words can be distinguished with zero error if some coordinate difference is in ${2,3,4,5}$ modulo seven. Let $alpha_d$ be the largest size of such a pairwise distinguishable code in $d$ coordinates. Concatenating independent blocks gives the capacity lower bound $Theta(C_7) = sup_d alpha_d^(1/d) >= M^(1/d)$ for every explicit code of size $M$. We do not improve the 367-word five-coordinate code [1].

The seven-family system [2] groups independent five-coordinate words into families indexed by $B,N,A,D,O,H,V$. Inan [4] specifies codes as unions of Cartesian products of these families, followed by blockwise automorphisms of the cycle power. For a side code $J$ placed in the left input of a heterogeneous product [3], its size $j=|J|$ and the avoidance count $q=|J without N[X^0]|$ have different roles. Here $N[X^0]$ denotes the closed confusability neighborhood of the neutral reference. Keeping $j$ unchanged leaves freedom to improve $q$.

= 2. A local substitution rule
Fix a coordinate block $i$. A *context* is a string of family labels in the other blocks. Denote its Cartesian product by $P_p$ and let $U_p$ be the union of all allowed original families in block $i$ for context $p$. The code before the shared automorphisms is the union of the sets $P_p times U_p$, with the coordinates put back in their original order. Say two sets are separated if every word of one is distinguishable from every word of the other (in particular, they are disjoint).

*Lemma.* Choose contexts whose prefix products are pairwise separated. For each chosen $p$, replace $U_p$ with a set $U'_p$ of the same size. Suppose $U'_p$ is independent and separated from $U_b$ for every unmodified context $b!=p$ for which $P_p,P_b$ are not separated. The new union is independent and of unchanged size.

*Proof.* Two words with the same context are distinct in an independent factor. Words from two different contexts are separated either in the prefix or in the changed block, by hypothesis or by the original code condition. In the latter case for two unmodified contexts the original disjoint product representation is retained. Thus products from distinct contexts remain disjoint and their sizes add. A common blockwise automorphism preserves this conclusion. $square$

#ring()

#pagebreak()
= 3. An exchange small enough to inspect
For the 15-coordinate side code in [4], regard the first two five-coordinate blocks as context and change the third. At context $V N$ the source allows $N$ in the final block; at $V A$ it allows $N union D$. The two contexts are separated by $N$ versus $A$ in their second block, so the replacements do not interact.

#sample()

In $V N$ remove indices 4092 and 15643 and insert 15685 and 6494. In $V A$ remove 2385, 4092, 12864, 13364 and 15643; insert 13158, 14733, 15685, 13358 and 6494. Indices encode five base-seven digits, least significant coordinate first, before applying the source’s automorphism. These swaps leave $j=49496015$ but change $q$ from 12843063 to 12843959. The files give all the larger instances using the same convention.

= 4. Counting and propagation
In a five-coordinate block mark each word by a subset of ${0,1}$: include 0 if it lies in $N[N]$, and 1 if it lies in $N[A union D]$, where the inner letters denote the original base families. For a pure Gao product the neutral family consists of the even-parity choices, since a neutral pair is neutral–neutral or nonneutral–nonneutral [3,4]. For a concatenation of block words take the set of all possible sums of their marks modulo two. It avoids the neutral reference precisely when 0 is absent. This follows inductively from the Cartesian product formula for closed neighborhoods, and applies when some marks are empty or contain both elements. Evaluate marks after the prescribed automorphism. In each exchange subtract the old and add the new avoidance count, weighted over the prefix words. Disjointness from §2 permits summation.

#resulttable()

These six recipes modify the original 15-coordinate auxiliary code and the corresponding flat side codes at the occurrences specified by the pinned construction. All other leaf data, the three top inputs, the BPZ substitution $S_(3b)$ and the terminal code $K_(4a)$ are inherited. The neutral *reference* for a nested side code is the pure left gadget, not the improved side code. The neutral *side input* at the next level, on the other hand, must be recomputed by the heterogeneous recurrence. Applying [3, Theorem 1] recursively and then the two BPZ rules gives the stated bound.

The accompanying exact replay checks the local changes and propagates the counts, comparing integers against the pinned dimension-700 certificate. `cardinality.txt` gives the dimension and full new cardinality. Original prior computations are credited to [1–4]; the contribution here is the context-conditioned exchanges and the resulting numerical change. AI-assisted research note; not peer reviewed.

*References* \ #text(size:9pt,refs)
