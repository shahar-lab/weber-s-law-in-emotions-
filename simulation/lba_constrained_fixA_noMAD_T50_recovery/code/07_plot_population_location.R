#### FIGURE 1: POPULATION LOCATION ####
# reads: artifacts/draws_pop_N*.rds, true_population_N*.rds, true_parameters_N*.rds
# writes: artifacts/fig1_population_location_N*.rds, output/07_population_location_N*.{pdf,png}
# Posterior density of every population location mu. Blue dotted line: the generating population value.
# Red line: the mean of the simulated participants' true values (what this sample can recover).
# The x axis spans the whole range of the participants' true values (plus the posterior), so the posterior width
# is seen against the real spread of the parameter.

for (N in n_subjects_set) {
  true_population <- readRDS(artifact_path("true_population", N))
  true_fitted     <- map_to_fitted(readRDS(artifact_path("true_parameters", N)))
  fitted_pars     <- names(true_population$fitted$mu)
  strip_labels    <- paste0('mu["', label_par(fitted_pars), '"]')
  as_label        <- function(par) factor(paste0('mu["', label_par(par), '"]'), levels = strip_labels)

  draws <- readRDS(artifact_path("draws_pop", N)) |>
    filter(type == "mu") |>
    mutate(label = as_label(parameter))
  reference <- bind_rows(
    tibble(parameter = fitted_pars, value = unname(true_population$fitted$mu[fitted_pars]),
           line = "Generating population value"),
    tibble(parameter = fitted_pars, value = colMeans(true_fitted[, fitted_pars]),
           line = "Mean of the simulated participants")) |>
    mutate(label = as_label(parameter))

  # x range per panel: all participants' true values and all posterior draws
  panel_range <- bind_rows(
    tibble(parameter = rep(fitted_pars, each = nrow(true_fitted)), value = unlist(true_fitted[, fitted_pars])),
    select(draws, parameter, value)) |>
    group_by(parameter) |>
    summarise(lower = min(value), upper = max(value), .groups = "drop") |>
    pivot_longer(c(lower, upper), values_to = "value") |>
    mutate(label = as_label(parameter))

  p <- ggplot(draws, aes(x = value, y = 0)) +
    geom_blank(data = panel_range, aes(x = value, y = 0)) +
    stat_slab(fill = "gray70") +
    stat_pointinterval(.width = hdi_width, point_interval = median_hdci, point_size = 2) +
    geom_vline(data = reference, aes(xintercept = value, colour = line, linetype = line), linewidth = 0.7) +
    scale_colour_manual(values = c("Generating population value" = "blue", "Mean of the simulated participants" = "red"),
                        name = NULL) +
    scale_linetype_manual(values = c("Generating population value" = "dotted", "Mean of the simulated participants" = "solid"),
                          name = NULL) +
    facet_wrap(~ label, scales = "free_x", ncol = facet_ncol, labeller = label_parsed) +
    scale_x_continuous(n.breaks = 4) +
    coord_cartesian(ylim = c(0, 1.3), clip = "off") +
    theme_minimal(base_size = 13) +
    theme(panel.grid = element_blank(), panel.spacing.x = unit(1.5, "lines"), axis.title.y = element_blank(), axis.text.y = element_blank(),
          axis.ticks.y = element_blank(), axis.line.y = element_blank(),
          axis.line.x = element_line(colour = "grey30"), axis.text.x = element_text(size = 8),
          legend.position = "bottom") +
    labs(x = "Posterior value (x axis spans the participants' true values)")

  height_in <- height_per_row_density * ceiling(length(fitted_pars) / facet_ncol) + 0.4
  attr(p, "height_in") <- height_in
  saveRDS(p, artifact_path("fig1_population_location", N))
  ggsave(output_path("07_population_location", N, "pdf"), p, width = fig_width, height = height_in, bg = "white")
  ggsave(output_path("07_population_location", N, "png"), p, width = fig_width, height = height_in, dpi = 300, bg = "white")
}
