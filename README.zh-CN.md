# 在七环零错误编码中按前缀交换码字

**[中文论文（PDF）](zh.pdf)** · [英文主版（PDF）](en.pdf) · [English README](README.md)

把七个符号排成一圈，相邻的符号可能被混淆。连续发送时，能用多少种消息，并保证接收方绝不认错？七环的精确容量仍未确定。这项工作给出对已公开计算下界的一次**严格但微小的改进**，没有解决整个开放问题。

**结论：**Θ(C₇) > **3.2588405908346459**。码长仍为 700 时，相比 [E. Inan 的原证书](https://doi.org/10.5281/zenodo.24517880)，可保证的每次发送等效字母数提高了约 **3.17 × 10⁻⁹**。这不是找到了 368 个五码字，原来的 367 字五码本没有变化。本论文是人工智能辅助完成的预印本，未经同行评审。

### 为什么改得动？

辅助码本有两项用途：码字要足够多，其中还要尽可能多地避开一个参考集合。我们不改变辅助码本的大小，而是根据其余各块的标签，选择性地更换一个五位块中的码字。在一个 15 位例子中，七处等量替换就让避开参考集合的消息多出 896 条。对更大的码本做对应替换后，需要重新计算整棵递归树，才能确定最终是否真的有收益。

阅读时可以从**定理 1** 开始。第 2–3 节证明何时能换码字、怎样算收益；第 4 节手算 15 位实例；第 5 节把局部收益逐层推到 700 位。附录 A 列出完整整数与终端码表。中英文版的章节、定理和表格编号相同。

### 自己核查

```sh
python verify.py --upstream upstream
```

从本目录运行普通 Python，不要用 `-O` 禁用断言。无需下载数据或安装求解器。`exchanges.json` 给出六种辅助码长上的具体修改；`cardinality.txt` 两行分别给出最终维数与完整的新整数。新旧维数相同，应直接比较两个整数，而不是比较计算器显示的小数末位。

这个程序核查的是**相对于固定上游构造的改进**，不会枚举整个 700 维图。原构造另外有[自己的完整复核程序](https://github.com/emirhaninan/shannon-capacity-c7/tree/a710d89afaf32cf1dd85c3b0c7cff556f1f49afb)。复核所需的上游输入原样保存在 [`upstream/`](upstream/)，归属与授权见[许可](upstream/LICENSE)、[出处说明](upstream/NOTICE)及 [BPZ 的 Apache 许可](upstream/c13/data/bpz/LICENSE)。

**依据与查重：**[Polak–Schrijver](https://arxiv.org/abs/1808.07438) · [Buys–Polak–Zuiddam](https://arxiv.org/abs/2607.29681) · [Tandon 异构乘积](https://arxiv.org/abs/2608.30273) · [公开界值目录](https://teorth.github.io/optimizationproblems/constants/9a.html)。检索包括 arXiv、公开 GitHub 仓库和议题、Zenodo 及该目录，不保证全球优先权。[中文排版源码](zh.typ) · [英文排版源码](en.typ)；可用 `typst compile zh.typ` 或 `typst compile en.typ` 重新生成 PDF，中文版需要中文字体。
