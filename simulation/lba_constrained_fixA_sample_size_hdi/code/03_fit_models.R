#### FIT THE MODEL TO EVERY DATASET ####
# reads: artifacts/simulated_data_<job>.rds
# writes: artifacts/emc_fit_<job>.RData (EMC2 autosave), fit_data_md5_<job>.rds, fit_done_<job>.rds (marker)
# Up to n_workers fits run at once (largest N first). A job with a fit_done marker is skipped; a job with only
# an autosave resumes from it, but only if that fit was made from the current simulated data (MD5 check).
# Progress of every worker is written to artifacts/03_worker_log.txt.

fit_one_job <- function(job_id) {
  fit_file  <- artifact_path("emc_fit", job_id, "RData")
  md5_file  <- artifact_path("fit_data_md5", job_id)
  data_file <- artifact_path("simulated_data", job_id)
  data_md5  <- unname(md5sum(data_file))
  if (file.exists(fit_file) && !identical(readRDS(md5_file), data_md5)) {
    stop(job_id, ": the saved fit was not made from the current simulated data. Delete its emc_fit and fit_data_md5 files.")
  }

  df  <- readRDS(data_file)
  emc <- if (file.exists(fit_file)) fit_file else {
    saveRDS(data_md5, md5_file)
    design_fit <- design_fitted(nlevels(df$subjects))
    make_emc(df, design_fit, type = "blocked", par_groups = par_groups_fitted(design_fit),
             prior_list = prior_fitted(design_fit), n_chains = n_chains, compress = compress_rt)
  }

  start_time <- Sys.time()
  emc <- fit(emc, fileName = fit_file, cores_for_chains = n_chains, verbose = FALSE,
             stop_criteria = stop_criteria, max_tries = max_tries, step_size = step_size)
  minutes <- as.numeric(difftime(Sys.time(), start_time, units = "mins"))

  # Convergence against the sample-stage criteria; an unconverged fit is kept and flagged
  rule     <- stop_criteria$sample
  rhat_max <- max(sapply(rule$selection, function(s) max(as.numeric(unlist(
    gd_summary(emc, selection = s, stat = "max", stat_only = TRUE))), na.rm = TRUE)))
  ess_min  <- min(sapply(rule$selection, function(s) min(as.numeric(unlist(
    ess_summary(emc, selection = s, stat = "min", stat_only = TRUE))), na.rm = TRUE)))
  fit_done <- list(job_id = job_id, minutes = minutes, rhat_max = rhat_max, ess_min = ess_min,
                   converged = rhat_max < rule$max_gd && ess_min > rule$min_es, data_md5 = data_md5)
  saveRDS(fit_done, artifact_path("fit_done", job_id))
  message(sprintf("%s: %.0f min, max R-hat %.3f, min ESS %.0f", job_id, minutes, rhat_max, ess_min))
  fit_done
}

jobs_to_fit <- jobs |>
  filter(!file.exists(artifact_path("fit_done", job_id))) |>
  arrange(desc(N))
message(nrow(jobs_to_fit), " of ", nrow(jobs), " fits to run")

if (nrow(jobs_to_fit) > 0) {
  cluster <- makeCluster(min(n_workers, nrow(jobs_to_fit)), outfile = file.path(artifacts_dir, "03_worker_log.txt"))
  clusterExport(cluster, c("artifacts_dir", "models_dir", "fitted_model", "artifact_path", "n_chains", "compress_rt",
                           "stop_criteria", "max_tries", "step_size"))
  clusterEvalQ(cluster, {
    library(EMC2)
    library(tools)
    source(file.path(models_dir, fitted_model, paste0(fitted_model, "_emc2.R")))
    design_fitted     <- get(paste0("design_", fitted_model))
    prior_fitted      <- get(paste0("prior_", fitted_model))
    par_groups_fitted <- get(paste0("par_groups_", fitted_model))
    NULL
  })
  fit_results <- parLapplyLB(cluster, jobs_to_fit$job_id, fit_one_job)
  stopCluster(cluster)
}
