#### COMPILE THE FIGURES INTO ONE PDF ####
# reads: artifacts/fig1_hdi_width.rds, fig2_intervals.rds, fig3_posterior_densities.rds
# writes: output/09_sample_size_figures.pdf (one figure per page, vector)

figures <- list(readRDS(file.path(artifacts_dir, "fig1_hdi_width.rds")),
                readRDS(file.path(artifacts_dir, "fig2_intervals.rds")),
                readRDS(file.path(artifacts_dir, "fig3_posterior_densities.rds")))

pdf(file.path(output_dir, "09_sample_size_figures.pdf"), width = 12, height = 8, onefile = TRUE)
for (figure in figures) print(figure)
dev.off()
