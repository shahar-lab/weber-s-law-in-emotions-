#### EXTRACT THE WEBER STEPS ####
# reads: artifacts/emc_fit_<job>.RData, fit_done_<job>.rds, true_population_<job>.rds
# writes: artifacts/weber_step_draws_<job>.rds (one row per draw x quantity, with the true value)
# Each step is a difference of two population means (log sv of the correct accumulator), computed per draw.

for (i in seq_len(nrow(jobs))) {
  job <- jobs[i, ]
  if (!file.exists(artifact_path("fit_done", job$job_id))) {
    message(job$job_id, ": no finished fit, skipped")
    next
  }
  true_population <- readRDS(artifact_path("true_population", job$job_id))
  fit_done        <- readRDS(artifact_path("fit_done", job$job_id))

  fit_env <- new.env()
  load(artifact_path("emc_fit", job$job_id, "RData"), envir = fit_env)
  emc <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))
  mu  <- get_pars(emc, selection = "mu", merge_chains = TRUE, return_mcmc = FALSE)   # parameters x draws

  step_draws <- weber_steps |>
    mutate(draws = map2(higher, lower, function(h, l) tibble(.draw = seq_len(ncol(mu)), value = mu[h, ] - mu[l, ])),
           true  = unname(true_population$mu[higher] - true_population$mu[lower])) |>
    select(quantity, true, draws) |>
    unnest(draws)

  mean_step_draws <- step_draws |>
    group_by(.draw) |>
    summarise(value = mean(value), true = mean(true), .groups = "drop") |>
    mutate(quantity = mean_step_label)

  weber_step_draws <- bind_rows(step_draws, mean_step_draws) |>
    mutate(job_id = job$job_id, condition = job$condition, N = job$N, converged = fit_done$converged,
           quantity = factor(quantity, levels = c(weber_steps$quantity, mean_step_label)))

  saveRDS(weber_step_draws, artifact_path("weber_step_draws", job$job_id))
  rm(emc, fit_env, mu); gc()
}
