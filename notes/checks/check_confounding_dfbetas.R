suppressMessages({library(survival); library(dplyr)})
d <- read.csv("data/lung_synthetic.csv") |> mutate(event=as.integer(status==2), time_m=time/30.4375,
  sex=factor(ifelse(sex==1,"Male","Female"),levels=c("Male","Female")),
  ecog=factor(ifelse(ph.ecog>=2,"2-3",as.character(ph.ecog)),levels=c("0","1","2-3")),
  age_grp=cut(age,c(-Inf,60,70,Inf),right=FALSE,labels=c("<60","60-69","70+")))
cc <- d |> filter(!is.na(ecog))
fin <- coxph(Surv(time_m,event)~age_grp+sex+ecog, data=cc)
cr <- c(exp(coef(coxph(Surv(time_m,event)~age_grp,data=cc))), exp(coef(coxph(Surv(time_m,event)~sex,data=cc))), exp(coef(coxph(Surv(time_m,event)~ecog,data=cc))))
out <- data.frame(crude=round(cr,2), adjusted=round(exp(coef(fin)),2)); out$pct_change <- round(100*(out$adjusted/out$crude-1),1); print(out)
cat("== cox.zph rank transform (Musa book also shows rank)\n"); print(cox.zph(fin, transform="rank"))
dfb <- residuals(fin, type="dfbetas"); cat("max |dfbetas| =", round(max(abs(dfb)),3), "; n > 1 (Musa rule):", sum(apply(abs(dfb),1,max)>1), "; n > 2/sqrt(n):", sum(apply(abs(dfb),1,max)>2/sqrt(nrow(cc))), "\n")
