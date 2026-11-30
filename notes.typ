#let paper(zh:false, title:[], body) = {
  set document(title:title, author:"TwinJades (project)", keywords:("Shannon capacity", "seven-cycle", "zero-error codes"))
  set page(paper:"a4",margin:(x:23mm,y:22mm),numbering:"1")
  set text(font:("Libertinus Serif","SimSun"),size:11pt,lang:if zh {"zh"} else {"en"})
  set par(leading:0.54em)
  show heading.where(level:1): it=>block(above:9pt,below:5pt,text(size:16pt,weight:"bold",it.body))
  show heading.where(level:2): it=>block(above:6pt,below:3pt,text(size:12pt,weight:"bold",it.body))
  align(center)[#text(size:21pt,weight:"bold",title) \ #v(3pt)
    #link("https://github.com/TwinJades/c7-context-exchanges")[TwinJades] #if zh [(项目署名)] else [(project byline)] \ 
    #text(size:10pt,if zh [2026 年 12 月 1 日 · 预印本] else [1 December 2026 · Preprint])]
  v(5pt)
  body
}
#let ring(zh:false) = {
  let xy = ((32,7),(52,17),(57,39),(43,56),(21,56),(7,39),(12,17))
  let pos(x,y,obj)=place(top+left,dx:x*1pt,dy:y*1pt,obj)
  let base=box(width:65pt,height:65pt,{
    for (i,p) in xy.enumerate() {
      let q=xy.at(calc.rem(i+1,7)); pos(p.at(0),p.at(1),line(end:((q.at(0)-p.at(0))*1pt,(q.at(1)-p.at(1))*1pt),stroke:0.8pt+rgb("#687a80")))
    }
    for (i,p) in xy.enumerate() {
      pos(p.at(0)-6,p.at(1)-6,box(width:12pt,height:12pt,radius:6pt,fill:if (0,2,4).contains(i){rgb("#145761")}else{white},stroke:0.65pt+rgb("#145761"),align(center+horizon,text(size:8pt,fill:if (0,2,4).contains(i){white}else{black},str(i)))))
    }
  })
  align(center,grid(columns:(65pt,200pt),gutter:12pt,align:horizon,base,text(size:9pt,if zh [图 1. 边表示可能混淆，不是允许传输的方向。一次发送可从深色的 0、2、4 中任选其一，保证接收端能区分。] else [Figure 1. Edges indicate possible confusion, not transmission directions. Symbols 0, 2 and 4 (filled) are distinguishable in one use.])) )
}
#let resulttable(zh:false) = {
  let hdr=if zh {([块数 $k$],[交换位置 $i$],[上下文数],[换出数],[原避让数 $q$],[增量 $Delta q$])} else {([Blocks $k$],[Axis $i$],[Contexts],[Removed],[Original $q$],[Gain $Delta q$])}
  align(center,text(size:9.5pt,table(columns:6,align:right,inset:(x:5pt,y:3pt),stroke:none,table.hline(),..hdr,table.hline(),
    [3],[2],[2],[7],[12843063],[896],
    [4],[2],[3],[6],[5419212384],[346480],
    [5],[1],[8],[31],[2169812061039],[113742704],
    [6],[3],[18],[46],[842020795989552],[40285381352],
    [7],[2],[42],[152],[320055843697850823],[8603072424176],
    [9],[7],[271],[724],[44481329160610169034951],[527886907492347136],table.hline())))
}
#let flagtable(zh:false) = align(center,text(size:10pt,table(columns:8,align:center,inset:(x:7pt,y:2.5pt),stroke:none,table.hline(),
  [#if zh [标记] else [Flag]],[$B$],[$N$],[$A$],[$D$],[$O$],[$H$],[$V$],table.hline(),
  [$emptyset$],[0],[0],[0],[0],[0],[0],[0],
  [${0}$],[320],[206],[4],[0],[2],[2],[2],
  [${1}$],[39],[0],[0],[0],[6],[6],[6],
  [${0,1}$],[0],[116],[15],[26],[0],[0],[0],table.hline())))
