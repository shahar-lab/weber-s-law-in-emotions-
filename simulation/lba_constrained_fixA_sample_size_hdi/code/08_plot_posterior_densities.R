#### FIGURE 3: POSTERIOR DENSITIES BY SAMPLE SIZE ####
# reads: artifacts/all_step_draws.rds, artifacts/hdi_summary.rds
# writes: artifacts/fig3_posterior_densities.rds, output/08_posterior_densities_by_sample_size.{pdf,png}
# Full posterior of every quantity: rows = condition, columns = quantity, one density per N.
# Bar under each density = 90% HDI, point = median (hollow = fit did not reach the convergence criteria;
# for perception - action, either of its two fits). Solid line = true value, dashed line = 0.
# The x axis is shared by all panels so that the widths can be compared across panels; each density is
# scaled to its own maximum, so the height carries no information.

hdi_summary <- readRDS(file.path(artifacts_dir, "hdi_summary.rds")) |>
  mutate(N_label    = factor(N, levels = n_subjects_set),
         fit_status = factor(if_else(converged, "Converged", "Not converged"), levels = c("Converged", "Not converged")))
all_step_draws <- readRDS(file.path(artifacts_dir, "all_step_draws.rds")) |>
  select(condition, N, quantity, value) |>
  left_join(select(hdi_summary, condition, N, quantity, N_label, fit_status), by = c("condition", "N", "quantity"))

true_values <- distinct(hdi_summary, condition, quantity, true)

# ASSUMED[x range]: shared, set by the widest HDI limit or true value plus a margin (the raw draws' tails would
# stretch the axis far beyond the intervals that are drawn)
x_limits <- range(c(hdi_summary$hdi_lower, hdi_summary$hdi_upper, true_values$true, 0))
x_limits <- x_limits + c(-0.15, 0.15) * diff(x_limits)

p <- ggplot(all_step_draws, aes(x = value, y = N_label, fill = condition, colour = condition)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.5) +
  geom_vline(data = true_values, aes(xintercept = true), colour = "grey20", linewidth = 0.5) +
  stat_halfeye(aes(shape = fit_status), .width = hdi_width_level, point_interval = median_hdci,
               slab_alpha = 0.6, point_size = 2, point_fill = "white", interval_size = 1.5,
               scale = 0.85, normalize = "groups") +
  scale_fill_manual(values = condition_colors, guide = "none") +
  scale_colour_manual(values = condition_colors, guide = "none") +
  scale_shape_manual(values = c("Converged" = 16, "Not converged" = 21), drop = FALSE,
                     guide = guide_legend(override.aes = list(colour = "grey30", slab_alpha = 0))) +
  scale_x_continuous(breaks = c(0, 0.25, 0.5)) +
  coord_cartesian(xlim = x_limits) +
  facet_grid(condition ~ quantity, labeller = labeller(quantity = label_wrap_gen(16))) +
  theme_minimal(base_size = 13) +
  theme(panel.grid      = element_blank(),
        panel.spacing.x = unit(1.2, "lines"),
        axis.line.x     = element_line(colour = "grey30"),
        strip.text.y    = element_text(angle = 0, hjust = 0),
        legend.position = "bottom") +
  labs(x = sprintf("Posterior of the log sv step (bar = %.0f%% HDI; solid line = true value; dashed = 0)",
                   100 * hdi_width_level),
       y = "Sample size per condition (N)", shape = NULL)

saveRDS(p, file.path(artifacts_dir, "fig3_posterior_densities.rds"))
ggsave(file.path(output_dir, "08_posterior_densities_by_sample_size.pdf"), p, width = 12, height = 8, bg = "white")
ggsave(file.path(output_dir, "08_posterior_densities_by_sample_size.png"), p, width = 12, height = 8, dpi = 300, bg = "white")
