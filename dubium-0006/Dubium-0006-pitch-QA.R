recordings <- c(
  R001 = "Trucker Speed",
  R002 = "Water in the Fuel"
)

results <- list()

pdf(
  "audio/processed/Dubium-0006-PQA-001.pdf",
  width = 11,
  height = 8.5,
  family = "serif"
)

par(
  mfrow = c(2, 2),
  mar = c(4, 4, 2.5, 1),
  las = 1,
  bty = "l"
)

for (id in names(recordings)) {

  d <- read.csv(file.path(
    "audio/processed",
    paste0(id, "-pitch.csv")
  ))

  keep <- d$voiced == 1 & is.finite(d$pitch_midi)
  pitch <- d$pitch_midi[keep]
  prob <- d$voiced_probability[keep]

  adjacent <- head(keep, -1) & tail(keep, -1)
  jumps <- diff(d$pitch_midi)[adjacent]

  runs <- rle(keep)
  dt <- median(diff(d$time_seconds))
  durations <- runs$lengths[runs$values] * dt

  results[[id]] <- data.frame(
    recording_id = id,
    frames = nrow(d),
    voiced_frames = sum(keep),
    voiced_proportion = mean(keep),
    median_midi = median(pitch),
    lower_boundary = mean(pitch <= 36.5),
    upper_boundary = mean(pitch >= 71.5),
    probability_below_05 = mean(prob < 0.5),
    probability_below_08 = mean(prob < 0.8),
    octave_jump_proportion =
      mean(abs(abs(jumps) - 12) <= 0.5),
    voiced_runs = length(durations),
    median_run_seconds = median(durations),
    short_run_proportion = mean(durations < 0.1)
  )

  hist(
    pitch,
    breaks = seq(35.5, 72.5, by = 0.5),
    col = "grey65",
    border = "white",
    freq = FALSE,
    xlab = "MIDI pitch",
    main = paste(id, "Pitch distribution")
  )

  hist(
    prob,
    breaks = seq(0, 1, by = 0.05),
    col = "grey65",
    border = "white",
    freq = FALSE,
    xlab = "Voiced probability",
    main = paste(id, "Voicing confidence")
  )

  hist(
    jumps,
    breaks = seq(-36.25, 36.25, by = 0.5),
    col = "grey65",
    border = "white",
    freq = FALSE,
    xlab = "Pitch change (semitones)",
    main = paste(id, "Adjacent pitch changes")
  )

  abline(v = c(-12, 12), lty = 2)

  plot(
    ecdf(durations),
    log = "x",
    xlim = range(durations),
    xaxs = "i",
    verticals = TRUE,
    do.points = FALSE,
    xlab = "Voiced run duration (s)",
    ylab = "Cumulative proportion",
    main = paste(id, "Voiced run durations")
  )

  abline(v = 0.1, lty = 2)
}

dev.off()

results <- do.call(rbind, results)
rownames(results) <- NULL

write.csv(
  results,
  "audio/processed/Dubium-0006-PQA-001.csv",
  row.names = FALSE
)

print(t(results), quote = FALSE)

