# Context-dependent exchanges in a seven-cycle zero-error code

**[English paper (PDF)](en.pdf)** · [中文论文 (PDF)](zh.pdf) · [中文首页](README.zh-CN.md)

Seven channel symbols are arranged in a ring; neighboring symbols may be confused. How many different messages can be transmitted with *zero* chance of confusion? The exact asymptotic capacity of the seven-cycle is not known. This repository gives a small, exact improvement to a published computational lower bound, **not an exact solution**.

**Bound:** Θ(C₇) > **3.2588405908346459**. We modify [E. Inan's 700-dimensional certificate](https://doi.org/10.5281/zenodo.24517880) without increasing the block length. Its rate was 3.2588405876641976…; the gain is about **3.17 × 10⁻⁹**. The five-letter code of 367 messages is unchanged. This AI-assisted research preprint has not been peer reviewed.

### Why it improves

Instead of changing the number of words in an auxiliary codebook, we change **which** five-symbol words are used, depending on the other blocks. This leaves more messages distinguishable from a specified reference set. In a 15-symbol example, seven local substitutions increase the avoidance count by 896 with no change in codebook size. The same idea applies inside larger codebooks, where the gain must be propagated through the recursion rather than assumed.

For the proof, start with **Theorem 1**. Sections 2–3 establish when an exchange is legal and how to count its gain; §4 works through the 15-symbol example; §5 derives the 700-symbol result. Appendix A gives the full integer and terminal word lists. The English and Chinese editions use the same numbering.

### Verify locally

```sh
python verify.py --upstream upstream
```

Run from this directory with ordinary Python, assertions enabled. No download or solver is needed. `exchanges.json` contains the context-specific changes for six side-code lengths. `cardinality.txt` contains the dimension and full integer cardinality of the improved code. The meaningful comparison is between the two **integers in the same dimension**, not two rounded decimals.

The replay checks this modification **relative to** the cited upstream construction and its mathematical lemmas. It does not enumerate a 700-dimensional graph or claim independent human peer review. The [pinned original repository](https://github.com/emirhaninan/shannon-capacity-c7/tree/a710d89afaf32cf1dd85c3b0c7cff556f1f49afb) supplies its own full baseline replay. Unmodified required input data are packaged in [`upstream/`](upstream/); see its [license](upstream/LICENSE) and [notices](upstream/NOTICE). The BPZ sources retain their [Apache license](upstream/c13/data/bpz/LICENSE).

**Sources:** [Polak–Schrijver](https://arxiv.org/abs/1808.07438) · [Buys–Polak–Zuiddam](https://arxiv.org/abs/2607.29681) · [Tandon's heterogeneous product](https://arxiv.org/abs/2608.30273) · [Public bounds table](https://teorth.github.io/optimizationproblems/constants/9a.html). The priority search covered arXiv, public GitHub repositories and issues, Zenodo and this table; it is not a guarantee of worldwide priority. [English source](en.typ) · [Chinese source](zh.typ); either PDF can be rebuilt with Typst (`typst compile en.typ` or `typst compile zh.typ`, with a CJK font for Chinese).
