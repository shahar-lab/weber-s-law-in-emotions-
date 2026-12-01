#### FIT MODEL ####
# reads: artifacts/simulated_data_N*.rds
# writes: artifacts/emc_fit_N*.RData (EMC2 autosave), fit_data_md5_N*.rds, fit_done_N*.rds (marker)
# An N whose marker exists is never refitted. If only the autosave exists, fit() resumes from it.
# An existing fit of the identical dataset (legacy_run_dir) is copied in once and resumed the same way.
# Both are allowed only if the fit belongs to the current simulated data (MD5 of simulated_data_N*.rds);
# after the data are regenerated, the old emc_fit, fit_data_md5 and fit_done files must be moved or deleted.

for (N in n_subjects_set) {
  fit_file    <- artifact_path("emc_fit", N, "RData")
  marker_file <- artifact_path("fit_done", N)
  md5_file    <- artifact_path("fit_data_md5", N)
  data_md5    <- unname(tools::md5sum(artifact_path("simulated_data", N)))
  fit_md5     <- if (file.exists(marker_file)) readRDS(marker_file)$data_md5 else
                 if (file.exists(md5_file)) readRDS(md5_file) else NULL
  if ((file.exists(marker_file) || file.exists(fit_file)) && !identical(fit_md5, data_md5)) {
    stop(sprintf(paste("N = %d: the existing fit (%s) was not made from the current simulated data.",
                       "Move or delete it, with fit_data_md5 and fit_done, to refit."), N, basename(fit_file)))
  }
  if (file.exists(marker_file)) {
    message("N = ", N, ": fit_done marker exists, fit skipped")
    next
  }

  # A finished legacy fit of the identical dataset is reused as it stands: copied in and marked done, never resumed
  if (!is.null(legacy_run_dir) && !file.exists(fit_file)) {
    legacy_fit <- file.path(legacy_run_dir, "fits_raw", paste0(sprintf(legacy_fit_name, N), ".RData"))
    legacy_res <- file.path(legacy_run_dir, "results", paste0(sprintf(legacy_fit_name, N), ".rds"))
    if (file.exists(legacy_fit) && file.exists(legacy_res)) {
      file.copy(legacy_fit, fit_file)
      legacy <- readRDS(legacy_res)
      saveRDS(list(N = N, minutes = legacy$minutes, draws = legacy$n_draws, reused_legacy_fit = TRUE,
                   data_md5 = data_md5), marker_file)
      message("N = ", N, ": legacy fit copied and marked done")
      next
    }
  }

  df         <- prep_data_fitted(readRDS(artifact_path("simulated_data", N)))
  design_fit <- design_fitted(N)
  emc <- if (file.exists(fit_file)) {
    fit_file
  } else {
    saveRDS(data_md5, md5_file)
    make_emc(df, design_fit, type = "blocked", par_groups = par_groups_fitted(design_fit),
             prior_list = prior_fitted(design_fit), n_chains = n_chains, compress = compress_rt)
  }

  start_time <- Sys.time()
  emc <- fit(emc, fileName = fit_file, cores_for_chains = n_chains, verbose = FALSE,
             stop_criteria = stop_criteria, max_tries = max_tries, step_size = step_size)
  minutes <- as.numeric(difftime(Sys.time(), start_time, units = "mins"))

  # Convergence gate: EMC2 only warns when a stage hits max_tries, so check the sample-stage criteria here.
  # Without the fit_done marker, re-running main.R resumes this fit and extends sampling by up to
  # max_tries * step_size iterations per chain.
  rule      <- stop_criteria$sample
  rhat_max  <- max(sapply(rule$selection, function(s) max(as.numeric(unlist(
    gd_summary(emc, selection = s, stat = "max", stat_only = TRUE))), na.rm = TRUE)))
  ess_min   <- min(sapply(rule$selection, function(s) min(as.numeric(unlist(
    ess_summary(emc, selection = s, stat = "min", stat_only = TRUE))), na.rm = TRUE)))
  converged <- rhat_max < rule$max_gd && ess_min > rule$min_es
  message(sprintf("N = %d: %.0f min, max R-hat %.3f, min ESS %.0f", N, minutes, rhat_max, ess_min))
  if (!converged && !allow_unconverged) {
    stop(sprintf(paste("N = %d did not converge (max R-hat %.3f, target < %.2f; min ESS %.0f, target > %d).",
                       "Re-run main.R to extend sampling, or set allow_unconverged <- TRUE to continue anyway."),
                 N, rhat_max, rule$max_gd, ess_min, rule$min_es))
  }

  n_draws <- ncol(get_pars(emc, selection = "mu", merge_chains = TRUE, return_mcmc = FALSE))
  saveRDS(list(N = N, minutes = minutes, draws = n_draws, rhat_max = rhat_max, ess_min = ess_min,
               converged = converged, data_md5 = data_md5), marker_file)
}
