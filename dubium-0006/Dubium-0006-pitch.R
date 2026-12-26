recordings <- c(
  R001 = "Trucker Speed",
  R002 = "Water in the Fuel"
)

pdf(
  "audio/processed/Dubium-0006-pitch-contours.pdf",
  width = 11,
  height = 7,
  family = "serif"
)

par(
  mfrow = c(2, 1),
  mar = c(3.5, 4, 2, 1),
  las = 1,
  bty = "l"
)

for (id in names(recordings)) {

  d <- read.csv(
    file.path(
      "audio/processed",
      paste0(id, "-pitch.csv")
    )
  )

  keep <- d$voiced == 1 & is.finite(d$pitch_midi)

  plot(
    d$time_seconds[keep],
    d$pitch_midi[keep],
    pch = 16,
    cex = 0.25,
    col = "black",
    xlim = c(0, 330),
    ylim = c(36, 72),
    xlab = "Time (s)",
    ylab = "MIDI pitch",
    main = paste(id, recordings[id], sep = ": ")
  )
}

dev.off()