#let recurrence = [
  $ a' &= (a_L-t_L)(a_R-t_R) + t_L s_R + s_L t_R, & t' &= t_L o_R + o_L t_R, \
    s' &= j_0 o_R+j_H h_R+j_V v_R, & o' &= o_0 o_R+q_H h_R+q_V v_R, \
    h' &= h_0 o_R+(j_V-q_V)v_R, & v' &= v_0 o_R+(j_H-q_H)h_R. $]
#let slots = [
  $ L_1 &= sigma H(P_3[U,sigma U,U,sigma U], sigma U), \
    L_2 &= sigma H(P_2[sigma D,sigma D,sigma E], sigma H(P_3[U,U,U], U)), \
    L_3 &= sigma H(P_3[U,U,U,U,sigma D], sigma D). $]
#let biginteger() = {
  let m=read("cardinality.txt").trim().split().last()
  align(center,raw(range(0,m.len(),step:60).map(i=>m.slice(i,calc.min(i+60,m.len()))).join("\n"),block:true))
}
#let terminal = raw("B: BBB BHA NAV NDH NVD ABH AHN AHD DBV DVN DVD HND HDN HDD VNA VAB VDA\nN: BVD NNN NVA ANH ADH AHN DNV DDH DHN HVD\nA: NBA NAN ABB AAV AHA             D: NBD NDN DBB DAV DHA\nO: (empty)                         H: NNH NHN HNN HVV\nV: NNV NVN VNN VVV",block:true)
#let outercode = raw("BBBB BNVB BAHB BDVB BHNB BHDB BVAB NBBV NNVH NAVH NDHH NHNH NHAH\nNVDV ABBV ANHH AAVH ADHH AHAH AVNH AVDH DBBH DNVV DAVV DDHV DHNV\nDHAV DVDV HBBA HNVD HAHD HAVN HDHN HDVD HHNN HHND HHAN HHDD HVAD\nHVDN VBBN VBBD VNVN VNVA VAHA VDVA VHDA VVNA VVAA",block:true)
#let refs = [
+ C. E. Shannon. The zero error capacity of a noisy channel. _IRE Transactions on Information Theory_ 2 (1956), 8–19. #link("https://doi.org/10.1109/TIT.1956.1056798")[doi:10.1109/TIT.1956.1056798].
+ L. Lovász. On the Shannon capacity of a graph. _IEEE Transactions on Information Theory_ 25 (1979), 1–7. #link("https://doi.org/10.1109/TIT.1979.1055985")[doi:10.1109/TIT.1979.1055985].
+ S. C. Polak and A. Schrijver. New lower bound on the Shannon capacity of $C_7$ from circular graphs. _Information Processing Letters_ 143 (2019), 37–40. #link("https://doi.org/10.1016/j.ipl.2018.11.006")[doi:10.1016/j.ipl.2018.11.006].
+ Y. Gao. A recursive construction improving the lower bound on the Shannon capacity of $C_7$. #link("https://arxiv.org/abs/2607.27869")[arXiv:2607.27869] (2026).
+ P. Buys, S. Polak and J. Zuiddam. Lean-verified lower bounds for the Shannon capacity of odd cycles. #link("https://arxiv.org/abs/2607.29681")[arXiv:2607.29681] (2026).
+ R. Tandon. Strengthening recursive constructions for zero-error Shannon capacity. #link("https://arxiv.org/abs/2608.30273")[arXiv:2608.30273] (2026), Theorem 1.
+ E. Inan. Shannon capacity of C7 and C13: certificates for new lower bounds. Zenodo, 2026. #link("https://doi.org/10.5281/zenodo.24517880")[doi:10.5281/zenodo.24517880]. #link("https://github.com/emirhaninan/shannon-capacity-c7/tree/a710d89afaf32cf1dd85c3b0c7cff556f1f49afb")[Code and data, pinned revision].
]
