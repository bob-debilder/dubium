directory <- "audio/processed/PQA-002"

thresholds <- c(
  0, 0.01, 0.025, 0.05, 0.10,
  0.15, 0.20, 0.30, 0.50, 0.80
)

excerpts <- data.frame(
  recording_id = c("R001", "R002"),
  start = c(255, 245),
  end = c(295, 300)
)

results <- list()

for (i in seq_len(nrow(excerpts))) {

  e <- excerpts[i, ]

  for (tid in sprintf("T%03d", 1:6)) {

    d <- read.csv(file.path(
      directory,
      paste0(e$recording_id, "-", tid, ".csv")
    ))

    voiced <- d$voiced == 1 &
              is.finite(d$pitch_midi)

    negative <- d$time_seconds >= e$start &
                d$time_seconds < e$end

    for (threshold in thresholds) {

      retained <- voiced &
        d$voiced_probability >= threshold

      results[[length(results) + 1]] <-
        data.frame(
          recording_id = e$recording_id,
          treatment_id = tid,
          threshold = threshold,
          false_positive_proportion =
            sum(retained & negative) /
            sum(negative),
          voiced_retention =
            sum(retained) / sum(voiced),
          retained_proportion =
            mean(retained)
        )
    }
  }
}

d <- do.call(rbind, results)

write.csv(
  d,
  file.path(directory, "PQA-006-results.csv"),
  row.names = FALSE
)

pdf(
  file.path(directory, "PQA-006.pdf"),
  width = 11,
  height = 8.5,
  family = "serif"
)

par(
  mfrow = c(2, 3),
  mar = c(4, 4, 3, 1),
  las = 1,
  bty = "l"
)

for (rid in excerpts$recording_id) {

  for (tid in sprintf("T%03d", 1:6)) {

    z <- subset(
      d,
      recording_id == rid &
      treatment_id == tid
    )

    plot(
      z$threshold,
      z$voiced_retention,
      type = "b",
      pch = 16,
      ylim = c(0, 1),
      xlab = "Probability threshold",
      ylab = "Proportion",
      main = paste(rid, tid)
    )

    lines(
      z$threshold,
      z$false_positive_proportion,
      type = "b",
      pch = 1,
      lty = 2
    )

    legend(
      "topright",
      legend = c(
        "Voiced retention",
        "False positives"
      ),
      pch = c(16, 1),
      lty = c(1, 2),
      bty = "n",
      cex = 0.75
    )
  }
}

dev.off()

print(
  subset(d, treatment_id == "T001"),
  row.names = FALSE,
  digits = 4
)

