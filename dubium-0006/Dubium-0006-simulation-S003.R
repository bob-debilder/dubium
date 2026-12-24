# Dubium-0006
# S003: Structural conformity and genealogical relatedness

set.seed(42)

scale <- c(
  60, 62, 64, 65, 67, 69, 71,
  72, 74, 76, 77, 79, 81, 83, 84
)

generate_melody <- function(n) {

  x <- integer(n)
  x[1] <- sample(5:11, 1)

  for (i in 2:n) {
    x[i] <- sample(
      seq_along(scale),
      size = 1,
      prob = exp(-abs(
        seq_along(scale) - x[i - 1]
      ))
    )
  }

  scale[x]
}

# M1: independent pitch mutation

mutate_M1 <- function(x, selected) {

  y <- x

  for (i in which(selected)) {

    alternatives <- scale[scale != x[i]]

    y[i] <- sample(
      alternatives,
      size = 1,
      prob = exp(
        -abs(alternatives - x[i]) / 3
      )
    )
  }

  y
}

# M2: context-dependent pitch mutation
# Replacement weights depend on original pitch
# and current neighbouring pitches.

mutate_M2 <- function(x, selected) {

  y <- x
  indices <- which(selected)

  if (length(indices) == 0) return(y)

  indices <- indices[
    sample.int(length(indices))
  ]

  for (i in indices) {

    alternatives <- scale[scale != x[i]]

    cost <- abs(alternatives - x[i]) / 3

    if (i > 1) {
      cost <- cost +
        abs(alternatives - y[i - 1]) / 2
    }

    if (i < length(y)) {
      cost <- cost +
        abs(alternatives - y[i + 1]) / 2
    }

    y[i] <- sample(
      alternatives,
      size = 1,
      prob = exp(-cost)
    )
  }

  y
}

# M3: phrase-level mutation
# Four-note phrases are transposed by a
# nonzero number of semitones.
# Internal phrase intervals remain unchanged.

mutate_M3 <- function(x, p) {

  y <- x

  phrases <- split(
    seq_along(x),
    ceiling(seq_along(x) / 4)
  )

  for (indices in phrases) {

    if (runif(1) < p) {

      shift <- sample(
        c(-5:-1, 1:5),
        size = 1
      )

      y[indices] <- x[indices] + shift
    }
  }

  y
}

# Transposition-invariant melodic distance

encode <- function(x) {
  intToUtf8(as.integer(x) + 256L)
}

melodic_distance <- function(a, b) {

  a <- diff(a)
  b <- diff(b)

  denominator <- max(length(a), length(b))

  if (denominator == 0) return(0)

  as.numeric(
    adist(encode(a), encode(b))
  ) / denominator
}

# Structural diagnostics

structure_stats <- function(x) {

  d <- diff(x)

  c(
    mean_interval = mean(abs(d)),
    rms_interval = sqrt(mean(d^2)),
    repeated_notes = mean(d == 0),
    large_leaps = mean(abs(d) > 5)
  )
}

# Experimental design

design <- expand.grid(
  melody_length = c(8, 16, 32, 64),
  mutation_probability = c(
    0, 0.01, 0.05, 0.10,
    0.20, 0.40, 0.80, 1
  ),
  replicate = seq_len(1000)
)

N <- nrow(design)

observations <- design[
  rep(seq_len(N), each = 3),
]

observations$model <- rep(
  c("M1", "M2", "M3"),
  times = N
)

fields <- c(
  "realized_mutation",
  "distance_related",
  "distance_independent",
  "correct",
  "tied",
  "incorrect"
)

for (v in fields) {
  observations[[v]] <- NA_real_
}

diagnostics <- names(
  structure_stats(c(60, 62, 64))
)

for (prefix in c(
  "ancestor", "descendant", "independent"
)) {
  for (v in diagnostics) {
    observations[[
      paste(prefix, v, sep = "_")
    ]] <- NA_real_
  }
}

# Run paired Monte Carlo experiment.

