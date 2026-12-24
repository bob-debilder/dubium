# Dubium-0006
# Simulation S001: artificial melodic evolution
# Department of Statistical Interference and Quantitative Doubt

set.seed(42)

ancestor <- c(
  60, 62, 64, 67,
  64, 62, 60, 60,
  64, 65, 67, 69,
  67, 64, 62, 60
)

duration <- c(
  1, 1, 1, 1,
  1, 1, 1, 2,
  1, 1, 1, 1,
  1, 1, 1, 2
)

mutation <- ancestor
mutation[6] <- mutation[6] + 2

permutation <- sample(seq_along(ancestor))

melodies <- list(
  A = ancestor,
  B = ancestor + 5,
  C = ancestor,
  D = mutation,
  E = append(ancestor, 65, after = 5),
  F = ancestor[permutation],
  G = sample(
    c(60, 62, 64, 65, 67, 69, 71, 72),
    length(ancestor),
    replace = TRUE
  )
)

durations <- list(
  A = duration,
  B = duration,
  C = duration * 1.5,
  D = duration,
  E = append(duration, 0.5, after = 5),
  F = duration[permutation],
  G = sample(
    c(0.5, 1, 2),
    length(ancestor),
    replace = TRUE
  )
)

# Transposition-invariant representation.

intervals <- lapply(melodies, diff)

# Encode signed intervals as single characters.
# This avoids treating multi-digit intervals as
# multiple symbols during sequence comparison.

alphabet <- sort(unique(unlist(intervals)))

encode <- function(x) {
  paste(
    intToUtf8(256L + match(x, alphabet),
              multiple = TRUE),
    collapse = ""
  )
}

normalized_edit <- function(a, b) {
  denominator <- max(length(a), length(b))

  if (denominator == 0) return(0)

  as.numeric(adist(encode(a), encode(b))) /
    denominator
}

# Pairwise melodic distances.

ids <- names(melodies)

D <- matrix(
  0,
  nrow = length(ids),
  ncol = length(ids),
  dimnames = list(ids, ids)
)

for (i in seq_along(ids)) {
  for (j in seq_along(ids)) {
    D[i, j] <- normalized_edit(
      intervals[[i]],
      intervals[[j]]
    )
  }
}

# Basic invariance tests.

stopifnot(
  D["A", "B"] == 0,
  D["A", "C"] == 0,
  isSymmetric(D),
  all(D >= 0 & D <= 1)
)

# Tempo-invariant duration representation.

normalized_durations <- lapply(
  durations,
  function(x) x / sum(x)
)

stopifnot(isTRUE(all.equal(
  normalized_durations$A,
  normalized_durations$C
)))

# Save results.

write.csv(
  D,
  "Dubium-0006-simulation-distances.csv"
)

print(round(D, 3))

# Grayscale exploratory dendrogram.

pdf(
  "Dubium-0006-simulation-S001.pdf",
  width = 7,
  height = 4.5,
  family = "serif"
)

par(mar = c(4, 4, 2, 1))

plot(
  hclust(as.dist(D), method = "average"),
  main = "",
  xlab = "Synthetic melody",
  sub = "",
  ylab = "Normalized melodic distance",
  hang = -1
)

dev.off()

cat("\nSimulation S001 completed.\n")
cat("Transposition invariance: passed\n")
cat("Pitch comparison under tempo change: passed\n")
cat("Duration normalization: passed\n")
