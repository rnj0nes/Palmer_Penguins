# Palmer Penguins Data

This folder holds the full Palmer penguins data: body size, sex, nest, and blood isotope records for 344 adult penguins of three species (Gorman et al., 2014). It follows the same layout and rules as the `VerbAgg` data folder.

## Files

| File | Contents |
|---|---|
| `SOURCE/get_penguins.R` | R script that extracts, checks, formats, and saves the data |
| `SOURCE/penguins_raw.dta` | Stata file, one row per sampled penguin, 344 rows by 18 columns. The script creates it. The GitHub repository includes a copy. |

## How to create the data

Run `SOURCE/get_penguins.R` in R. The script installs `palmerpenguins` and `haven` if they are missing, so the first run needs an internet connection. Before you run it, open the script and set `source_dir`, near the top, to the `SOURCE` folder in the place where you keep your AgentKit data. Each run replaces `penguins_raw.dta`.

The script reads `penguins_raw` from the `palmerpenguins` package (Horst et al., 2020). It compares the shared variables with `penguins`, the simplified 8-variable table in the same package, and it stops if any value differs. Both tables come from one package, so this check does not verify the data against the original data archive.

R 4.5 and later include their own `penguins` and `penguins_raw` data. The script names the package each time so that R does not mix them up.

## Study

Gorman et al. (2014) studied Adelie, chinstrap, and gentoo penguins that nested near Palmer Station, Antarctica, in three seasons: 2007/08, 2008/09, and 2009/10. The team chose nests before the birds laid eggs. When a nest reached one egg, the team captured both adults. They measured each bird, took blood, and determined sex from DNA. The isotope values come from red blood cells.

| Species | Biscoe | Dream | Torgersen | Adults | Nests |
|---|---|---|---|---|---|
| Adelie | 44 | 56 | 52 | 152 | 76 |
| Chinstrap | 0 | 68 | 0 | 68 | 34 |
| Gentoo | 124 | 0 | 0 | 124 | 62 |
| Total | 168 | 124 | 52 | 344 | 172 |

## Cautions for analysis

**The rows come in pairs.** Each of the 172 nests contributes two adults, so the rows are not independent. A model that treats them as 344 independent birds can give wrong standard errors. To group birds by nest, combine `study` with the nest part of `individ`. For example, in `PAL0708` the birds `N1A1` and `N1A2` share nest 1.

**`individ` does not identify a bird across years.** The package describes it as a unique ID, but it has only 190 distinct values in 344 rows. The same value appears in more than one species, and in 11 cases the same species and ID have different sexes in different years. Use `id`, or `study` with `individ`, to identify a row. Do not use `individ` to follow birds over time.

**Species and island overlap.** Gentoo penguins appear only on Biscoe and chinstrap penguins only on Dream. Only Adelie penguins can support a comparison of islands within a species.

## Variables

| Variable | Published name | Description | Codes or range | Missing |
|---|---|---|---|---|
| `id` | (added) | Row ID in published order | 1 to 344 | 0 |
| `study` | studyName | Sampling expedition | PAL0708, PAL0809, PAL0910 | 0 |
| `sampnum` | Sample Number | Sample number within species | 1 to 152 | 0 |
| `species` | Species | Penguin species | 1 = Adelie, 2 = Chinstrap, 3 = Gentoo | 0 |
| `region` | Region | Region of the Palmer LTER sampling grid | Anvers (all rows) | 0 |
| `island` | Island | Island near Palmer Station | 1 = Biscoe, 2 = Dream, 3 = Torgersen | 0 |
| `stage` | Stage | Reproductive stage at sampling | Adult, 1 Egg Stage (all rows) | 0 |
| `individ` | Individual ID | Nest and adult, such as N1A1 | Text | 0 |
| `clutch` | Clutch Completion | Nest observed with a full clutch (2 eggs) | 0 = No, 1 = Yes | 0 |
| `eggdate` | Date Egg | Date the nest was observed with 1 egg | 2007-11-09 to 2009-12-01 | 0 |
| `billlen` | Culmen Length (mm) | Bill length | 32.1 to 59.6 mm | 2 |
| `billdep` | Culmen Depth (mm) | Bill depth | 13.1 to 21.5 mm | 2 |
| `fliplen` | Flipper Length (mm) | Flipper length | 172 to 231 mm | 2 |
| `bodymass` | Body Mass (g) | Body mass | 2,700 to 6,300 g | 2 |
| `sex` | Sex | Sex | 1 = Female, 2 = Male | 11 |
| `d15n` | Delta 15 N (o/oo) | Ratio of nitrogen isotopes 15N to 14N in blood | 7.63 to 10.03 | 14 |
| `d13c` | Delta 13 C (o/oo) | Ratio of carbon isotopes 13C to 12C in blood | -27.02 to -23.79 | 13 |
| `comments` | Comments | Notes, including reasons for missing data | Text | 290 blank |

