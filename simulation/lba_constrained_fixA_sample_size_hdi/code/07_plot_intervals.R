#### FIGURE 2: POSTERIOR INTERVALS BY SAMPLE SIZE ####
# reads: artifacts/all_step_draws.rds, artifacts/hdi_summary.rds
# writes: artifacts/fig2_intervals.rds, output/07_intervals_by_sample_size.{pdf,png}
# Posterior median and HDI of every quantity; one row per N, the three conditions side by side within a row.
# Cross = the true (generating population) value; dashed line = 0. The x axis is symmetric about 0.

condition_offset <- setNames(c(0.2, 0, -0.2), condition_labels)   # vertical position of each condition within a row
row_position     <- function(N, condition) match(N, n_subjects_set) + condition_offset[as.character(condition)]

all_step_draws <- readRDS(file.path(artifacts_dir, "all_step_draws.rds")) |>
  mutate(y = row_position(N, condition))
hdi_summary <- readRDS(file.path(artifacts_dir, "hdi_summary.rds")) |>
  mutate(y = row_position(N, condition))

# ASSUMED[x range]: symmetric about 0, set by the widest HDI limit or true value (the raw draws' tails would
# stretch the axis far beyond the intervals that are drawn)
max_abs <- 1.1 * max(abs(c(hdi_summary$hdi_lower, hdi_summary$hdi_upper, hdi_summary$true)))

p <- ggplot(all_step_draws, aes(x = value, y = y, colour = condition)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
  stat_pointinterval(aes(group = interaction(condition, N)), .width = hdi_width_level,
                     point_interval = median_hdci, point_size = 2, orientation = "horizontal") +
  geom_point(data = hdi_summary, aes(x = true, y = y), shape = 4, size = 2.5, stroke = 0.9) +
  scale_colour_manual(values = condition_colors, drop = FALSE) +
  scale_y_continuous(breaks = seq_along(n_subjects_set), labels = n_subjects_set) +
  coord_cartesian(xlim = c(-max_abs, max_abs)) +
  facet_wrap(~ quantity, ncol = 3, axes = "all_x") +
  theme_minimal(base_size = 13) +
  theme(panel.grid  = element_blank(),
        panel.spacing.x = unit(2, "lines"),
        axis.line.x = element_line(colour = "grey30"),
        legend.position = "bottom") +
  labs(x = sprintf("Posterior median and %.0f%% HDI (log sv step); cross = true value", 100 * hdi_width_level),
       y = "Sample size per condition (N)", colour = NULL)

saveRDS(p, file.path(artifacts_dir, "fig2_intervals.rds"))
ggsave(file.path(output_dir, "07_intervals_by_sample_size.pdf"), p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "07_intervals_by_sample_size.png"), p, width = 10, height = 8, dpi = 300, bg = "white")