for (i in seq_len(N)) {

  n <- design$melody_length[i]
  p <- design$mutation_probability[i]

  ancestor <- generate_melody(n)
  independent <- generate_melody(n)

  selected <- runif(n) < p

  descendants <- list(
    mutate_M1(ancestor, selected),
    mutate_M2(ancestor, selected),
    mutate_M3(ancestor, p)
  )

  di <- melodic_distance(
    ancestor, independent
  )

  sa <- structure_stats(ancestor)
  si <- structure_stats(independent)

  for (j in seq_len(3)) {

    k <- (i - 1) * 3 + j
    descendant <- descendants[[j]]

    dr <- melodic_distance(
      ancestor, descendant
    )

    observations$realized_mutation[k] <-
      mean(ancestor != descendant)

    observations$distance_related[k] <- dr
    observations$distance_independent[k] <- di

    observations$correct[k] <- dr < di
    observations$tied[k] <- dr == di
    observations$incorrect[k] <- dr > di

    sd <- structure_stats(descendant)

    for (v in diagnostics) {

      observations[[
        paste0("ancestor_", v)
      ]][k] <- sa[v]

      observations[[
        paste0("descendant_", v)
      ]][k] <- sd[v]

      observations[[
        paste0("independent_", v)
      ]][k] <- si[v]
    }
  }

  if (i %% 4000 == 0) {
    cat("Completed", i * 3,
        "descendants\n")
  }
}

observations$Q_adjusted <-
  observations$correct +
  0.5 * observations$tied

# Internal consistency checks

stopifnot(
  nrow(observations) == 96000,
  all(observations$correct +
      observations$tied +
      observations$incorrect == 1),
  all(observations$distance_related[
    observations$mutation_probability == 0
  ] == 0),
  all(observations$realized_mutation[
    observations$mutation_probability == 1
  ] == 1),
  !anyNA(observations)
)

# Treatment summaries

group_fields <- c(
  "model",
  "melody_length",
  "mutation_probability"
)

response_fields <- setdiff(
  names(observations),
  c(group_fields, "replicate")
)

results <- aggregate(
  observations[, response_fields],
  by = observations[, group_fields],
  FUN = mean
)

results <- results[
  order(
    results$model,
    results$melody_length,
    results$mutation_probability
  ),
]

write.csv(
  observations,
  "Dubium-0006-S003-observations.csv",
  row.names = FALSE
)

write.csv(
  results,
  "Dubium-0006-S003-results.csv",
  row.names = FALSE
)

# Grayscale graphics

models <- c("M1", "M2", "M3")
symbols <- c(1, 2, 5)

pdf(
  "Dubium-0006-simulation-S003.pdf",
  width = 8,
  height = 7,
  family = "serif"
)

# Figure 1: discriminatory power

par(
  mfrow = c(2, 2),
  mar = c(4, 4, 2, 1),
  las = 1
)

for (n in c(8, 16, 32, 64)) {

  plot(
    NA,
    xlim = c(0, 1),
    ylim = c(0, 1),
    xlab = "Mutation probability",
    ylab = "Discriminatory power",
    main = paste(n, "notes"),
    bty = "l"
  )

  abline(h = 0.5, lty = 3,
         col = "grey60")

  for (j in seq_along(models)) {

    s <- subset(
      results,
      model == models[j] &
        melody_length == n
    )

    lines(
      s$mutation_probability,
      s$Q_adjusted,
      type = "b",
      pch = symbols[j],
      lty = j
    )
  }

  if (n == 8) {
    legend(
      "bottomleft",
      legend = models,
      pch = symbols,
      lty = 1:3,
      bty = "n"
    )
  }
}

# Figure 2: structural divergence
# Longest melodies only.

for (v in diagnostics) {

  s <- subset(results, melody_length == 64)

  baseline <- s[[paste0("ancestor_", v)]]
  independent <- s[[
    paste0("independent_", v)
  ]]
  descendant <- s[[
    paste0("descendant_", v)
  ]]

  limits <- range(
    baseline, independent, descendant
  )

  plot(
    NA,
    xlim = c(0, 1),
    ylim = limits,
    xlab = "Mutation probability",
    ylab = gsub("_", " ", v),
    bty = "l"
  )

  abline(
    h = mean(baseline),
    col = "grey50",
    lty = 3
  )

  for (j in seq_along(models)) {

    m <- s[s$model == models[j], ]

    lines(
      m$mutation_probability,
      m[[paste0("descendant_", v)]],
      type = "b",
      pch = symbols[j],
      lty = j
    )
  }

  if (v == diagnostics[1]) {
    legend(
      "topleft",
      legend = c(models, "Ancestor mean"),
      pch = c(symbols, NA),
      lty = c(1:3, 3),
      col = c(rep("black", 3), "grey50"),
      bty = "n"
    )
  }
}

dev.off()

# Print selected results.

print(
  subset(
    results,
    melody_length == 64,
    select = c(
      model,
      mutation_probability,
      realized_mutation,
      distance_related,
      distance_independent,
      Q_adjusted,
      descendant_mean_interval,
      descendant_large_leaps
    )
  ),
  digits = 3,
  row.names = FALSE
)

cat("\nSimulation S003 completed.\n")
cat("Descendants:", nrow(observations), "\n")
cat("Treatment combinations:", nrow(results), "\n")
cat("Internal consistency checks: passed\n")