The culmen is the ridge along the top of the bill. LTER stands for Long Term Ecological Research. Names have 8 characters or fewer so that Mplus shows them in full. The Stata variable label for each variable gives the published name.

## Changes from the source

The script makes these changes. It does not change any measurement or drop any row.

1. It renames the 17 variables and adds `id`.
2. It stores `species`, `island`, `clutch`, and `sex` as numbers with value labels.
3. It shortens the species text. For example, "Adelie Penguin (Pygoscelis adeliae)" becomes "Adelie".
4. It stores blank comments as empty text, because Stata has no missing code for text. Missing numbers become the Stata missing value (`.`).

## Values to check against

| Quantity | Value |
|---|---|
| Rows, columns | 344, 18 |
| Female, Male, missing | 165, 168, 11 |
| Rows by season (2007/08, 2008/09, 2009/10) | 110, 114, 120 |
| Bill length, mean (SD) | 43.92 (5.46) |
| Bill depth, mean (SD) | 17.15 (1.97) |
| Flipper length, mean (SD) | 200.92 (14.06) |
| Body mass, mean (SD) | 4,201.75 (801.95) |
| Delta 15 N, mean (SD) | 8.73 (0.55) |
| Delta 13 C, mean (SD) | -25.69 (0.79) |

These values come from `palmerpenguins` version 0.1.1.

## Folder structure

This folder follows the layout that the _AgentKit framework uses for data. _AgentKit is a set of rules and templates for using AI agents in data analysis. It keeps data files in five folders, apart from the analysis project, and each folder has one role.

| Folder | Role |
|---|---|
| `SOURCE` | Data as received. Analysis code reads from it and never writes to it. |
| `DERIVED` | Data sets built from `SOURCE` and kept for later use |
| `WORK` | Interim files that any rerun may replace |
| `SHARE_DATA` | Data the analyst has approved for sharing, placed there by hand |
| `MPLUS` | Mplus input, data, and output files |

This data set makes one exception: `get_penguins.R` writes `penguins_raw.dta` to `SOURCE`. The other four folders are empty in the GitHub repository. Each holds a `.gitkeep` file, because Git does not track empty folders.

## Source and terms

Dr. Kristen Gorman and the Palmer Station LTER Program collected the data and made them available. The Environmental Data Initiative holds the original files, one per species. The `palmerpenguins` package is released under CC0, which places it in the public domain. The data file in this folder is a relabeled copy and stays under [CC0](https://creativecommons.org/publicdomain/zero/1.0/). The package authors ask people who want to publish the data to contact Dr. Gorman first.

The script and this README are released under the MIT license (see `LICENSE`). That license does not cover the data. Cite Gorman et al. (2014) and Horst et al. (2020) when you use the data.

## References

Gorman, K. B., Williams, T. D., & Fraser, W. R. (2014). Ecological sexual dimorphism and environmental variability within a community of Antarctic penguins (genus *Pygoscelis*). *PLoS ONE, 9*(3), e90081. https://doi.org/10.1371/journal.pone.0090081

Horst, A. M., Hill, A. P., & Gorman, K. B. (2020). *palmerpenguins: Palmer Archipelago (Antarctica) penguin data* [R package]. https://doi.org/10.5281/zenodo.3960218

Palmer Station Antarctica LTER, & Gorman, K. (2020a). *Structural size measurements and isotopic signatures of foraging among adult male and female Adélie penguins (Pygoscelis adeliae) nesting along the Palmer Archipelago near Palmer Station, 2007-2009* (Version 5) [Data set]. Environmental Data Initiative. https://doi.org/10.6073/pasta/98b16d7d563f265cb52372c8ca99e60f

Palmer Station Antarctica LTER, & Gorman, K. (2020b). *Structural size measurements and isotopic signatures of foraging among adult male and female Chinstrap penguin (Pygoscelis antarcticus) nesting along the Palmer Archipelago near Palmer Station, 2007-2009* (Version 6) [Data set]. Environmental Data Initiative. https://doi.org/10.6073/pasta/c14dfcfada8ea13a17536e73eb6fbe9e

Palmer Station Antarctica LTER, & Gorman, K. (2020c). *Structural size measurements and isotopic signatures of foraging among adult male and female Gentoo penguin (Pygoscelis papua) nesting along the Palmer Archipelago near Palmer Station, 2007-2009* (Version 5) [Data set]. Environmental Data Initiative. https://doi.org/10.6073/pasta/7fca67fb28d56ee2ffa3d9370ebda689
