library(data.table)
inputs <- list(
 ordinary=data.table(id=c("Q1","Q2","Q3"),actual=c(42,53,48),adjusted=c(44,51,49),planned=c(45,50,55),rate=c(.12,.17,.15)),
 states=data.table(scenario=c(rep("baseline",5),rep("alternative",4)),time=c(0,0,.5,.5,3,0,0,2,2),id=c("A","B","B","A","A","A","B","B","A"),x=c(0,1,2,1,3,0,1,4,2),y=c(1,2,4,3,5,2,3,6,4),xend=c(.5,1.5,2.5,1.5,3.5,.5,1.5,4.5,2.5),yend=c(1.5,2.5,4.5,3.5,5.5,2.5,3.5,6.5,4.5)),
 ranking=list(point=list(order=c("B","A"),scores=c(8,9)),best=list(probabilities=c(A=.4,B=.6)),expected=list(expected_rank=c(A=1.6,B=1.4)),pairs=list(matrix=matrix(c(.5,.7,.3,.5),2,dimnames=list(c("A","B"),c("A","B")))),copula=list(probabilities=c(B=.55,A=.45),interval=list(q025=c(B=.5,A=.4),q975=c(B=.6,A=.5)))))
