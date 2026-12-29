# Erdős 第 585 题的 Lean 证明

**刘烘炬（Hongju Liu）发起并指导，OpenAI Codex 辅助形式化与验证**  
2026 年 12 月 29 日 · [英文说明与复现命令](README.md)

设 $M(n)$ 为 $n$ 个顶点的简单无向图在不含以下结构时的最大边数。所禁止的结构是两个简单圈，它们的顶点集完全相同，且没有共同边。两个圈的起点与顶点访问次序均可不同。

[Solution585.lean](_proof/Solution585.lean) 中的 `Erdos585.order_585` 证明了

$$M(n)=\Theta(n\log\log n).$$

[Submission.lean](_proof/Submission.lean) 中的 `upper_sharp` 直接给出强迫结论。存在常数 $C>0$，对所有充分大的 $n$，任一有至少 $Cn\log\log n$ 条边的 $n$ 点图都含有上述两个圈。下界由 [LowerPRS.lean](_proof/LowerPRS.lean) 给出。这里没有确定最优常数。

## 怎样让同一个 U 同时满足两类条件

`SampleAt` 中的 $k$ 用来设定度数 $d=9k$。原论文定理 1.1 中的 $k$ 表示圈的个数，本项目取两个圈。

[Sampled 的定义](_proof/LoomReserve.lean) 先给定图和合格的低频算子 $F$，再选二分方向和非空点集 $U$。选定后，对每个向量以及每个符合 [Leftover](_proof/WireResult.lean) 的后续删点集 $B$ 都必须成立。允许 $U$ 依赖 $F$，禁止它依赖后来选取的 $B$。任意无条件删点不在结论内。

1. **共用一次符号选择。** [PickJoint.lean](_proof/PickJoint.lean) 把作用于两个不同边空间的检验都写成同一布尔立方体上的非负代价。每项平均代价至多 $1/8$，故存在一个符号串使总代价小于 1。两项代价都小于 1，两个检验同时通过。这里不要求两个好事件独立，也不逐个枚举割。
2. **跟踪两个不同的能量。** 先固定轮数 $r$，令 $q=2^{-r}$，$\tau=q/600000$。对低频向量，以全图能量为基准，[迭代估计](_proof/PickRounds.lean) 给出按落入样本的端点计重的能量上界 $2(2/3)^r+3\tau$，以及完全位于样本内的边能量上界 $(3/8)^r+3\tau$。关键是 $(3/8)^r/q=(3/4)^r$ 趋于零，所以第二项即使除以样本比例也有余量。
3. **固定最终点集。** 令 $q\le\eta/8$，$2(2/3)^r\le\eta/4$，$(3/8)^r\le q/200000$。[PickSample.lean](_proof/PickSample.lean) 将初选集合修剪到 $U$，保留邻点覆盖、诱导图的谱隙和割条件。两个能量界因取子集而继续成立，最终分别至多为全图能量的 $\eta/2$ 与 $q/100000$ 倍。每点到 $U$ 的一步转移质量至多为 $4q\le\eta/2$。
4. **最后才允许选择 B。** [DropUResidual.lean](_proof/DropUResidual.lean) 对任意合格的 $B$ 调用同一份能量界。[PickCut.lean](_proof/PickCut.lean) 将余图的一道割扩回原图，设扩张割大小为 $e$，其中损失的边数为 $f$。样本与删点造成的两项误差分别至多 $e/1000+100f$ 和 $e/1000+3f$。加上原图误差与丢失的流量后，总误差至多
   $$(1/1024+2/1000)e+104f\le (e-f)/20,$$
   其中 $f\le160\delta e$ 且 $\delta\le10^{-9}$。因此同一个 $U$ 服务于每个合格的 $B$ 和余图的每道割。

[主文件](_proof/Solution585.lean) 用这一构造证明 `sample_at`。对 $0<\eta\le\delta\le10^{-9}$，存在固定 $q>0$，使所有充分大的自然数 $k$ 都满足 `SampleAt q k η δ`。这强于 [order_of_sample](_proof/OrderWeave.lean) 所需的无穷多个 $k$。代入后，最终增长阶定理不再附带采样、哈密顿性或原图归约假设。

## 每个 n 的有限表达式

[Twin.lean](_proof/Twin.lean) 在完全图中生成同一顶点子集上两个边不交循环次序的边并，去重得到禁集族 $\mathcal B$。设 $N=\binom n2$，$u(J)=|\bigcup_{D\in J}D|$。以越界的二项式为零，合法的 $m$ 边标号图个数和所求最大值分别为

$$a_m=\sum_{J\subseteq\mathcal B}(-1)^{|J|}\binom{N-u(J)}{m-u(J)},\qquad M(n)=\sum_{m=1}^{N}\mathbf{1}_{a_m>0}.$$

第一式来自容斥。第二式因为合法图删边后仍合法，所以非空的正边数层没有缺口。这个答案可计算，代价极高。对 $n=0,1,2,3,4,5,6$ 的独立小规模核对给出最大值 $0,0,1,3,6,9,12$。渐近阶结论由单独的图论证明给出。

## 核验与署名

从空的本地证明输出目录，用 Lean 4.37.1 和固定版本的 mathlib 编译。最终依赖闭包含 565 个模块，54,245 行 Lean 源码。[1,040 条公理输出](_proof/checks.txt) 均仅列出 `propext`、`Classical.choice`、`Quot.sound`。[Audit585.lean](_proof/Audit585.lean) 在另一命名空间按 Formal Conjectures 的定义复述题意，直接用本项目的证明项核对。没有在上游仓库进行合并或评审。

数学解答归 Xiaolin Wang、Guangmiao Yu，见 [Hexagon 预印本 2612.05410v1](https://hexagonmath.org/2612.05410v1)（2026 年 12 月 21 日）[第 1 页定理 1.1](https://hexagonmath.org/pdf/2612.05410v1) 的两个圈情形。下界沿用 Pyber、Rödl、Szemerédi 的工作，Lean 下界改编自 [Hong Haomiao 的项目](https://github.com/dumbjack/erdos-585-lower-bound-lean)，保留其对 Gemini Neon 的说明。题目定义和五点例子来源于 [Formal Conjectures](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/ErdosProblems/585.lean)。刘烘炬发起和指导本次形式化工作，OpenAI Codex 编写、调整并测试代码。公开此项材料不代表第三方认可、优先权裁定或奖金确认。

**2026 年 12 月 29 日勘误**　[首次发布的说明](https://github.com/thechurchofagi/trinity-accord/commit/394b2dec55d827b21fb0e7dad69e99910a71ddd7)中，论文标题误链至其他平台。英文说明中的 PDF 链接正确。此次只更正说明，`_proof` 目录中的文件均未改动。
