#### FIGURE 1: HDI WIDTH BY SAMPLE SIZE ####
# reads: artifacts/hdi_summary.rds
# writes: artifacts/fig1_hdi_width.rds, output/06_hdi_width_by_sample_size.{pdf,png}
# One panel per quantity; one line per condition. A hollow point marks a fit (or, for perception - action,
# either of its two fits) that did not reach the convergence criteria.

# The four single steps only; the mean of the four steps is left out of this figure
hdi_summary <- readRDS(file.path(artifacts_dir, "hdi_summary.rds")) |>
  filter(quantity != mean_step_label) |>
  mutate(quantity = fct_drop(quantity),fit_status = factor(if_else(converged, "Converged", "Not converged"), levels = c("Converged", "Not converged")))

p <- ggplot(hdi_summary, aes(x = N, y = hdi_width, colour = condition)) +
  geom_line(aes(group = condition), linewidth = 0.6, alpha = 0.7) +
  geom_point(aes(shape = fit_status), size = 2.5, stroke = 1) +
  scale_colour_manual(values = condition_colors, drop = FALSE) +
  scale_shape_manual(values = c("Converged" = 16, "Not converged" = 1), drop = FALSE,
                     guide = guide_legend(override.aes = list(colour = "grey30"))) +
  scale_x_continuous(breaks = n_subjects_set) +
  expand_limits(y = 0) +
  facet_wrap(~ quantity, ncol = 2, axes = "all") +
  theme_minimal(base_size = 13) +
  theme(panel.grid  = element_blank(),
        axis.line   = element_line(colour = "grey30"),
        legend.position = "bottom",
        legend.box  = "vertical") +
  labs(x = "Sample size per condition (N)",
       y = sprintf("%.0f%% HDI width (log sv)", 100 * hdi_width_level),
       colour = NULL, shape = NULL)

saveRDS(p, file.path(artifacts_dir, "fig1_hdi_width.rds"))
ggsave(file.path(output_dir, "06_hdi_width_by_sample_size.pdf"), p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "06_hdi_width_by_sample_size.png"), p, width = 10, height = 8, dpi = 300, bg = "white")
