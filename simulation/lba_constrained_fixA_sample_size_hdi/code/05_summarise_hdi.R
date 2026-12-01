#### SUMMARISE THE HDI OF EVERY QUANTITY ####
# reads: artifacts/weber_step_draws_<job>.rds, fit_done_<job>.rds
# writes: artifacts/all_step_draws.rds, artifacts/hdi_summary.rds, output/05_hdi_summary.csv
# Perception - action: the two groups are independent, so draw k of one posterior minus draw k of the other
# is a draw from the posterior of the difference (both cut to the shorter chain length).

finished_jobs <- jobs |> filter(file.exists(artifact_path("weber_step_draws", job_id)))
condition_draws <- map(finished_jobs$job_id, function(id) readRDS(artifact_path("weber_step_draws", id))) |>
  list_rbind()

difference_draws <- condition_draws |>
  select(condition, N, quantity, .draw, value, true, converged) |>
  pivot_wider(names_from = condition, values_from = c(value, true, converged)) |>
  filter(!is.na(value_perception), !is.na(value_action)) |>
  transmute(condition = "difference", N, quantity, .draw,
            value     = value_perception - value_action,
            true      = true_perception - true_action,
            converged = converged_perception & converged_action)

all_step_draws <- bind_rows(select(condition_draws, -job_id), difference_draws) |>
  mutate(condition = factor(condition_labels[condition], levels = condition_labels))

hdi_summary <- all_step_draws |>
  group_by(condition, N, quantity) |>
  summarise(true      = first(true),
            converged = first(converged),
            median_hdci(value, .width = hdi_width_level),
            n_draws   = n(),
            .groups   = "drop") |>
  rename(median = y, hdi_lower = ymin, hdi_upper = ymax) |>
  mutate(hdi_width     = hdi_upper - hdi_lower,
         covers_true   = true >= hdi_lower & true <= hdi_upper,
         excludes_zero = hdi_lower > 0 | hdi_upper < 0) |>
  select(condition, N, quantity, true, median, hdi_lower, hdi_upper, hdi_width, covers_true, excludes_zero,
         converged, n_draws)

# Convergence of each fit beside the table
fit_summary <- map(finished_jobs$job_id, function(id) as_tibble(readRDS(artifact_path("fit_done", id)))) |>
  list_rbind() |>
  select(job_id, minutes, rhat_max, ess_min, converged)
print(fit_summary)
print(hdi_summary, n = Inf)

saveRDS(all_step_draws, file.path(artifacts_dir, "all_step_draws.rds"))
saveRDS(hdi_summary,    file.path(artifacts_dir, "hdi_summary.rds"))
saveRDS(fit_summary,    file.path(artifacts_dir, "fit_summary.rds"))
write_csv(mutate(hdi_summary, across(where(is.numeric), \(x) round(x, 3))), file.path(output_dir, "05_hdi_summary.csv"))
write_csv(mutate(fit_summary, across(where(is.numeric), \(x) round(x, 3))), file.path(output_dir, "05_fit_convergence.csv"))
