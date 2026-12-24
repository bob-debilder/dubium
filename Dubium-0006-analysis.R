# Exploratory methods; no empirical results until verified data are available.
normalized_edit <- function(a, b) {
  if (!length(a) || !length(b) || anyNA(a) || anyNA(b)) return(NA_real_)
  d <- matrix(0L, length(a)+1L, length(b)+1L)
  d[,1] <- 0:length(a); d[1,] <- 0:length(b)
  for (i in seq_along(a)) for (j in seq_along(b))
    d[i+1,j+1] <- min(d[i,j+1]+1L,d[i+1,j]+1L,d[i,j]+as.integer(a[i]!=b[j]))
  d[nrow(d),ncol(d)] / max(length(a),length(b))
}
jaccard <- function(a,b) {
  stopifnot(length(a)==length(b), all(na.omit(a) %in% 0:1), all(na.omit(b) %in% 0:1))
  keep <- !is.na(a) & !is.na(b)
  union <- sum(a[keep]==1 | b[keep]==1)
  c(distance=if (union) sum(a[keep]!=b[keep])/union else NA_real_, jointly_observed=sum(keep))
}
stopifnot(normalized_edit(c(1,2),c(1,2))==0, normalized_edit(c(1,2),c(1,3))==0.5)
