#### FIGURE 2: POPULATION SCALE ####
# reads: artifacts/draws_pop_N*.rds, true_population_N*.rds, true_parameters_N*.rds
# writes: artifacts/fig2_population_scale_N*.rds, output/08_population_scale_N*.{pdf,png}
# Posterior density of every population scale sigma. Blue dotted line: the generating population value.
# Red line: the SD of the simulated participants' true values (what this sample can recover).
# The x axis starts at 0 (the lower bound of an SD), so the posterior width is seen against the whole scale.

for (N in n_subjects_set) {
  true_population <- readRDS(artifact_path("true_population", N))
  true_fitted     <- map_to_fitted(readRDS(artifact_path("true_parameters", N)))
  fitted_pars     <- names(true_population$fitted$sigma)
  strip_labels    <- paste0('sigma["', label_par(fitted_pars), '"]')
  as_label        <- function(par) factor(paste0('sigma["', label_par(par), '"]'), levels = strip_labels)

  draws <- readRDS(artifact_path("draws_pop", N)) |>
    filter(type == "sigma") |>
    mutate(label = as_label(parameter))
  reference <- bind_rows(
    tibble(parameter = fitted_pars, value = unname(true_population$fitted$sigma[fitted_pars]),
           line = "Generating population value"),
    tibble(parameter = fitted_pars, value = apply(true_fitted[, fitted_pars], 2, sd),
           line = "SD of the simulated participants")) |>
    mutate(label = as_label(parameter))

  # x range per panel: from 0 to the largest of the posterior draws and the two reference values
  panel_range <- bind_rows(select(draws, parameter, value), select(reference, parameter, value)) |>
    group_by(parameter) |>
    summarise(lower = 0, upper = max(value), .groups = "drop") |>
    pivot_longer(c(lower, upper), values_to = "value") |>
    mutate(label = as_label(parameter))

  p <- ggplot(draws, aes(x = value, y = 0)) +
    geom_blank(data = panel_range, aes(x = value, y = 0)) +
    stat_slab(fill = "gray70") +
    stat_pointinterval(.width = hdi_width, point_interval = median_hdci, point_size = 2) +
    geom_vline(data = reference, aes(xintercept = value, colour = line, linetype = line), linewidth = 0.7) +
    scale_colour_manual(values = c("Generating population value" = "blue", "SD of the simulated participants" = "red"),
                        name = NULL) +
    scale_linetype_manual(values = c("Generating population value" = "dotted", "SD of the simulated participants" = "solid"),
                          name = NULL) +
    facet_wrap(~ label, scales = "free_x", ncol = facet_ncol, labeller = label_parsed) +
    scale_x_continuous(n.breaks = 4) +
    coord_cartesian(ylim = c(0, 1.3), clip = "off") +
    theme_minimal(base_size = 13) +
    theme(panel.grid = element_blank(), panel.spacing.x = unit(1.5, "lines"), axis.title.y = element_blank(), axis.text.y = element_blank(),
          axis.ticks.y = element_blank(), axis.line.y = element_blank(),
          axis.line.x = element_line(colour = "grey30"), axis.text.x = element_text(size = 8),
          legend.position = "bottom") +
    labs(x = "Posterior value (x axis starts at 0)")

  height_in <- height_per_row_density * ceiling(length(fitted_pars) / facet_ncol) + 0.4
  attr(p, "height_in") <- height_in
  saveRDS(p, artifact_path("fig2_population_scale", N))
  ggsave(output_path("08_population_scale", N, "pdf"), p, width = fig_width, height = height_in, bg = "white")
  ggsave(output_path("08_population_scale", N, "png"), p, width = fig_width, height = height_in, dpi = 300, bg = "white")
}
