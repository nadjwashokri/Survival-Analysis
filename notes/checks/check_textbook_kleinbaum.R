suppressMessages({library(survival)})
# Remission data, Kleinbaum & Klein (2012) p. 32; Rx: 0 = treatment (group 1), 1 = placebo (group 2)
t  <- c(6,6,6,7,10,13,16,22,23,6,9,10,11,17,19,20,25,32,32,34,35,
        1,1,2,2,3,4,4,5,5,8,8,8,8,11,11,12,12,15,17,22,23)
d  <- c(rep(1,9),rep(0,12), rep(1,21))
grp<- c(rep(1,21), rep(2,21))
lwbc <- c(2.31,4.06,3.28,4.43,2.96,2.88,3.60,2.32,2.57,3.20,2.80,2.70,2.60,2.16,2.05,2.01,1.78,2.20,2.53,1.47,1.45,
          2.80,5.00,4.91,4.48,4.01,4.36,2.42,3.49,3.97,3.52,3.05,2.32,3.26,3.49,2.12,1.50,3.06,2.30,2.95,2.73,1.97)
rem <- data.frame(t,d,grp,lwbc, Rx = as.integer(grp==2))
stopifnot(nrow(rem)==42, sum(rem$d[rem$grp==1])==9, sum(rem$d[rem$grp==2])==21)

cat("== KM group 1 (book p.65: .8571 .8067 .7529 .6902 .6275 .5378 .4482)\n")
km <- survfit(Surv(t,d)~1, data=subset(rem,grp==1)); s <- summary(km)
print(round(data.frame(time=s$time, n=s$n.risk, m=s$n.event, S=s$surv),4))
cat("== KM group 2 S(4) book .67, S(8) book .38\n"); 
s2 <- summary(survfit(Surv(t,d)~1, data=subset(rem,grp==2)), times=c(4,8)); print(round(s2$surv,4))

cat("== Log-rank (book p.69-71: O2-E2 = 10.26, Var = 6.2685, chi2 = 16.79; E1=19.26/19.25, E2=10.74/10.75)\n")
lr <- survdiff(Surv(t,d)~grp, data=rem); print(lr)
cat(sprintf("O2-E2 = %.2f ; Var = %.4f ; chi2 = %.3f\n", lr$obs[2]-lr$exp[2], lr$var[2,2], lr$chisq))

cat("== Hand-coded log-rank (book formula p.70)\n")
ft <- sort(unique(rem$t[rem$d==1])); OE <- 0; V <- 0
for (f in ft){ n1 <- sum(rem$t>=f & rem$grp==1); n2 <- sum(rem$t>=f & rem$grp==2)
  m1 <- sum(rem$t==f & rem$d==1 & rem$grp==1); m2 <- sum(rem$t==f & rem$d==1 & rem$grp==2)
  n <- n1+n2; m <- m1+m2; OE <- OE + (m2 - n2/n*m); V <- V + n1*n2*m*(n-m)/(n^2*(n-1)) }
cat(sprintf("hand: O2-E2 = %.4f ; Var = %.4f ; chi2 = %.3f\n", OE, V, OE^2/V))

cat("== Cox (book p.101, Stata = Breslow ties)\n")
for (ties in c("breslow","efron")){
 m1 <- coxph(Surv(t,d)~Rx, data=rem, ties=ties)
 m2 <- coxph(Surv(t,d)~Rx+lwbc, data=rem, ties=ties)
 m3 <- coxph(Surv(t,d)~Rx*lwbc, data=rem, ties=ties)
 cat("--", ties, "\n")
 f <- function(m) { co <- summary(m)$coefficients; ci <- summary(m)$conf.int
   print(round(cbind(coef=co[,1], se=co[,3], p=co[,5], HR=co[,2], lo=ci[,3], hi=ci[,4]),3))
   cat("logLik =", round(m$loglik[2],3), "\n") }
 f(m1); f(m2); f(m3)
 cat(sprintf("LR interaction (book 0.428) = %.3f\n", 2*(m3$loglik[2]-m2$loglik[2])))
}
cat("== cox.zph on model 2 (Breslow) for Chapter 4 comparison\n")
m2b <- coxph(Surv(t,d)~Rx+lwbc, data=rem, ties="breslow")
print(cox.zph(m2b, transform="km")); print(cox.zph(m2b, transform="rank")); print(cox.zph(m2b, transform="identity"))
cat("== Harrell-Lee test as described in book p.182 (book P(PH): Rx 0.917, log WBC 0.944)\n")
sr <- residuals(m2b, type="schoenfeld"); ftimes <- rem$t[rem$d==1][order(rem$t[rem$d==1])]
rk <- rank(as.numeric(rownames(sr)), ties.method="first")
for (v in colnames(sr)) cat(v, "p =", round(cor.test(sr[,v], rk)$p.value,3), "\n")
