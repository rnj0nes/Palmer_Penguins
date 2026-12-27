# ------------------------------------------------------------------------------
# get_penguins.R
#
# Purpose: Extract the full Palmer penguins data (Gorman et al., 2014) from the
#          palmerpenguins package, check it, rename the variables, and save a
#          labeled Stata file.
# Input:   palmerpenguins::penguins_raw (344 x 17)
#          palmerpenguins::penguins     (344 x 8; used only as a check)
# Output:  SOURCE/penguins_raw.dta (344 x 18: the 17 variables plus a row ID)
# Notes:   The first run needs an internet connection if palmerpenguins or haven
#          is not installed.
# ------------------------------------------------------------------------------

# Folder that receives the data ------------------------------------------------
# CHANGE THIS LINE before you run the script on your computer. Set source_dir to
# the SOURCE folder for this data set, in the place where you keep your AgentKit
# data. The folder must exist. Use forward slashes, also on Windows.
#   Mac or Linux: "~/Documents/AgentKit_Data/Palmer_Penguins/SOURCE"
#   Windows:      "C:/Users/yourname/AgentKit_Data/Palmer_Penguins/SOURCE"
source_dir <- "~/DWork/DATA/Palmer_Penguins/SOURCE"

if (!dir.exists(source_dir)) {
  stop("Folder not found: ", source_dir, ". Edit source_dir at the top of this file.")
}

# Install packages that are missing --------------------------------------------
for (pkg in c("palmerpenguins", "haven")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg, repos = "https://cloud.r-project.org")
  }
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Could not install ", pkg)
}

# Extract ----------------------------------------------------------------------
# The package prefix matters: R 4.5 and later include their own penguins data.
raw    <- as.data.frame(palmerpenguins::penguins_raw)
simple <- as.data.frame(palmerpenguins::penguins)

# Variable table: published names, new names (8 characters or fewer), labels ---
vars <- read.csv(strip.white = TRUE, text = "
published,           new,      label
studyName,           study,    Sampling expedition
Sample Number,       sampnum,  Sample number within species
Species,             species,  Penguin species
Region,              region,   Region of Palmer LTER sampling grid
Island,              island,   Island near Palmer Station
Stage,               stage,    Reproductive stage at sampling
Individual ID,       individ,  Nest and adult ID; reused across years and species
Clutch Completion,   clutch,   Nest observed with full clutch (2 eggs)
Date Egg,            eggdate,  Date nest observed with 1 egg
Culmen Length (mm),  billlen,  Bill length in mm
Culmen Depth (mm),   billdep,  Bill depth in mm
Flipper Length (mm), fliplen,  Flipper length in mm
Body Mass (g),       bodymass, Body mass in g
Sex,                 sex,      Sex
Delta 15 N (o/oo),   d15n,     Ratio of nitrogen isotopes 15N:14N in blood
Delta 13 C (o/oo),   d13c,     Ratio of carbon isotopes 13C:12C in blood
Comments,            comments, Comments
")
vars$label <- paste0(vars$label, " (", vars$published, ")")

# Check the source -------------------------------------------------------------
# Compare two columns, counting a missing value as equal only to a missing value.
same <- function(x, y) {
  identical(is.na(x), is.na(y)) && all(x == y, na.rm = TRUE)
}
short_species <- sub(" .*", "", raw$Species)   # "Adelie Penguin (...)" to "Adelie"

stopifnot(
  identical(dim(raw), c(344L, 17L)),
  identical(names(raw), vars$published),
  all(nchar(vars$new) <= 8),
  all(nchar(vars$label) <= 80),                # Stata limit for variable labels
  !anyDuplicated(raw[c("Species", "Sample Number")]),
  !anyDuplicated(raw[c("studyName", "Individual ID")]),
  # The simplified table must agree with the full table
  nrow(simple) == nrow(raw),
  same(short_species,               as.character(simple$species)),
  same(raw$Island,                  as.character(simple$island)),
  same(raw[["Culmen Length (mm)"]],  simple$bill_length_mm),
  same(raw[["Culmen Depth (mm)"]],   simple$bill_depth_mm),
  same(raw[["Flipper Length (mm)"]], simple$flipper_length_mm),
  same(raw[["Body Mass (g)"]],       simple$body_mass_g),
  same(tolower(raw$Sex),            as.character(simple$sex)),
  same(as.integer(format(raw[["Date Egg"]], "%Y")), simple$year)
)

# Format -----------------------------------------------------------------------
penguins_out <- setNames(raw, vars$new)

# Turn a text column into a labeled number. Stop if any text has no code.
code_text <- function(x, codes) {
  out <- unname(codes[x])
  stopifnot(identical(is.na(out), is.na(x)))
  out
}
code_sets <- list(
  species = c(Adelie = 1L, Chinstrap = 2L, Gentoo = 3L),
  island  = c(Biscoe = 1L, Dream = 2L, Torgersen = 3L),
  clutch  = c(No = 0L, Yes = 1L),
  sex     = c(Female = 1L, Male = 2L)
)
penguins_out$species <- short_species
penguins_out$sex     <- c(FEMALE = "Female", MALE = "Male")[raw$Sex]

for (v in vars$new) {
  lab <- vars$label[vars$new == v]
  if (v %in% names(code_sets)) {
    penguins_out[[v]] <- haven::labelled(
      code_text(penguins_out[[v]], code_sets[[v]]),
      labels = code_sets[[v]], label = lab
    )
  } else {
    attr(penguins_out[[v]], "label") <- lab
  }
}

# Stata stores missing text as an empty string
penguins_out$comments[is.na(penguins_out$comments)] <- ""

# Row ID in published order. It is not part of the published data.
penguins_out <- cbind(id = seq_len(nrow(penguins_out)), penguins_out)
attr(penguins_out$id, "label") <- "Row ID, published order (added)"

# Save, then read the file back to confirm it ----------------------------------
out_file <- file.path(source_dir, "penguins_raw.dta")
haven::write_dta(penguins_out, out_file, version = 14,
                 label = "Palmer penguins, full data, Gorman et al. (2014)")

saved <- haven::read_dta(out_file)
stopifnot(
  identical(names(saved), names(penguins_out)),
  all(mapply(function(x, y) same(as.vector(haven::zap_labels(x)),
                                 as.vector(haven::zap_labels(y))),
             saved, penguins_out))
)

# Report -----------------------------------------------------------------------
cat("Saved", out_file, "with", nrow(saved), "rows and", ncol(saved), "columns\n")
cat("Package versions: palmerpenguins", format(packageVersion("palmerpenguins")),
    "| haven", format(packageVersion("haven")), "\n\n")
print(table(species = haven::as_factor(saved$species),
            island  = haven::as_factor(saved$island)))
cat("\nSex (Female, Male, missing):",
    table(factor(saved$sex, levels = 1:2)), sum(is.na(saved$sex)), "\n\n")
measures <- c("billlen", "billdep", "fliplen", "bodymass", "d15n", "d13c")
print(round(t(sapply(saved[measures], function(x) {
  c(n = sum(!is.na(x)), missing = sum(is.na(x)), mean = mean(x, na.rm = TRUE),
    sd = sd(x, na.rm = TRUE), min = min(x, na.rm = TRUE), max = max(x, na.rm = TRUE))
})), 2))
cat("\n")
print(vars[c("new", "published", "label")], row.names = FALSE, right = FALSE)
