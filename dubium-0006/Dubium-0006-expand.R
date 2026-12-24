# Dubium-0006
# Highway Pharmacology corpus expansion
# Department of Transportation Ecology and Culinary Biology
# Department of Statistical Interference and Quantitative Doubt

path <- "Dubium-0006-data.csv"

d <- read.csv(
  path,
  stringsAsFactors = FALSE,
  na.strings = "NA",
  fileEncoding = "UTF-8"
)

stopifnot(!anyDuplicated(d$recording_id))

backup <- "Dubium-0006-data-v002.csv"

if (!file.exists(backup)) {
  stopifnot(file.copy(path, backup))
}

candidates <- "
title|artist|candidate_stratum
Cigarette Machine|Fred Eaglesmith|same-songwriter
Alcohol and Pills|Fred Eaglesmith|same-songwriter
Time to Get a Gun|Fred Eaglesmith|same-songwriter
I Like Trains|Fred Eaglesmith|same-songwriter
Freight Train|Fred Eaglesmith|same-songwriter
Spookin' the Horses|Fred Eaglesmith|same-songwriter
Wilder Than Her|Fred Eaglesmith|same-songwriter
Lucille|Fred Eaglesmith|same-songwriter
Pontiac|Fred Eaglesmith|same-songwriter
Thirty Years of Farming|Fred Eaglesmith|same-songwriter
White Line Fever|Merle Haggard|road
The Hammer Going Down|Chris Knight|road
Long White Line|Sturgill Simpson|road
White Freightliner Blues|Townes Van Zandt|road
Six Days on the Road|Taj Mahal|road
A Tombstone Every Mile|Dick Curless|road
Mama Hated Diesels|Commander Cody and His Lost Planet Airmen|road
All I Do Is Drive|Johnny Cash|road
Semi-Crazy|Junior Brown|road
The Truck Got Stuck|Corb Lund|road
Speedball Tucker|Jim Croce|road
Truck Drivin' Man|Terry Fell|road
Freightliner Fever|Dave Dudley|road
Truckin'|Grateful Dead|road
Whitehouse Road|Tyler Childers|road
Guitar Town|Steve Earle|road
Highway 87|Hayes Carll|road
KMAG YOYO|Hayes Carll|road
Drunken Poet's Dream|Hayes Carll|road
This Highway's Mine|Steve Earle|road
Copperhead Road|Steve Earle|road
The Road Goes On Forever|Robert Earl Keen|road
Corpus Christi Bay|Robert Earl Keen|road
Gringo Honeymoon|Robert Earl Keen|road
Choctaw Bingo|James McMurtry|road
Levelland|James McMurtry|road
Out Here in the Middle|James McMurtry|road
Snake Farm|Ray Wylie Hubbard|road
Up Against the Wall Redneck Mother|Jerry Jeff Walker|road
London Homesick Blues|Gary P Nunn|road
LA Freeway|Guy Clark|road
Desperados Waiting for a Train|Guy Clark|road
Cocaine Blues|Johnny Cash|road
The Pilgrim Chapter 33|Kris Kristofferson|road
Sunday Morning Coming Down|Kris Kristofferson|road
The Road|Jackson Browne|road
The Load-Out|Jackson Browne|road
Highway Patrolman|Bruce Springsteen|road
Highway 29|Bruce Springsteen|road
State Trooper|Bruce Springsteen|road
Carmelita|Warren Zevon|road
Lawyers Guns and Money|Warren Zevon|road
Waitin' Around to Die|Townes Van Zandt|road
Pancho and Lefty|Willie Nelson and Merle Haggard|road
Tecumseh Valley|Townes Van Zandt|road
Spanish Pipedream|John Prine|road
Beer Run|Todd Snider|road
Play a Train Song|Todd Snider|road
Doreen|Old 97's|road
Barstow|Jay Farrar|road
Methamphetamine|Old Crow Medicine Show|road
Wagon Wheel|Old Crow Medicine Show|road
Buttholeville|Drive-By Truckers|road
Sandwiches for the Road|Drive-By Truckers|road
Outfit|Drive-By Truckers|road
Let There Be Rock|Drive-By Truckers|road
Zip City|Drive-By Truckers|road
18 Wheels of Love|Drive-By Truckers|road
White Line Fever|Motörhead|road
We Are the Road Crew|Motörhead|road
Casey Jones|Grateful Dead|road
Mexicali Blues|Bob Weir|road
Me and My Uncle|Grateful Dead|road
On the Road Again|Canned Heat|road
Roadhouse Blues|The Doors|road
LA Woman|The Doors|road
The Passenger|Iggy Pop|road
Life in the Fast Lane|Eagles|road
Hotel California|Eagles|road
That Smell|Lynyrd Skynyrd|road
Whiskey Rock-a-Roller|Lynyrd Skynyrd|road
Car Wheels on a Gravel Road|Lucinda Williams|road
Drunken Angel|Lucinda Williams|road
Wreck on the Highway|Roy Acuff|road
The Heart of Saturday Night|Tom Waits|road
Downtown Train|Tom Waits|road
Don't Drive Drunk|Stevie Wonder|road
Big Iron|Marty Robbins|road
King of the Road|Roger Miller|road
On the Road Again|Willie Nelson|road
If You're a Viper|Stuff Smith|outgroup
Reefer Man|Cab Calloway|outgroup
Minnie the Moocher|Cab Calloway|outgroup
Junker's Blues|Champion Jack Dupree|outgroup
Mother's Little Helper|The Rolling Stones|outgroup
Sister Morphine|The Rolling Stones|outgroup
White Rabbit|Jefferson Airplane|outgroup
Amphetamine Annie|Canned Heat|outgroup
One Toke Over the Line|Brewer & Shipley|outgroup
The No No Song|Ringo Starr|outgroup
"

