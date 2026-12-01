#### GENERATE DATA ####
# reads: artifacts/true_parameters_<job>.rds, rng_state_<job>.rds
# writes: artifacts/simulated_data_<job>.rds, exclusion_counts_<job>.rds
# The saved RNG state is restored so the trials continue the random stream that drew the agents.
# A job whose simulated_data file already exists is skipped.

for (i in seq_len(nrow(jobs))) {
  job <- jobs[i, ]
  if (file.exists(artifact_path("simulated_data", job$job_id))) {
    message(job$job_id, ": simulated data exist, skipped")
    next
  }

  true_parameters <- readRDS(artifact_path("true_parameters", job$job_id))
  assign(".Random.seed", readRDS(artifact_path("rng_state", job$job_id)), envir = globalenv())

  df_raw <- generate_data(job$N, n_trials, true_parameters)

  # Basic trimming, in order: (a) no response or rt > max_rt, (b) rt < min_rt
  no_response <- !is.finite(df_raw$rt) | df_raw$rt > excl$max_rt
  df_a        <- df_raw[!no_response, ]
  too_fast    <- df_a$rt < excl$min_rt
  df          <- df_a[!too_fast, ]
  df$subjects <- droplevels(df$subjects)

  exclusion_counts <- tibble(job_id = job$job_id, condition = job$condition, N = job$N, total = nrow(df_raw),
                             no_response = sum(no_response), too_fast = sum(too_fast), kept = nrow(df))
  print(exclusion_counts)

  saveRDS(df,               artifact_path("simulated_data", job$job_id))
  saveRDS(exclusion_counts, artifact_path("exclusion_counts", job$job_id))
}
