suppressMessages({library(survival);library(dplyr)})
raw<-read.csv("data/lung_synthetic.csv")
lung<-raw|>mutate(event=as.integer(status==2),time_m=time/30.4375,sex=factor(sex,1:2,c("Male","Female")),
 ecog=factor(case_when(ph.ecog==0~"0",ph.ecog==1~"1",ph.ecog%in%2:3~"2-3"),levels=c("0","1","2-3")),
 age_grp=cut(age,c(-Inf,60,70,Inf),right=FALSE,labels=c("<60","60-69","70+")))
d<-lung[complete.cases(lung[c("age_grp","sex","ecog")]),]
f<-coxph(Surv(time_m,event)~age_grp+sex+ecog,data=d)
cat("== cox.zph terms (km) ==\n"); print(cox.zph(f))
cat("== per coefficient ==\n"); print(cox.zph(f,terms=FALSE))
cat("== cox.zph identity transform ==\n"); print(cox.zph(f,transform="identity"))
s<-summary(f); cat("LR",s$logtest,"\nC",f$concordance["concordance"], "se", sqrt(f$var.concordance %||% NA),"\n"); print(concordance(f))
cat("Wald per variable:\n"); print(anova(f,test="Chisq"))  # sequential LR; also joint Wald below
for(v in c("age_grp","sex","ecog")){i<-grep(v,names(coef(f))); b<-coef(f)[i]; V<-vcov(f)[i,i,drop=F]; w<-as.numeric(t(b)%*%solve(V)%*%b); cat(v," joint Wald",round(w,2),"df",length(i),"p",signif(pchisq(w,length(i),lower.tail=F),3),"\n")}
db<-residuals(f,type="dfbetas"); thr<-2/sqrt(nrow(d)); cat("dfbetas thr",round(thr,3)," n flagged rows:",sum(apply(abs(db)>thr,1,any))," max |dfbetas|:",round(max(abs(db)),3),"\n")
print(round(apply(abs(db),2,max),3)); top<-order(-apply(abs(db),1,max))[1:5]; print(cbind(d[top,c("time_m","event","age","sex","ecog")],maxdfb=round(apply(abs(db),1,max)[top],3)))
f2<-update(f,data=d[-top,]); cat("HR without top5 influential:\n"); print(round(cbind(full=exp(coef(f)),drop5=exp(coef(f2))),2))
flag<-which(apply(abs(db)>thr,1,any)); f3<-update(f,data=d[-flag,]); cat("drop all flagged (",length(flag),"):\n"); print(round(exp(coef(f3)),2))
mr<-residuals(f,type="martingale"); cat("martingale range",range(mr),"\n")
cat("\n== Sensitivity ==\n")
fa<-coxph(Surv(time_m,event)~splines::ns(age,3)+sex+ecog,data=d); fb<-coxph(Surv(time_m,event)~age+sex+ecog,data=d)
dc<-lung[complete.cases(lung[c("age_grp","sex","ecog","wt.loss")]),]; fc<-coxph(Surv(time_m,event)~age_grp+sex+ecog+wt.loss,data=dc)
fd<-update(f,ties="breslow"); de<-d[!is.na(d$inst),]; fe<-coxph(Surv(time_m,event)~age_grp+sex+ecog,data=de,cluster=inst)
for(m in list(a=fa,b=fb,c=fc,d=fd,e=fe)){print(round(summary(m)$conf.int[,c(1,3,4)],2)); cat("n",m$n,"ev",m$nevent,"\n")}
cat("spline age LR p:", signif(anova(update(fa,.~.-splines::ns(age,3)),fa)[["Pr(>|Chi|)"]][2],3)," AIC final/spline/linear:",round(c(AIC(f),AIC(fa),AIC(fb)),1),"\n")
nd<-data.frame(age=c(55,65,75),sex="Male",ecog="0"); lp<-predict(fa,newdata=nd,type="lp"); cat("spline HR 65 vs 55:",round(exp(lp[2]-lp[1]),2)," 75 vs 55:",round(exp(lp[3]-lp[1]),2),"\n")
cat("n inst missing:",sum(is.na(d$inst)), " n clusters:",length(unique(de$inst)),"\n")
