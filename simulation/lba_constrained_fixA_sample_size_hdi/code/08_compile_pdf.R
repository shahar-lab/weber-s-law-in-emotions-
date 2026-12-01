#### COMPILE THE FIGURES INTO ONE PDF ####
# reads: artifacts/fig1_hdi_width.rds, fig2_intervals.rds
# writes: output/08_sample_size_figures.pdf (one figure per page, vector)

figures <- list(readRDS(file.path(artifacts_dir, "fig1_hdi_width.rds")),
                readRDS(file.path(artifacts_dir, "fig2_intervals.rds")))

pdf(file.path(output_dir, "08_sample_size_figures.pdf"), width = 10, height = 8, onefile = TRUE)
for (figure in figures) print(figure)
dev.off()
