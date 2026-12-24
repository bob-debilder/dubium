# Dubium-0006
# S002: Monte Carlo simulation of melodic divergence
#
# Department of Statistical Interference
# and Quantitative Doubt

set.seed(42)

# Experimental design

design <- expand.grid(
  melody_length = c(8, 16, 32, 64),
  mutation_probability = c(
    0, 0.01, 0.05, 0.10,
    0.20, 0.40, 0.80, 1
  ),
  replicate = seq_len(1000)
)

# Two-octave diatonic pitch inventory

scale <- c(
  60, 62, 64, 65, 67, 69, 71,
  72, 74, 76, 77, 79, 81, 83, 84
)

# Generate a scale-constrained random walk.
# Smaller melodic steps are more probable.

generate_melody <- function(n) {

  x <- integer(n)
  x[1] <- sample(5:11, 1)

  for (i in 2:n) {

    candidates <- seq_along(scale)

    weights <- exp(
      -abs(candidates - x[i - 1])
    )

    x[i] <- sample(
      candidates,
      size = 1,
      prob = weights
    )
  }

  scale[x]
}

# Mutate individual notes.
# Mutated notes must differ from their original pitch.
# Nearby replacement pitches are favoured.

mutate_melody <- function(x, p) {

  selected <- runif(length(x)) < p
  y <- x

  for (i in which(selected)) {

    alternatives <- scale[scale != x[i]]

    weights <- exp(
      -abs(alternatives - x[i]) / 3
    )

    y[i] <- sample(
      alternatives,
      size = 1,
      prob = weights
    )
  }

  y
}

# Encode intervals as individual Unicode characters.
# The fixed offset supports negative intervals.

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

# Allocate response variables.

design$realized_mutation <- NA_real_
design$distance_related <- NA_real_
design$distance_independent <- NA_real_

# Monte Carlo experiment.

for (i in seq_len(nrow(design))) {

  n <- design$melody_length[i]
  p <- design$mutation_probability[i]

  ancestor <- generate_melody(n)
  descendant <- mutate_melody(ancestor, p)
  independent <- generate_melody(n)

  design$realized_mutation[i] <-
    mean(ancestor != descendant)

  design$distance_related[i] <-
    melodic_distance(ancestor, descendant)

  design$distance_independent[i] <-
    melodic_distance(ancestor, independent)

  if (i %% 4000 == 0) {
    cat("Completed", i, "replicates\n")
  }
}

# Classify comparison outcomes.

design$correct <- as.integer(
  design$distance_related <
    design$distance_independent
)

design$tied <- as.integer(
  design$distance_related ==
    design$distance_independent
)

design$incorrect <- as.integer(
  design$distance_related >
    design$distance_independent
)

# Internal consistency checks.

stopifnot(
  all(design$correct +
      design$tied +
      design$incorrect == 1),
  all(design$distance_related >= 0),
  all(design$distance_related <= 1),
  all(design$distance_related[
    design$mutation_probability == 0
  ] == 0),
  all(design$realized_mutation[
    design$mutation_probability == 1
  ] == 1)
)

# Summarize by experimental treatment.

results <- aggregate(
  cbind(
    realized_mutation,
    distance_related,
    distance_independent,
    correct,
    tied,
    incorrect
  ) ~ melody_length + mutation_probability,
  data = design,
  FUN = mean
)

results <- results[
  order(
    results$melody_length,
    results$mutation_probability
  ),
]

results$n <- 1000

# Monte Carlo standard error of Q.

results$mcse_Q <- sqrt(
  results$correct *
    (1 - results$correct) /
    results$n
)

# Half-credit for tied comparisons.

results$Q_adjusted <-
  results$correct + 0.5 * results$tied

write.csv(
  design,
  "Dubium-0006-S002-observations.csv",
  row.names = FALSE
)

write.csv(
  results,
  "Dubium-0006-S002-results.csv",
  row.names = FALSE
)

# Grayscale figures.

lengths <- sort(unique(results$melody_length))
symbols <- c(1, 2, 5, 6)
line_types <- c(1, 2, 3, 4)

pdf(
  "Dubium-0006-simulation-S002.pdf",
  width = 7,
  height = 5,
  family = "serif"
)

par(mar = c(4.5, 4.5, 1, 1), las = 1)

# Figure 1: mean melodic divergence.

plot(
  NA,
  xlim = c(0, 1),
  ylim = c(0, 1),
  xlab = "Mutation probability",
  ylab = "Mean normalized melodic distance",
  bty = "l"
)

for (i in seq_along(lengths)) {

  s <- subset(
    results,
    melody_length == lengths[i]
  )

  lines(
    s$mutation_probability,
    s$distance_related,
    type = "b",
    pch = symbols[i],
    lty = line_types[i]
  )
}

legend(
  "bottomright",
  legend = paste(lengths, "notes"),
  pch = symbols,
  lty = line_types,
  bty = "n"
)

# Figure 2: discriminatory power.

plot(
  NA,
  xlim = c(0, 1),
  ylim = c(0, 1),
  xlab = "Mutation probability",
  ylab = "Discriminatory power (ties adjusted)",
  bty = "l"
)

abline(h = 0.5, lty = 3, col = "grey60")

for (i in seq_along(lengths)) {

  s <- subset(
    results,
    melody_length == lengths[i]
  )

  lines(
    s$mutation_probability,
    s$Q_adjusted,
    type = "b",
    pch = symbols[i],
    lty = line_types[i]
  )
}

legend(
  "bottomleft",
  legend = paste(lengths, "notes"),
  pch = symbols,
  lty = line_types,
  bty = "n"
)

dev.off()

print(
  results[, c(
    "melody_length",
    "mutation_probability",
    "distance_related",
    "distance_independent",
    "correct",
    "tied",
    "incorrect",
    "Q_adjusted"
  )],
  digits = 3,
  row.names = FALSE
)

cat("\nSimulation S002 completed.\n")
cat("Replicates:", nrow(design), "\n")
cat("Treatment combinations:", nrow(results), "\n")
cat("Internal consistency checks: passed\n")
