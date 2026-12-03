# Simulation Notebook: sample size and the posterior width of the Weber step (lba_constrained_fixA, EMC2)

**Generative model:** `models/lba_constrained_fixA/` (agents drawn from the model's own population, once per condition)
**Fitted model:** `models/lba_constrained_fixA/` (the same model for both conditions; it estimates a free sv per valence and does not impose Weber's law)
**Job-folder:** `simulation/lba_constrained_fixA_sample_size_hdi/`
**Modelled on:** `shahar-lab/PHQ9_VS_CBCU/simulation/reliability_difference_sample_size_ICC` (HDI width of a difference by sample size)
**Date Created:** 2026-12-01

## 1. Question

How narrow is the 90% HDI of the Weber step at the population level, and of the perception - action difference in that step, with 50, 100 or 150 participants per condition? The study has no target width and no decision rule; it reports widths only.

* **H1 (Weber step):** log sv of the correct (tracking) accumulator grows with intensity. Four steps: 7 - 6 and 8 - 7 on positive images, 3 - 4 and 2 - 3 on negative images, and their mean.
* **H3 (perception - action):** the step is larger in perception than in action. The two conditions are separate groups of participants (between-subjects), so the conditions are fitted separately and the posterior of the difference is draw k of perception minus draw k of action.

## 2. Design (set in `main.R`)

* **Conditions:** perception, Weber strength 1 (true steps 0.336 for 7 - 6 and 3 - 4, 0.251 for 8 - 7 and 2 - 3, mean 0.294); action, Weber strength 0 (all steps 0). Nothing else differs between the conditions.
* **n_subjects:** 50, 100, 150 per condition. One simulated dataset per condition x N (6 fits).
* **n_trials:** 22/24/23/24/23/22 for valence 2/3/4/6/7/8 (preregistered; 138 per participant). **n_sessions:** 1.
* **Population (natural scale):** correct drift 1.5 / 2.1 / 2.7 (intensity 1..3); incorrect drift 0.8 with sv fixed at 1; correct sv 0.8 at intensity 1, log sv rising by Weber strength x log(v_i / v_1); B 1.5 (emotional), 1.7 (neutral); A fixed at 0.4; t0 0.30 s.
* **Population scale (estimation scale):** SD v 0.25, log sv 0.15, log B 0.20, log t0 0.15; within-family correlation 0.3 (v, sv, B). No unit-interval transform.
* **Seed:** 20261106 + 1e6 x condition index (perception 1, action 2) + 1e3 x N + 1.
* **Exclusions:** no response or RT > 10 s; RT < 0.15 s. No MAD cutoff.
* **Sampler:** EMC2 3.5.0, 4 chains per fit, blocked covariance by family, priors from `lba_constrained_fixA_emc2.R` (v ~ N(1, 1), log sv ~ N(0, 0.3), log B ~ N(log 1.2, 0.5), log t0 ~ N(log 0.3, 0.4)). Preburn 150; burn at least 1500 then until max R-hat < 1.1; adapt to 600 unique particles; sample at least 1500 then until R-hat < 1.1 and ESS > 150 on mu and alpha; each stage at most 1800 iterations per chain.
* **Unconverged fits** are kept and flagged (hollow points in Figure 1; `converged` column in the table). To extend one, delete its `fit_done_<job>.rds` and rerun `main.R`; the fit resumes from its autosave.
* **Parallel:** `n_workers` = 2 fits at once (8 cores), because another long fit was running when this study started; 3 is fine on a free machine. Largest N first. Worker progress: `artifacts/03_worker_log.txt`.
* **Rerunning:** true parameters, data and finished fits are not redrawn or refitted if their files exist. To start over, empty `artifacts/`.
* **HDI:** 90%, highest-density continuous interval (`ggdist::median_hdci`) on all posterior draws.
* **True value** of each step is the generating population value (from `true_population_<job>.rds`), not the mean of the drawn agents.

## 3. Pipeline

| Script | Writes |
|---|---|
| `01_generate_true_parameters.R` | `true_population_<job>`, `true_parameters_<job>`, `rng_state_<job>` |
| `02_generate_data.R` | `simulated_data_<job>`, `exclusion_counts_<job>` |
| `03_fit_models.R` | `emc_fit_<job>.RData`, `fit_data_md5_<job>`, `fit_done_<job>` |
| `04_extract_weber_steps.R` | `weber_step_draws_<job>` |
| `05_summarise_hdi.R` | `all_step_draws`, `hdi_summary`, `fit_summary`; `output/05_hdi_summary.csv`, `05_fit_convergence.csv` |
| `06_plot_hdi_width.R` | `output/06_hdi_width_by_sample_size.{pdf,png}` |
| `07_plot_intervals.R` | `output/07_intervals_by_sample_size.{pdf,png}` |
| `08_plot_posterior_densities.R` | `output/08_posterior_densities_by_sample_size.{pdf,png}` (full posterior per condition x quantity x N) |
| `09_compile_pdf.R` | `output/09_sample_size_figures.pdf` |

`<job>` is `perception_N050`, `action_N150`, etc.

## 4. Findings / Summary

* (Leave this section blank until the fits have run and the figures have been inspected.)
