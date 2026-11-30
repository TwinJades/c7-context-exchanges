#import "notes.typ": paper, ring, flagtable, resulttable, recurrence, slots, biginteger, terminal, outercode, refs
#show: paper.with(title:[Context-dependent exchanges in a seven-cycle zero-error code])

*Abstract.* We construct a zero-error code of length 700 for the seven-cycle, giving $Theta(C_7)>3.2588405908346459$. Relative to Inan’s code of the same length, the gain in normalized size is $3.1704483 times 10^(-9)$, approximately. The terminal code and product schedule are unchanged. Instead, we fix all but one five-symbol block in a side codebook and exchange physical words subject to the separation constraints imposed by the other blocks. The exchanges preserve side-code size but increase the number of words avoiding a specified closed neighborhood. A four-state parity calculation evaluates this change exactly. We give the product recurrences, a worked 15-symbol exchange, and an integer certificate for all 344 modified contexts.

*Keywords:* Shannon capacity; zero-error code; strong graph product; computational combinatorics.

= 1. Introduction and main result
The seven-cycle models a channel with alphabet $ZZ_7$ in which a letter may be confused with either cyclic neighbor. In one transmission, the three letters in Figure 1 can be distinguished. Coding across several transmissions is more efficient than repeating this choice independently. Write $x ∼ y$ if $x_i-y_i in {0,1,-1}$ modulo seven at every coordinate, including the case $x=y$. A zero-error code is a set in which no two *distinct* words satisfy $x ∼ y$. Its maximum size at length $d$ is the independence number $alpha_d$ of the strong graph power $C_7^(⊠ d)$. In Shannon’s zero-error model [1] we use multiplicative capacity, $Theta(C_7)=sup_(d>=1) alpha_d^(1/d)$. Thus a finite code gives a lower bound, not an optimality claim.

#ring()

*Theorem 1.* Let $M$ be the integer in Appendix A. There is an independent set of size $M$ in $C_7^(⊠ 700)$. If $M_0$ is the cardinality in Inan’s dimension-700 certificate [7], then $M>M_0$ and
$ Theta(C_7) >= M^(1/700) > 3.2588405908346459. $

*Relation to earlier work.* Polak and Schrijver [3] constructed 367 words of length five. Gao [4] used a recursive product; Buys, Polak and Zuiddam (BPZ) [5] developed certified substitution rules. Tandon [6] showed that different parts of a product can use different auxiliary codes. Inan [7] combined flat label codes, exchanges and deeper nesting to obtain $M_0^(1/700)=3.258840587664197635…$. Our change is to let the physical alphabet of one block depend on the labels in the other blocks. Neither the 367-word base size nor the Lovász upper bound $7 cos(pi/7)/(1+cos(pi/7))$ [2] changes. Sections 2–4 prove the exchange and counting rules; §5 specifies how the finite data yield Theorem 1.

#pagebreak()
= 2. The base families and the exchange lemma
For any set $Y$, write $cal(N)(Y)={x: x ∼ y " for some " y in Y}$. Call two sets *separated* if neither meets the closed neighborhood of the other; separated sets in particular are disjoint. For product sets, confusability requires a confusable pair in every factor. It suffices to exhibit one separated pair of factors to prove separation of the products.

The fixed base data of [5,7] specify two independent sets $I,X subset.eq ZZ_7^5$, each of size 367. There are eight pairs $(r_i,z_i)$ with $r_i in I$, $z_i$ outside $I$, and $cal(N)({z_i}) inter I={r_i}$. Two independent transversals $H,V$ each take one endpoint per pair, with the other endpoint in the opposite transversal. No member of $X$ is confusable with both transversals. Put $R={r_i}$ and define the seven *families* (sets of physical words) as follows:
$ B=I without R, quad O=R, quad N=X without (cal(N)(H) union cal(N)(V)), \
  A=X inter cal(N)(V), quad D=X inter cal(N)(H). $
In the order `BNADOHV` their sizes are $(359,322,19,26,8,8,8)$. A letter denotes a family, not a physical symbol. The guaranteed separated pairs of labels [5] are
$ B O, B H, B V; quad N A, N D, N O, N H, N V; quad A D, A H, D V. $
No extra separations are assumed. A *flat label code* specifies a collection of label strings of length $k$, every two of which have a separated label pair somewhere. Replace each label by its family and take the union of the resulting products. This is a disjoint union and an independent set in $5k$ coordinates.

