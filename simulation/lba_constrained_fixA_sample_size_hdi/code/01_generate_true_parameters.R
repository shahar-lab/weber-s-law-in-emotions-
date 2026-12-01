#### GENERATE TRUE PARAMETERS ####
# reads: settings from main.R
# writes: artifacts/true_population_<job>.rds, true_parameters_<job>.rds, rng_state_<job>.rds
# One group of agents per condition x N, drawn from that condition's population (estimation scale).
# A job whose true_parameters file already exists is skipped; delete artifacts/ to draw new agents.

for (i in seq_len(nrow(jobs))) {
  job <- jobs[i, ]
  if (file.exists(artifact_path("true_parameters", job$job_id))) {
    message(job$job_id, ": true parameters exist, skipped")
    next
  }

  population_values <- modifyList(gen, list(weber_strength = weber_strength_by_condition[[job$condition]]))
  population        <- population_generative(population_values)

  condition_index <- match(job$condition, names(weber_strength_by_condition))
  seed <- base_seed + 1e6 * condition_index + 1e3 * job$N + replicate_index
  set.seed(seed)
  true_parameters <- draw_participants(job$N, population$mu, population$Sigma)
  saveRDS(get(".Random.seed", envir = globalenv()), artifact_path("rng_state", job$job_id))

  true_population <- list(job_id = job$job_id, condition = job$condition, N = job$N, seed = seed,
                          weber_strength = population_values$weber_strength,
                          mu = population$mu, sigma = sqrt(diag(population$Sigma)), cov = population$Sigma)
  saveRDS(true_population, artifact_path("true_population", job$job_id))
  saveRDS(true_parameters, artifact_path("true_parameters", job$job_id))
}
