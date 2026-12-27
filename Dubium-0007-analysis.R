# Dubium-0007 — entirely synthetic observations, no real participants.
# Base R, deterministic seed. Time unit: fictional observation-hours.
set.seed(7007)
n <- 120L
tau <- 8
arm <- rep(c("Control", "Antewhinol"), each = n)
id <- sprintf("PWM-%03d", seq_along(arm))
rate <- ifelse(arm == "Control", 0.25, 0.12)
first <- rexp(2*n, rate)
event <- as.integer(first <= tau)
time <- pmin(first, tau)
repeat_rate <- ifelse(arm == "Control", 0.85, 0.45)
# Whine-count process conditional on first whine
burden <- event * (1L + rpois(2*n, repeat_rate * pmax(0, tau-first)))
# Same probability of latent adverse experiences in both arms,
# but a fictional complaint-dependent reporting mechanism.
latent <- rbinom(2*n, 1L, 0.25)
reported <- latent * rbinom(2*n, 1L, ifelse(arm=="Control", .85, .30))
# An independently observed assessment is deliberately modelled as perfect.
independent <- latent
# A legitimate objection is deliberately outside the whining endpoint.
legitimate <- rbinom(2*n, 1L, .20)
d <- data.frame(id, arm, time_hours=time, first_whine=event,
                whine_count=burden, simulated_adverse_experience=latent,
                spontaneous_adverse_report=reported,
                independent_assessment=independent,
                legitimate_objection=legitimate)
write.csv(d, "Dubium-0007-data.csv", row.names=FALSE)
s <- do.call(rbind, lapply(split(d, d$arm), function(g) {
  data.frame(arm=g$arm[1], n=nrow(g), first_whine_n=sum(g$first_whine),
             first_whine_risk=mean(g$first_whine),
             mean_whine_free_hours=mean(g$time_hours),
             mean_whines=mean(g$whine_count),
             adverse_experience_n=sum(g$simulated_adverse_experience),
             spontaneous_report_n=sum(g$spontaneous_adverse_report),
             independent_assessment_n=sum(g$independent_assessment),
             legitimate_objection_n=sum(g$legitimate_objection))
}))
write.csv(s, "Dubium-0007-results.csv", row.names=FALSE)
print(s)
pC <- mean(d$first_whine[d$arm=="Control"])
pT <- mean(d$first_whine[d$arm=="Antewhinol"])
diff <- pC-pT
se <- sqrt(pC*(1-pC)/n+pT*(1-pT)/n)
ci <- diff + c(-1,1)*qnorm(.975)*se
cat(sprintf("Risk difference (control minus concept) %.4f; Wald 95%% interval [%.4f, %.4f]; NNS %.2f\n",diff,ci[1],ci[2],1/diff))
png("Dubium-0007-whine-free.png", width=1600,height=1000,res=180)
par(mar=c(4.5,4.5,2.5,1))
plot(c(0,tau), c(0,1), type="n", xlab="Fictional observation-hours",
     ylab="Proportion remaining whine-free", main="Entirely simulated trial")
for (a in c("Control","Antewhinol")) {
  z <- d[d$arm==a,]
  tt <- sort(unique(c(0,z$time_hours[z$first_whine==1],tau)))
  yy <- 1-vapply(tt,function(t) mean(z$first_whine==1 & z$time_hours<=t),numeric(1))
  lines(tt,yy,type="s",lwd=2,lty=if(a=="Control") 2 else 1)
}
legend("topright",c("Antewhinol concept","Control"),lty=c(1,2),lwd=2,bty="n")
dev.off()