*Lemma 2 (context-dependent exchange).* Fix an axis $i$ of such a flat code. Delete its label from each string; the remaining $k-1$ labels, in order, form its *context* $p$. Write $P_p$ for the product specified by $p$, and $U_p$ for the union of the original families on the deleted axis in that context. Choose contexts whose $P_p$ are pairwise separated. In each selected context replace $U_p$ by an independent $U'_p$ of the same size. Require $U'_p$ to be separated from $U_b$ for every *unchanged* $b!=p$ whose $P_b$ is not separated from $P_p$. Then the new union is independent and has the original cardinality.

*Proof.* In a single product $P_p times U'_p$, distinct words differ in an independent factor. Between two products, a separated context factor suffices. This covers every pair of modified contexts. Against an unchanged context not separated in this way, the hypothesis supplies separation on axis $i$. Between two unchanged products the original separation still applies. All products are therefore disjoint, and the contribution of context $p$ is $|P_p| dot |U'_p|=|P_p| dot |U_p|$. A blockwise automorphism applied to the entire union preserves both conclusions. $square$

The constraint against unchanged contexts is essential: checking new words only against their own fiber would not prove the lemma’s hypotheses. In the certificate a context is treated as a rival unless the displayed list of label pairs proves separation. This conservative test can reject a legal exchange; it cannot admit a conflict.

#pagebreak()
= 3. Counting avoidance by four flags
The auxiliary set of a gadget is partitioned into $X^0,X^H,X^V$: a word sees neither transversal, only the first, or only the second, respectively. Here “sees” means membership in the closed confusability neighborhood. At the base these sets are $N,D,A$. In a pure product the neutral set is assembled from neutral–neutral and nonneutral–nonneutral products; its complement *within the auxiliary set* is assembled from opposite parities [4,6]. For each side code $J$ the two inputs to the subsequent count are
$ j=|J|, quad q=|J without cal(N)(X^0)|. $
We keep $j$ fixed. The reference $X^0$ belongs to the *pure left gadget*, not to the changed code $J$.

All exchanged codebooks use the same automorphism on each five-symbol block:
$ tau(x_0,x_1,x_2,x_3,x_4)=(x_0,2-x_2,x_4,x_1,2-x_3) mod 7. $
It preserves confusability by permuting, reflecting and translating coordinates. For an original physical word $x$, form a flag $f(x) subset.eq {0,1}$: include $0$ if $tau(x) in cal(N)(N)$, and $1$ if $tau(x) in cal(N)(A union D)$. Neighborhoods are fixed; the automorphism acts on the word being tested. For several blocks the set of possible parities is the sum of their flags modulo two, with an empty summand giving the empty set. Indeed, neighborhoods distribute over unions and factor over products. Induction on the pure product tree gives this parity rule. A word avoids the neutral reference if and only if parity 0 is absent.

*Proposition 3 (avoidance weights).* In each retained block of a context $p$, let $(e,b,c,z)$ be the counts of flags $emptyset,{0},{1},{0,1}$, respectively. Form four products over those blocks,
$ T=product(e+b+c+z), quad L=product(b+c+z), quad S=product(b+c), quad Z=product(b-c). $
The numbers of avoiding completions of $p$ for the four possible flags on the exchanged axis, in the same order, are
$ W_p=(T, T-L+(S-Z)/2, T-L+(S+Z)/2, T-L). $
*Proof.* There are $T-L$ prefixes with an empty flag: they always avoid. Of the remaining prefixes, one containing a double flag admits both parities. The $S$ all-singleton prefixes contribute $(S+Z)/2$ even and $(S-Z)/2$ odd parities, by expanding the signed product. A final singleton avoids precisely when the total parity is odd. A final empty flag always avoids and a final double flag avoids only if the prefix already has an empty flag. This gives the four entries. $square$

#flagtable()
#align(center,text(size:9pt)[Table 1. Counts of the four flags among each base family, evaluated after $tau$.])

For removal and insertion sets $U^-,U^+$ in one context, its gain is the sum of $W_p(f(x))$ over $U^+$ minus the corresponding sum over $U^-$. Here entries of $W_p$ are indexed by flags. Lemma 2 allows these differences to be added without double counting.

#pagebreak()
= 4. A worked exchange and the finite certificate
For the three-block code of [7], choose the third block as the axis. The context `VN` permits only family $N$ on that axis; `VA` permits $N union D$. These contexts are separated by the second label. Integers below denote words *before* $tau$, with index $sum_(i=0)^4 x_i 7^i$.

*Context `VN`.* Remove 4092 and 15643; insert 15685 and 6494. Both removed words have flag ${0,1}$ and both insertions have flag ${1}$. From Table 1 the singleton choices from $V$ are $(2,6)$ and those from $N$ are $(206,0)$. Thus $(T,L,S,Z)=(2576,2576,1648,-824)$ and $W_p=(2576,1236,412,0)$. The gain is $2 dot 412=824$.

