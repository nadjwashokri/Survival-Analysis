suppressMessages({library(survival); library(dplyr)})
d <- read.csv("data/lung_synthetic.csv") |> mutate(event=as.integer(status==2), time_m=time/30.4375,
  sex=factor(ifelse(sex==1,"Male","Female"),levels=c("Male","Female")),
  ecog=factor(ifelse(ph.ecog>=2,"2-3",as.character(ph.ecog)),levels=c("0","1","2-3")),
  age_grp=cut(age,c(-Inf,60,70,Inf),right=FALSE,labels=c("<60","60-69","70+")),
  ph_karno10=ph.karno/10, pat_karno10=pat.karno/10)
cand <- c("age_grp","sex","ecog","pat_karno10","wt.loss","ph_karno10")
s <- d[complete.cases(d[cand]),]; cat("n =", nrow(s), "\n")
full <- coxph(as.formula(paste("Surv(time_m,event)~", paste(cand,collapse="+"))), data=s)
b <- step(full, direction="backward", trace=0); cat("AIC backward:", deparse(formula(b)[[3]]), "\n")
null <- coxph(Surv(time_m,event)~1, data=s)
f <- step(null, scope=as.formula(paste("~", paste(cand,collapse="+"))), direction="forward", trace=0); cat("AIC forward:", deparse(formula(f)[[3]]), "\n")
bo <- step(full, direction="both", trace=0); cat("AIC both:", deparse(formula(bo)[[3]]), "\n")
