# All observations are constructed for scientific satire.
fit_ovophagia <- function(path) {
  dat <- read.csv(path)
  stopifnot(nrow(dat) == 24L,
            length(unique(dat$participant)) == 1L)
  means <- aggregate(eeu ~ dose, dat, mean)
  fit <- nls(eeu ~ Rmax * dose / (Q50 + dose),
             data = dat, start = list(Rmax = 3.5, Q50 = 4))
  pred <- data.frame(dose = seq(0, 16, length.out = 201))
  pred$eeu <- predict(fit, newdata = pred)
  list(dat = dat, means = means, fit = fit, pred = pred)
}

plot_ovophagia <- function(result) {
  dat <- result$dat
  pars <- coef(result$fit)
  rmax <- unname(pars["Rmax"])
  q50 <- unname(pars["Q50"])
  old <- par(mar = c(4.1, 4.3, 0.6, 0.7), las = 1,
             bty = "l", family = "serif")
  on.exit(par(old), add = TRUE)
  plot(eeu ~ dose, dat, type = "n", xlim = c(-0.15, 16.4),
       ylim = c(0, 4.2), xaxt = "n",
       xlab = expression("Administered " * E^{"♭"} * " notes (number)"),
       ylab = "Egg consumption (EEU)")
  axis(1, at = c(0, 1, 2, 4, 8, 12, 16))
  abline(h = rmax, col = "grey55", lty = 3)
  segments(0, rmax / 2, q50, rmax / 2, col = "grey55", lty = 3)
  segments(q50, 0, q50, rmax / 2, col = "grey55", lty = 3)
  offsets <- ave(dat$dose, dat$dose,
                 FUN = function(x) seq(-0.14, 0.14, length.out = length(x)))
  points(pmax(0, dat$dose + offsets), dat$eeu, pch = 1,
         col = "grey40")
  lines(result$pred$dose, result$pred$eeu)
  points(result$means$dose, result$means$eeu, pch = 18)
  text(16, rmax + 0.08, adj = c(1, 0),
       labels = bquote(hat(R)[max] == .(sprintf("%.2f", rmax))~EEU),
       cex = 0.85)
  text(q50 + 0.15, 0.26, adj = c(0, 0),
       labels = bquote(hat(Q)[50] == .(sprintf("%.2f", q50))~notes),
       cex = 0.85)
  legend("bottomright", c("Fitted response", "Constructed session", "Dose mean"),
         lty = c(1, NA, NA), pch = c(NA, 1, 18),
         col = c("black", "grey40", "black"), bty = "n", cex = 0.78)
  invisible(result)
}

# Run independently with Rscript from the source directory.
if (sys.nframe() == 0L) {
  path <- if (file.exists("data/ovophagia.csv"))
    "data/ovophagia.csv" else "Dubium-0005-data.csv"
  result <- fit_ovophagia(path)
  print(result$means)
  print(sum(result$dat$eeu))
  print(coef(result$fit))
  dir.create("figures", showWarnings = FALSE)
  pdf("figures/dose-response.pdf", width = 6.5, height = 4.3,
      family = "Times")
  plot_ovophagia(result)
  dev.off()
  sessionInfo()
}
