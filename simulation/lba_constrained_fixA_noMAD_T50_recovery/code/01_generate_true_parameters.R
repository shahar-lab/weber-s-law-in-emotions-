#### GENERATE TRUE PARAMETERS ####
# reads: settings from main.R
# writes: artifacts/true_population_N*.rds, true_parameters_N*.rds, rng_state_N*.rds
# Agents are drawn directly from the generating model's own population (population_<model>() and
# draw_participants_<model>() in models/<model>/<model>.R). Here the generating model is the fitted model,
# so no agent is changed after the draw and the fitted-model truths are the generating population itself.
# set.seed() is used on purpose so the agents (and, through the saved RNG state, the data) are reproducible.

population <- population_generative(gen)   # list(mu, Sigma), estimation scale
gen_names  <- names(population$mu)
mu_gen     <- population$mu
Sigma_gen  <- population$Sigma
sd_gen     <- sqrt(diag(Sigma_gen))

# The fitted model's parameters are affine in the generating ones: f(x) = f(0) + W x, W[, k] = f(e_k) - f(0)
# (W is the identity matrix when the generating and fitted models are the same)
zero_gen    <- setNames(numeric(length(gen_names)), gen_names)
f_zero      <- unlist(map_to_fitted(zero_gen))
W           <- sapply(gen_names, function(k) { e <- zero_gen; e[k] <- 1; unlist(map_to_fitted(e)) - f_zero })
fitted_pars <- names(sampled_pars(design_fitted(n_subjects_set[1])))
W           <- W[fitted_pars, , drop = FALSE]
mu_fitted   <- unlist(map_to_fitted(mu_gen))[fitted_pars]
sigma_fitted <- sqrt(diag(W %*% Sigma_gen %*% t(W)))

for (N in n_subjects_set) {
  seed <- base_seed + 1e6 * scenario_index + 1e3 * N + replicate_index
  set.seed(seed)
  alpha <- draw_participants(N, mu_gen, Sigma_gen)
  saveRDS(get(".Random.seed", envir = globalenv()), artifact_path("rng_state", N))

  true_population <- list(
    N = N, seed = seed, generative_model = generative_model,
    generating = list(mu = mu_gen, sigma = sd_gen, cov = Sigma_gen),
    fitted     = list(mu = mu_fitted, sigma = setNames(sigma_fitted, fitted_pars), W = W))
  saveRDS(true_population, artifact_path("true_population", N))
  saveRDS(alpha,           artifact_path("true_parameters", N))
}
