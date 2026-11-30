#let note(zh:false, title:[], body) = {
  set document(title:title)
  set page(paper:"a4",margin:(x:23mm,y:22mm),numbering:"1")
  set text(font:("Libertinus Serif","SimSun"),size:11pt,lang:if zh {"zh"} else {"en"})
  set par(leading:0.55em)
  show heading.where(level:1): it=>block(above:8pt,below:5pt,text(size:15pt,fill:rgb("#145761"),weight:"bold",it.body))
  text(size:22pt,weight:"bold",title)
  v(4pt)
  text(size:10pt,fill:rgb("#145761"),if zh [计算研究札记 · 未经同行评审] else [Computational research note · Not peer reviewed])
  v(6pt)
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
#let sample(zh:false) = {
  let sw = (en,cn) => if zh {cn} else {en}
  align(center,table(columns:(auto,auto,auto,auto),inset:5pt,stroke:none,table.hline(),[*1*],[*2*],[*3*],sw([*Contribution to $q$*],[*对 $q$ 的贡献变化*]),table.hline(),[$V$],[$N$],sw([swap 2 for 2],[取出 2 个，补入 2 个]),[$+824$],[$V$],[$A$],sw([swap 5 for 5],[取出 5 个，补入 5 个]),[$+72$],table.hline()))
}
#let resulttable(zh:false) = {
 let title=if zh {([五维块数 $k$],[变更的前缀数],[避让数 $q$ 的增量])} else {([5-symbol blocks $k$],[Edited contexts],[Increase in $q$])}
 align(center,table(columns:(auto,auto,auto),inset:(x:8pt,y:2pt),stroke:none,table.hline(),..title,table.hline(),[3],[2],[896],[4],[3],[346480],[5],[8],[113742704],[6],[18],[40285381352],[7],[42],[8603072424176],[9],[271],[527886907492347136],table.hline()))
}
#let refs = [
+ S. Polak and A. Schrijver. New lower bound on the Shannon capacity of $C_7$ from circular graphs. _Information Processing Letters_ 143 (2019), 37–40. #link("https://doi.org/10.1016/j.ipl.2018.11.006")[DOI].
+ P. Buys, S. Polak and J. Zuiddam. Lean-verified lower bounds for the Shannon capacity of odd cycles. #link("https://arxiv.org/abs/2607.29681")[arXiv:2607.29681].
+ R. Tandon. Strengthening recursive constructions for zero-error Shannon capacity. #link("https://arxiv.org/abs/2608.30273")[arXiv:2608.30273].
+ E. Inan. Shannon capacity of C7 and C13: certificates for new lower bounds. #link("https://doi.org/10.5281/zenodo.24517880")[Zenodo dataset]; #link("https://github.com/emirhaninan/shannon-capacity-c7/tree/a710d89afaf32cf1dd85c3b0c7cff556f1f49afb")[pinned inputs and construction].
]
