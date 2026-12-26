directory <- "audio/processed/PQA-002"

recordings <- c("R001", "R002")
comparisons <- list(
  c("T001", "T002"),
  c("T001", "T003"),
  c("T001", "T004"),
  c("T002", "T005"),
  c("T003", "T006")
)

window_seconds <- 5
results <- list()

for (rid in recordings) {

  for (pair in comparisons) {

    a <- read.csv(file.path(
      directory,
      paste0(rid, "-", pair[1], ".csv")
    ))

    b <- read.csv(file.path(
      directory,
      paste0(rid, "-", pair[2], ".csv")
    ))

    stopifnot(
      identical(a$frame, b$frame),
      isTRUE(all.equal(
        a$time_seconds, b$time_seconds
      ))
    )

    va <- a$voiced == 1 &
          is.finite(a$pitch_midi)

    vb <- b$voiced == 1 &
          is.finite(b$pitch_midi)

    windows <- floor(
      a$time_seconds / window_seconds
    )

    for (w in unique(windows)) {

      k <- windows == w
      both <- k & va & vb
      either <- k & (va | vb)

      delta <- b$pitch_midi[both] -
               a$pitch_midi[both]

      results[[length(results) + 1]] <-
        data.frame(
          recording_id = rid,
          treatment_a = pair[1],
          treatment_b = pair[2],
          start_seconds = w * window_seconds,
          frames = sum(k),
          jointly_voiced_frames = sum(both),
          voiced_jaccard = if (sum(either) > 0)
            sum(both) / sum(either) else NA_real_,
          pitch_agreement = if (length(delta))
            mean(abs(delta) <= 0.5) else NA_real_,
          octave_disagreement = if (length(delta))
            mean(abs(abs(delta) - 12) <= 0.5)
            else NA_real_,
          octave_up = sum(abs(delta - 12) <= 0.5),
          octave_down = sum(abs(delta + 12) <= 0.5)
        )
    }
  }
}

d <- do.call(rbind, results)

write.csv(
  d,
  file.path(directory, "PQA-004-results.csv"),
  row.names = FALSE
)

pdf(
  file.path(directory, "PQA-004.pdf"),
  width = 11,
  height = 8.5,
  family = "serif"
)

par(
  mfrow = c(5, 1),
  mar = c(2.5, 4, 2, 1),
  las = 1,
  bty = "l"
)

for (rid in recordings) {

  for (pair in comparisons) {

    z <- subset(
      d,
      recording_id == rid &
      treatment_a == pair[1] &
      treatment_b == pair[2]
    )

    # Suppress windows with insufficient
    # jointly voiced frames in the plot only.
    keep <- z$jointly_voiced_frames >= 20

    plot(
      z$start_seconds + window_seconds / 2,
      ifelse(keep, z$octave_disagreement, NA),
      type = "h",
      lwd = 2,
      xlim = c(0, 330),
      ylim = c(0, 1),
      xlab = "",
      ylab = "Proportion",
      main = paste(
        rid, pair[1], "vs", pair[2]
      )
    )
  }
}

dev.off()

# Identify candidate intervals for listening.
z <- subset(d, jointly_voiced_frames >= 20)

for (rid in recordings) {

  cat("\nLargest local octave disagreements:",
      rid, "\n")

  r <- subset(z, recording_id == rid)

  r <- r[order(
    -r$octave_disagreement,
    -r$jointly_voiced_frames
  ), ]

  print(
    head(r[, c(
      "treatment_a",
      "treatment_b",
      "start_seconds",
      "jointly_voiced_frames",
      "octave_disagreement",
      "octave_up",
      "octave_down"
    )], 10),
    row.names = FALSE
  )
}
