# Figure 1: the research design in event time. Top row: an announcing county (cohort g)
# with its pre-period, baseline month (g - 4), anticipation window, announcement
# (month 0) and a later data center regulation (placed at the median gap in the data).
# Bottom row: a comparison county that announces later; it is used as a comparison only
# while it is still outside its own anticipation window. Drawn from the panel so the
# median gap updates with the data.
#
# Input:  data/data_for_analysis/county_units.csv
# Output: results/Figure 1 - Study timeline.png

if (!exists("CONFIG_LOADED")) source("programs/config.R")

units <- read_csv(file.path(clean_dir, "county_units.csv"), show_col_types = FALSE)
gap <- median(units$months_announce_to_first_reg_any[!units$reg_before_announce_any], na.rm = TRUE)
antic <- 3
base <- -antic - 1   # baseline month, g - 4
comp_ann <- 20       # illustrative announcement month of a later-announcing comparison county
y_t <- 1.4; y_c <- 0   # rows: treated (announcing) county, comparison county
txt <- function(...) annotate("text", family = "Times New Roman", size = 3, lineheight = 0.95, ...)
arr <- function(len = 0.06, ...) arrow(length = unit(len, "inches"), type = "closed", ...)

fig <- ggplot() +
  # ---- Top row: announcing county (cohort g) ----
  annotate("rect", xmin = -12, xmax = base, ymin = y_t - 0.1, ymax = y_t + 0.1, fill = "grey95", colour = "grey75",
           linewidth = 0.2) +
  annotate("rect", xmin = -antic, xmax = 0, ymin = y_t - 0.1, ymax = y_t + 0.1, fill = "grey80") +
  annotate("segment", x = -13, xend = 26, y = y_t, yend = y_t, linewidth = 0.5, arrow = arr(0.08)) +
  annotate("point", x = c(base, 0, gap), y = y_t, size = 3, shape = 21,
           fill = c("white", col_main, col_second), colour = "black", stroke = 0.4) +
  txt(x = -13, y = y_t + 0.95, hjust = 0, fontface = "bold", label = "Announcing county (cohort g)") +
  txt(x = -8.5, y = y_t - 0.17, vjust = 1, label = "Pre-period\n(checks parallel trends)") +
  txt(x = -1, y = y_t - 0.17, vjust = 1, label = "Anticipation\nwindow") +
  txt(x = -8, y = y_t + 0.5, label = "Baseline\n(month -4)") +
  annotate("segment", x = -7, xend = base - 0.1, y = y_t + 0.33, yend = y_t + 0.07, linewidth = 0.3, arrow = arr()) +
  txt(x = 1.5, y = y_t + 0.5, label = "Announcement\n(month 0)") +
  annotate("segment", x = 1, xend = 0.1, y = y_t + 0.33, yend = y_t + 0.07, linewidth = 0.3, arrow = arr()) +
  txt(x = gap + 5, y = y_t + 0.5, label = sprintf("Regulation adopted\n(median: %g months)", gap)) +
  annotate("segment", x = gap + 3.5, xend = gap + 0.15, y = y_t + 0.33, yend = y_t + 0.07, linewidth = 0.3, arrow = arr()) +
  # ---- Bottom row: comparison county that announces later ----
  annotate("rect", xmin = -12, xmax = comp_ann - antic, ymin = y_c - 0.1, ymax = y_c + 0.1, fill = "#d6e4f0") +
  annotate("rect", xmin = comp_ann - antic, xmax = comp_ann, ymin = y_c - 0.1, ymax = y_c + 0.1, fill = "grey80") +
  annotate("segment", x = -13, xend = 26, y = y_c, yend = y_c, linewidth = 0.5, colour = "grey45", arrow = arr(0.08)) +
  annotate("point", x = comp_ann, y = y_c, size = 3, shape = 21, fill = "grey45", colour = "black", stroke = 0.4) +
  txt(x = -13, y = y_c + 0.45, hjust = 0, fontface = "bold", label = "Comparison county (announces later)") +
  txt(x = 2.5, y = y_c - 0.17, vjust = 1,
      label = "Used as a comparison while it has not announced\nor entered its own anticipation window (blue)") +
  txt(x = comp_ann - antic / 2, y = y_c - 0.17, vjust = 1, label = "Its anticipation\nwindow") +
  txt(x = comp_ann + 2.8, y = y_c + 0.2, vjust = 0, label = "Its announcement") +
  # ---- Effect measured each month ----
  annotate("segment", x = 0.3, xend = 24, y = -0.9, yend = -0.9, linewidth = 0.3, arrow = arr(ends = "both")) +
  txt(x = 12.15, y = -1.05, vjust = 1,
      label = "Effect measured each month, up to 24 months after the announcement") +
  scale_x_continuous(breaks = c(-12, -4, 0, 6, 12, 18, 24), limits = c(-13.5, 26.5)) +
  scale_y_continuous(limits = c(-1.35, 2.45)) +
  labs(title = "Figure 1: Research Design",
       x = "Months since first major announcement of cohort g", y = NULL) +
  theme_paper +
  theme(axis.line.y = element_blank(), axis.text.y = element_blank(), axis.ticks.y = element_blank(),
        panel.grid.major.y = element_blank())
ggsave(file.path(results_dir, "Figure 1 - Study timeline.png"), fig, width = fig_width, height = 4.1, dpi = 300)
