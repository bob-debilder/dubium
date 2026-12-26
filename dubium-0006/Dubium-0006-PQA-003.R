directory <- "audio/processed/PQA-002"

recordings <- c("R001", "R002")
treatments <- sprintf("T%03d", 1:6)

read_pitch <- function(rid, tid) {
  read.csv(file.path(
    directory,
    paste0(rid, "-", tid, ".csv")
  ))
}

is_voiced <- function(d) {
  d$voiced == 1 & is.finite(d$pitch_midi)
}

results <- list()

for (rid in recordings) {

  for (pair in combn(treatments, 2,
                    simplify = FALSE)) {

    a <- read_pitch(rid, pair[1])
    b <- read_pitch(rid, pair[2])

    stopifnot(
      identical(a$frame, b$frame),
      isTRUE(all.equal(
        a$time_seconds,
        b$time_seconds
      ))
    )

    va <- is_voiced(a)
    vb <- is_voiced(b)

    both <- va & vb
    either <- va | vb

    delta <- b$pitch_midi[both] -
             a$pitch_midi[both]

    results[[length(results) + 1]] <-
      data.frame(
        recording_id = rid,
        treatment_a = pair[1],
        treatment_b = pair[2],
        voicing_agreement = mean(va == vb),
        voiced_jaccard = sum(both) / sum(either),
        jointly_voiced_proportion = mean(both),
        pitch_agreement = mean(abs(delta) <= 0.5),
        median_absolute_difference =
          median(abs(delta)),
        mean_absolute_difference =
          mean(abs(delta)),
        octave_disagreement =
          mean(abs(abs(delta) - 12) <= 0.5),
        two_octave_disagreement =
          mean(abs(abs(delta) - 24) <= 0.5)
      )
  }
}

results <- do.call(rbind, results)

write.csv(
  results,
  file.path(directory, "PQA-003-results.csv"),
  row.names = FALSE
)

for (rid in recordings) {

  cat("\n", rid, "\n")

  for (metric in c(
    "voiced_jaccard",
    "pitch_agreement",
    "octave_disagreement"
  )) {

    m <- matrix(
      NA_real_, 6, 6,
      dimnames = list(treatments, treatments)
    )

    diag(m) <- if (
      metric == "octave_disagreement"
    ) 0 else 1

    d <- results[results$recording_id == rid, ]

    for (i in seq_len(nrow(d))) {
      a <- d$treatment_a[i]
      b <- d$treatment_b[i]
      m[a, b] <- m[b, a] <- d[[metric]][i]
    }

    cat("\n", metric, "\n")
    print(round(m, 3))
  }
}

