# Dubium-0006
# Database migration 001
# Department of Statistical Interference and Quantitative Doubt

path <- "Dubium-0006-data.csv"

d <- read.csv(
  path,
  stringsAsFactors = FALSE,
  na.strings = "NA",
  fileEncoding = "UTF-8"
)

stopifnot(!anyDuplicated(d$recording_id))

# Preserve the original data.
backup <- "Dubium-0006-data-v001.csv"

if (!file.exists(backup)) {
  stopifnot(file.copy(path, backup))
}

# Provisional composition identities.
# Alternative recordings share composition IDs.

composition_key <- d$title

composition_key[d$recording_id %in%
  c("R022", "R023", "R024")] <-
  "One Bourbon, One Scotch, One Beer"

proposed_ids <- sprintf(
  "C%03d",
  match(composition_key, unique(composition_key))
)

missing_ids <- is.na(d$composition_id)

d$composition_id[missing_ids] <-
  proposed_ids[missing_ids]

# Add metadata fields.

metadata <- c(
  "songwriter",
  "album",
  "recording_year",
  "composition_year",
  "source_reference",
  "composition_notes"
)

for (v in metadata) {
  if (!v %in% names(d)) {
    d[[v]] <- NA_character_
  }
}

# Add binary observation fields.
# Unknown observations remain NA.

binary_fields <- c(
  "road_travel",
  "rail_travel",
  "air_travel",
  "pedestrian_travel",
  "animal_transport",
  "space_travel",
  "occupational_travel",
  "drug_consumption",
  "drug_as_cargo",
  "medication_noncompliance",
  "law_enforcement",
  "collision",
  "pharma_ambiguity"
)

for (v in binary_fields) {
  if (!v %in% names(d)) {
    d[[v]] <- NA_integer_
  }
}

# Provisional composition relationship requiring review.

d$composition_notes[d$recording_id == "R024"] <-
  "Compound performance; composition relationship requires verification."

write.csv(
  d,
  path,
  row.names = FALSE,
  na = "NA",
  fileEncoding = "UTF-8"
)

cat("Database migration complete.\n")
cat("Recordings:", nrow(d), "\n")
cat("Provisional compositions:",
    length(unique(d$composition_id)), "\n")
cat("Variables:", ncol(d), "\n")
cat("Verified recordings:",
    sum(d$verified == 1, na.rm = TRUE), "\n")