*Context `VA`.* Remove 2385, 4092, 12864, 13364 and 15643; insert 13158, 14733, 15685, 13358 and 6494. All removals have double flags; two insertions have flag ${0}$ and three have flag ${1}$. Here $(T,L,S,Z)=(152,152,32,-16)$, hence $W_p=(152,24,8,0)$. The gain is $2 dot 24+3 dot 8=72$. Together the exchanges increase $q$ from 12843063 to 12843959, leaving $j=49496015$. Independently of this count, each insertion must pass the physical separation tests of Lemma 2.

#resulttable()
#align(center,text(size:9pt)[Table 2. One recipe per length. Axes are indexed from zero; the number inserted equals the number removed.])

*Finite claim 4.* The six recipes in Table 2 preserve independence and size in their specified side codebooks and produce the indicated gains. They involve 344 distinct recipe entries and 966 five-symbol removals with equally many insertions; reuse in the recursion is not counted again.

*Computational proof.* For each recipe, group the original label strings by context on its specified axis. For a given context form its original fiber by set union. Check distinctness, valid physical indices, membership of deletions, novelty of insertions, and equality of the two list sizes. Test each insertion against every kept word and every other insertion by checking the five coordinate differences modulo seven. Build the set of rival contexts by intersecting, over the retained axes, the masks of contexts not certified separated on that axis. Discard only the context itself. Test each added word against the closed neighborhood of every original axis family present in these rivals. Check that every pair of edited contexts has a separated label pair. These checks establish precisely the hypotheses of Lemma 2 (testing against original rivals is sufficient since edited contexts are separated). Apply Proposition 3 to each edit and sum. All six integer totals in Table 2 are reproduced by `verify.py`; the lists in `exchanges.json` are the finite witnesses. No conclusion depends on optimality of the exchanges. $square$

The same recipe can be used at several nodes because it concerns the same flat code and automorphism. The three-block recipe changes the separate seed code $J_(15)$; the five other recipes are used at eleven named pattern nodes (§5).

#pagebreak()
= 5. From the exchanges to the 700-symbol code
*Profiles.* Write $p=(a,t,s,o,h,v)$ for a gadget: $a$ is the main code size, $t$ the number of private pairs, and $s=o+h+v$ the auxiliary size split into neutral, first-only and second-only classes. Under the BPZ labels its size vector is $Phi(p)=(a-t,o,v,h,t,t,t)$ in `BNADOHV` order. Write $sigma$ for interchanging $h$ and $v$. The five-symbol profile is $U=(367,8,367,322,26,19)$.

*Heterogeneous product [6, Theorem 1].* Let $L,R$ have profiles as above. On the left side use an admissible auxiliary code $J_0$ with classes $(o_0,h_0,v_0)$ and $j_0=o_0+h_0+v_0$; it has no word seeing both transversals. Let $J_H,J_V$ be independent codes with pairs $(j_H,q_H),(j_V,q_V)$ relative to $X_L^0$. The following inherited recurrence will be used without optimizing any of its coefficients:
#recurrence
For example, the auxiliary code pairs $J_0$ with $X_R^0$, $J_H$ with $X_R^H$, and $J_V$ with $X_R^V$. Their contributions give $s'$. Of the latter two products, exactly $q_H h_R$ and $q_V v_R$ words are neutral; the rest enter the opposite side classes. This explains both the plus terms in $o'$ and the subtraction terms in $h',v'$. In particular, a positive change in $q$ need not increase every output entry. For the pure product $L star R$, use $J_0=J_H=J_V=X_L$, with class counts $(o_L,h_L,v_L)$ and pairs $(s_L,h_L+v_L)$. This yields the usual Gao product [4,6]: for instance $o'=o_L o_R+(h_L+v_L)(h_R+v_R)$.

*The schedule.* A pattern $P$ stores a pure left gadget and its three side inputs. Write $H(P,R)$ for the heterogeneous product just given. In extending a pattern by a child $C$, the new left gadget is $L star C$, but the new $J_0$ is the auxiliary part of $H(P,C)$, computed with the *current* side counts. The two other side inputs are the specified flat code at the new node, with their amended $(j,q)$. Write $P[C_1,…,C_m]$ for successive extensions, starting from $P$. This distinction is why a gain deep in the tree must be propagated rather than simply added to the final count.

