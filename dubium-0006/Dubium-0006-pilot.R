d <- read.csv(
  "Dubium-0006-data.csv",
  na.strings = "NA",
  stringsAsFactors = FALSE
)

ids <- c(
  "R001", "R002", "R006", "R007",
  "R010", "R012", "R013", "R016",
  "R017", "R018", "R019", "R020"
)

stopifnot(all(ids %in% d$recording_id))

pilot <- d[match(ids, d$recording_id), ]

write.csv(
  pilot,
  "Dubium-0006-pilot.csv",
  row.names = FALSE,
  na = "NA"
)

print(pilot[, c("recording_id", "title", "artist")],
      row.names = FALSE)

cat("\nPilot recordings:", nrow(pilot), "\n")
