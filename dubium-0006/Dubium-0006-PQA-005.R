directory <- "audio/processed/PQA-002"

excerpts <- data.frame(
  excerpt = c("E003", "E006"),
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

    z <- subset(
      d,
      time_seconds >= e$start &
      time_seconds < e$end
    )

    voiced <- z$voiced == 1 &
              is.finite(z$pitch_midi)

    results[[length(results) + 1]] <-
      data.frame(
        excerpt = e$excerpt,
        recording_id = e$recording_id,
        treatment_id = tid,
        frames = nrow(z),
        false_positive_frames = sum(voiced),
        false_positive_proportion = mean(voiced),
        median_false_pitch = if (any(voiced))
          median(z$pitch_midi[voiced])
          else NA_real_,
        median_false_probability = if (any(voiced))
          median(z$voiced_probability[voiced])
          else NA_real_
      )
  }
}

results <- do.call(rbind, results)

write.csv(
  results,
  file.path(directory, "PQA-005-results.csv"),
  row.names = FALSE
)

print(results, row.names = FALSE, digits = 4)