For exact initialization put $D=(sigma U) star U$, $E=D star U$. For a gadget $G$ write $X_G$ for its auxiliary code with its class counts. The 10-symbol seed $P_2$ uses left $D$, neutral input $X_D$, and side pairs $(134753,27512)$ and $(134689,28980)$, respectively. The 15-symbol seed $P_3$ uses left $E$, neutral input $X_(H(P_2,U))$ with classes $(35304230,5948463,8179834)$, and the same amended $J_(15)$ on both sides. These two seeds are `P10A` and `P15A8` in [7]. With this notation the three completed gadgets are
#slots

#pagebreak()
Their lengths are 40, 80 and 55. At each extension take $j,q$ from the node in the pinned `construction.json`, adding the applicable Table 2 gain to $q$ alone. The five lengths $k=4,5,6,7,9$ occur respectively $2,2,3,2,2$ times as distinct named patterns; every such entry uses $tau$ in all its blocks. The profile swap $sigma$ changes the *roles* of two families; it is not the coordinate automorphism $tau$.

*Proof of Theorem 1.* Finite claim 4 supplies independent side codes. Induction along the specified schedule using the product theorem therefore produces three valid seven-family representations. Let $x_1,x_2,x_3$ be their size vectors. For the seven lists $S_l$ and the terminal list $K$ printed in Appendix A, compute
$ y_l=sum_(w in S_l) product_(i=1)^3 x_i(w_i), quad M=sum_(w in K) product_(i=1)^4 y_(w_i). $
These are the BPZ rules `S3b` and `K4a` [5,7]. Each monomial counts a Cartesian product. The separated label strings in each list give disjoint independent products, and the first rule preserves the required inter-family separations. Hence the second polynomial counts an actual independent set, not a relaxation. Its dimension is $4(40+80+55)=700$. Exact evaluation gives Appendix A. Repeating the calculation with every gain zero gives $M_0$ in [7]. Direct integer comparison gives $M>M_0$ and
$ M dot 10^(16 dot 700) > 32588405908346459^700. $
Taking 700th roots and applying the definition of capacity proves the stated strict bound. For perspective, the two normalized sizes are $3.258840587664197635…$ and $3.258840590834645941…$; these rounded displays are not used in the proof. $square$

= 6. Interpretation and reproducibility
The improvement occurs because the same label can be too restrictive in one context and necessary in another. The local test permits different physical words in those two situations. Its benefit here is numerical: we neither prove that these fibers are optimal nor that all odd cycles admit profitable exchanges. A natural structural question is whether useful contexts can be identified from the profile alone. Table 1 illustrates what a profile omits: knowing a family size does not specify which individual words collide with a competing fiber.

The #link("https://github.com/TwinJades/c7-context-exchanges")[artifact] contains the exact witness, both editions and a standard-library verifier. From its root run `python verify.py --upstream upstream` with assertions enabled. The input scope matters: we use the certified base sets, pure left references, original side counts and product rules of [4–7]. The verifier reconstructs families and flags, checks the exchanges and their gains, and evaluates both terminal integers. Matching the baseline is a calibration, not a substitute for checking the new exchanges. It does not reprove all of [7] or constitute a Lean formalization of this modification. Artificial intelligence was used in the search, verification software and manuscript preparation. The project byline identifies the public repository; no institutional affiliation is claimed. This preprint has not been peer reviewed.

#pagebreak()
= Appendix A. Exact output and terminal data
The following six lines, concatenated *without separators*, give $M$ in decimal. They are printed directly from `cardinality.txt`. The corresponding integer for [7] is in `upstream/c7/certificate.txt`.
#biginteger()

Each row below is one output family of `S3b`; a three-letter word selects one family from each of the three completed gadgets in the displayed order. The list for $O$ is empty, so $y_O=0$. As a short intermediate check, reducing the seven $y_l$ modulo $1000000007$ gives, in `BNADOHV` order,
$ (135846436,571049510,380305429,934784010,0,978918623,978918623). $
#text(size:8pt,terminal)

The 49 four-letter strings of `K4a` select products from four copies of this output. These two tables are inherited verbatim as mathematical word lists from BPZ, not discovered in the present search.
#text(size:8pt,outercode)

*Data locations.* Within `upstream/c7/`, `base_c7.json` gives the five-symbol physical words and private pairs; `construction.json` specifies the flat strings, automorphisms, side counts and slots; `family_codes.json` identifies the separate three-block seed. The upstream revision is `a710d89afaf32cf1dd85c3b0c7cff556f1f49afb`. Each row of `exchanges.json` records (claimed gain, axis, context, removal list, insertion list). Its claimed gains are outputs to check, not inputs to the proof of independence.

= References
#text(size:9.5pt,refs)