new <- read.delim(
  text = trimws(candidates),
  sep = "|",
  stringsAsFactors = FALSE,
  quote = "",
  comment.char = ""
)

# Normalize text for duplicate detection.

normalize <- function(x) {
  x <- tolower(enc2utf8(x))
  gsub("[[:punct:][:space:]]+", "", x)
}

recording_key <- function(title, artist) {
  paste(normalize(title), normalize(artist), sep = "|")
}

existing_keys <- recording_key(d$title, d$artist)
new_keys <- recording_key(new$title, new$artist)

new <- new[
  !new_keys %in% existing_keys & !duplicated(new_keys),
  ,
  drop = FALSE
]

# Allocate stable recording identifiers.

last_r <- max(as.integer(sub("^R", "", d$recording_id)))

new$recording_id <- sprintf(
  "R%03d",
  last_r + seq_len(nrow(new))
)

# Composition IDs are provisional.
# Explicitly identified covers share existing IDs.
# Identical titles alone are not evidence of identity.

last_c <- max(
  as.integer(sub("^C", "", d$composition_id)),
  na.rm = TRUE
)

new$composition_id <- NA_character_

covers <- c(
  "Six Days on the Road",
  "Pancho and Lefty"
)

for (i in seq_len(nrow(new))) {

  if (new$title[i] %in% covers) {

    existing <- which(d$title == new$title[i])

    if (length(existing) > 0) {
      new$composition_id[i] <-
        d$composition_id[existing[1]]
    }
  }

  if (is.na(new$composition_id[i])) {
    last_c <- last_c + 1L
    new$composition_id[i] <- sprintf("C%03d", last_c)
  }
}

# No unverified observations are coded.

new$verified <- 0L
new$notes <- "Candidate; verify recording and lyrics"

for (v in setdiff(names(d), names(new))) {
  new[[v]] <- rep(NA, nrow(new))
}

new <- new[, names(d), drop = FALSE]

expanded <- rbind(d, new)

stopifnot(!anyDuplicated(expanded$recording_id))

write.csv(
  expanded,
  path,
  row.names = FALSE,
  na = "NA",
  fileEncoding = "UTF-8"
)

cat("Highway Pharmacology expansion complete.\n")
cat("New recordings:", nrow(new), "\n")
cat("Total recordings:", nrow(expanded), "\n")
cat("Provisional compositions:",
    length(unique(expanded$composition_id)), "\n\n")

print(table(expanded$candidate_stratum))
