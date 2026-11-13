# Figure A7: map of the 232 sample counties, colored by whether the county (its government or
# any city or township inside it) adopted a data center regulation by October 2026. Shows where
# the sample is located: spread over 43 states but concentrated in the South and Midwest.
# Alaska is drawn as a small inset in the lower left; Hawaii and Puerto Rico have no sample counties.
#
# Inputs: data/data_for_analysis/county_units.csv
#         data/raw_data/cb_2023_us_county_20m.zip, cb_2023_us_state_20m.zip
#         (U.S. Census Bureau cartographic boundary files, 2023, 1:20,000,000; see README.md)
# Output: results/Figure A7 - Map of sample counties.png

if (!exists("CONFIG_LOADED")) source("programs/config.R")
library(sf)

units <- read_csv(file.path(clean_dir, "county_units.csv"), show_col_types = FALSE)

# Census shapefiles, read straight from the zip files
read_zip <- function(f) st_read(paste0("/vsizip/", file.path(raw_dir, f)), quiet = TRUE)
counties <- read_zip("cb_2023_us_county_20m.zip")
states   <- read_zip("cb_2023_us_state_20m.zip")

# Match sample counties to the map by state and county name, ignoring spaces and punctuation
# (e.g. "La Porte County" in Server Country is "LaPorte County" in the Census files)
map_key <- function(state, county) paste(state, str_remove_all(norm_county(county), "[^a-z]"), sep = "|")
units <- units %>%
  mutate(map_key = paste(state_abb, str_remove_all(str_remove(county_key, "^..\\|"), "[^a-z]"), sep = "|"))
counties <- counties %>% mutate(map_key = map_key(STUSPS, NAMELSAD))
stopifnot(all(units$map_key %in% counties$map_key), !anyDuplicated(counties$map_key))

groups <- c(sprintf("Adopted a data center regulation by Oct 2026 (%d)", sum(!is.na(units$first_reg_any_any))),
            sprintf("No regulation adopted by Oct 2026 (%d)", sum(is.na(units$first_reg_any_any))))
counties <- counties %>%
  left_join(units %>% select(map_key, first_reg_any_any), by = "map_key") %>%
  mutate(in_sample = map_key %in% units$map_key,
         group = factor(case_when(!in_sample ~ NA_character_,
                                  !is.na(first_reg_any_any) ~ groups[1],
                                  TRUE ~ groups[2]), levels = groups))
stopifnot(sum(counties$in_sample) == 232)

# Lower 48 states in an equal-area projection (EPSG:5070); Alaska in its own projection (EPSG:3338),
# shrunk and moved below California so it fits as an inset
lower48 <- c(state.abb[!state.abb %in% c("AK", "HI")], "DC")
place_alaska <- function(x, ref) {
  x <- st_transform(x, 3338)
  ctr <- st_coordinates(st_centroid(st_union(st_geometry(ref))))
  g <- (st_geometry(x) - ctr) * 0.35 + c(-1.75e6, 0.45e6)
  st_set_geometry(x, g) %>% st_set_crs(5070)
}
ak_ref <- st_transform(filter(states, STUSPS == "AK"), 3338)
map_counties <- bind_rows(st_transform(filter(counties, STUSPS %in% lower48), 5070),
                          place_alaska(filter(counties, STUSPS == "AK"), ak_ref))
map_states   <- bind_rows(st_transform(filter(states, STUSPS %in% lower48), 5070),
                          place_alaska(filter(states, STUSPS == "AK"), ak_ref))

# Two legends, so readers see that both colors are sample counties:
# the fill legend lists the two sample groups; a second legend marks counties outside the sample
fig <- ggplot() +
  geom_sf(data = filter(map_counties, !in_sample), aes(colour = "County not in sample"),
          fill = "grey95", linewidth = 0.05) +
  geom_sf(data = filter(map_counties, in_sample), aes(fill = group), colour = "white", linewidth = 0.05) +
  geom_sf(data = map_states, fill = NA, colour = "grey50", linewidth = 0.2) +
  scale_fill_manual(values = setNames(c(col_second, col_main), groups),
                    name = sprintf("Sample counties (%d)", nrow(units)), drop = FALSE) +
  scale_colour_manual(values = c("County not in sample" = "grey85"), name = "Other counties") +
  guides(fill = guide_legend(ncol = 1, order = 1, title.position = "top"),
         colour = guide_legend(order = 2, title.position = "top",
                               override.aes = list(fill = "grey95", colour = "grey50", linewidth = 0.3))) +
  coord_sf(datum = NA) +
  labs(title = "Figure A7: Map of Sample Counties by Regulation Status, October 2026") +
  theme_paper +
  theme(axis.line = element_blank(), axis.ticks = element_blank(), axis.text = element_blank(),
        panel.grid.major.y = element_blank(), legend.box = "horizontal",
        legend.box.just = "top", legend.title = element_text(face = "bold"),
        legend.background = element_rect(colour = "grey60", linewidth = 0.3),
        legend.margin = margin(4, 6, 4, 6), legend.key.size = unit(0.8, "lines"),
        legend.key.width = unit(1.2, "lines"))
ggsave(file.path(results_dir, "Figure A7 - Map of sample counties.png"), fig,
       width = fig_width, height = 4.4, dpi = 300)
