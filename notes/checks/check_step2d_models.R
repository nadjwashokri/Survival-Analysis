suppressMessages({library(survival);library(dplyr)})
raw<-read.csv("data/lung_synthetic.csv")
lung<-raw|>mutate(event=as.integer(status==2),time_m=time/30.4375,sex=factor(sex,1:2,c("Male","Female")),
 ecog=factor(case_when(ph.ecog==0~"0",ph.ecog==1~"1",ph.ecog%in%2:3~"2-3"),levels=c("0","1","2-3")),
 age_grp=cut(age,c(-Inf,60,70,Inf),right=FALSE,labels=c("<60","60-69",">=70")),
 pat_karno10=pat.karno/10, ph_karno10=ph.karno/10)
cat("== Log-rank ==\n")
for(v in c("sex","ecog","age_grp")){f<-survdiff(as.formula(paste("Surv(time_m,event)~",v)),data=lung); cat(v,": chisq",round(f$chisq,2),"df",length(f$n)-1,"p",signif(1-pchisq(f$chisq,length(f$n)-1),3),"\n")}
pw<-pairwise_survdiff<-NULL
suppressMessages(library(survminer))
pw<-pairwise_survdiff(Surv(time_m,event)~ecog,data=lung,p.adjust.method="bonferroni"); print(pw)
pwn<-pairwise_survdiff(Surv(time_m,event)~ecog,data=lung,p.adjust.method="none"); print(pwn$p.value)
cat("\n== Simple Cox ==\n")
for(v in c("age","age_grp","sex","ecog","wt.loss","ph_karno10","pat_karno10","meal.cal")){
 f<-coxph(as.formula(paste("Surv(time_m,event)~",v)),data=lung); s<-summary(f)
 print(round(cbind(B=s$coef[,1],SE=s$coef[,3],Wald=s$coef[,4]^2,HR=s$conf.int[,1],L=s$conf.int[,3],U=s$conf.int[,4],p=s$coef[,5]),4)); cat(v,"n",f$n,"LR p",signif(s$logtest["pvalue"],3),"\n")}
cand<-c("age_grp","sex","ecog","pat_karno10","wt.loss","ph_karno10")
cc<-lung[complete.cases(lung[cand]),]; cat("\nCC n",nrow(cc),"deaths",sum(cc$event),"\n")
S<-"Surv(time_m,event)~"
fitf<-function(vs) coxph(as.formula(paste(S, if(length(vs)) paste(vs,collapse="+") else "1")),data=cc)
cat("\n== Backward (remove p>0.10) ==\n"); cur<-cand
repeat{ d<-drop1(fitf(cur),test="Chisq"); pv<-d[-1,"Pr(>Chi)"]; names(pv)<-rownames(d)[-1]; print(round(pv,4)); if(max(pv)>0.10){cat(" drop",names(which.max(pv)),"\n"); cur<-setdiff(cur,names(which.max(pv)))} else break }
bw<-cur; cat("Backward final:",bw,"\n")
cat("\n== Forward (enter p<0.05) ==\n"); cur<-character(0)
repeat{ rest<-setdiff(cand,cur); if(!length(rest))break; pv<-sapply(rest,function(v) anova(fitf(cur),fitf(c(cur,v)))[["Pr(>|Chi|)"]][2]); print(round(pv,4)); if(min(pv)<0.05){cat(" add",names(which.min(pv)),"\n"); cur<-c(cur,names(which.min(pv)))} else break }
fw<-cur; cat("Forward final:",fw,"\n")
fin<-bw
cc2<-lung[complete.cases(lung[fin]),]; ff<-coxph(as.formula(paste(S,paste(fin,collapse="+"))),data=cc2); cat("\nRefit n",ff$n,"events",ff$nevent,"\n"); print(summary(ff))
cat("\n== Interactions ==\n"); prs<-combn(fin,2)
for(i in 1:ncol(prs)){a<-prs[1,i];b<-prs[2,i]; f1<-coxph(as.formula(paste(S,paste(fin,collapse="+"),"+",a,":",b)),data=cc2); cat(a,"x",b,": LR p",signif(anova(ff,f1)[["Pr(>|Chi|)"]][2],3),"\n")}
