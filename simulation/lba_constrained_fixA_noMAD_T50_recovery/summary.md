# Recovery Notebook: lba_constrained_fixA self-recovery, 50 trials per valence group (EMC2 LBA, perception scenario, N = 30, exploratory)

**Generative model:** `models/lba_constrained_fixA/` (the fitted model itself: agents are drawn from its own 17-parameter population; see Section 2)
**Fitted model:** `models/lba_constrained_fixA/` (constrained non-tracking accumulator, A fixed at 0.4; 17 free parameters. Not the preregistered model)
**Job-folder:** `simulation/lba_constrained_fixA_noMAD_T50_recovery/`
**Cloned from:** `simulation/lba_constrained_fixA_noMAD_recovery/` (left untouched)
**Date Created:** 2026-11-29

**Why this study:** the source study did not converge (max R-hat 1.91 on mu, 1.63 on alpha). One of its three chains collapsed the between-participant SDs of v and sv towards zero, which flattened individual recovery. Even in the two healthy chains, individual sv recovered weakly (r about 0.2 to 0.5), and with about 23 trials per tracking cell each participant's posterior SD for sv was as wide as the population SD. The posterior correlations stayed below |0.66|, so there is no sign of structural non-identification. The source study's generator also gave each agent freedoms the fitted model removes: an individual A, an individual non-tracking sv per cell, and an individual non-tracking v per cell. That causes participant-level bias that more trials do not remove. This exploratory study asks one question: when the data come from the fitted model itself and there are 50 trials per cell (about twice the source study's 23), are the individual parameters recovered? If yes, the source study's problem was too little data and/or a mismatch between the generating and fitted models, not identification. Because this study changes trials, N and the generator at once, it is not a direct comparison with the source study.

## 1. Design (set in `main.R`)

* **What differs from the source study:** self-recovery (agents drawn from `lba_constrained_fixA`'s own population); 50 trials per valence group instead of about 23; N = 30 instead of 100 (run budget of about 3 hours); 4 chains instead of 3; explicit burn-in and sampling minimums; a convergence gate in `code/04`. Population values, priors, exclusions and the fitted model are unchanged
* **n_subjects:** N = 30 (new agents: the seed depends on N)
* **n_trials:** 300 per participant (50 for each of valence 2, 3, 4, 6, 7, 8).
* **n_sessions:** 1
* **Population location (`mu_*`) of the generating model:** tracking v 1.5 / 2.1 / 2.7 (valence 6, 7, 8 on the emotional accumulator; 4, 3, 2 on the neutral accumulator); non-tracking v 0.8 (npos and nneg); tracking sv 0.8 at the lowest intensity with log sv rising by log(v_i / v_1) (Weber strength 1); B 1.5 (emotional) and 1.7 (neutral); t0 0.30 s. Fixed in the model, the same for every agent: A 0.4 and non-tracking sv 1.0
* **Population scale (`sigma_*`):** SDs on the estimation scale: v 0.25 (all eight drifts, including npos and nneg), log sv 0.15, log B 0.20, log t0 0.15; within-family correlation 0.3 (v, sv, B), none across families
* **Unit-interval transforms:** none (v on the real line; sv, B, A, t0 on the log scale; threshold b = A + B)
* **Sampler:** EMC2 3.5.0, 4 chains (one core each), blocked covariance by parameter family. EMC2 runs each stage in steps of 100 iterations; all counts are per chain. Preburn: 150. Burn: at least 1500, then until max R-hat < 1.1 on mu and alpha. Adapt: until 600 unique particles (EMC2 default). Sample: at least 1500, then until R-hat < 1.1 and ESS > 150 on mu and alpha. Each stage stops after at most 18 steps (1800 iterations). Note: the source study's summary described "blocks of 1000, at most 20 blocks"; in EMC2, `max_tries` counts 100-iteration steps, so that study's sampling stopped at about 1900 iterations without converging
* **Convergence gate:** if the sample criteria are not met, `code/04` stops with an error and writes no `fit_done` marker. Re-running `main.R` resumes the saved fit and extends sampling by up to 1800 iterations per chain. `allow_unconverged <- TRUE` lets the pipeline continue anyway
* **Priors (researcher to review; not preregistered):** v ~ N(1, 1); log sv ~ N(0, 0.3); log B ~ N(log 1.2, 0.5); log t0 ~ N(log 0.3, 0.4); population covariance: EMC2 default (Huang-Wand, df 2, scale 0.3). A is a constant (log 0.4), so it has no prior
* **Exclusions applied to the generated data:** no response or RT > 10 s; RT < 0.15 s. No MAD cutoff
* **Recovery criteria:** none set by the researcher; the report lists R-hat, ESS, Pearson r, bias, precision, 90% HDI coverage and trade-offs without a verdict

### Fixed parameters of the fitted model

| Name | Fixed at (estimation scale) | After exp() | What it is |
|---|---|---|---|
| `sv_cellvnpos`, `sv_cellvnneg` | 0 | 1 | Drift-rate variability of the non-tracking accumulator; fixes the scale of the model. In this study every agent's non-tracking sv is also 1 |
| `A` | -0.916 | 0.4 | Range of the start point. In this study every agent's A is 0.4, so the constant is each agent's true value |

### Display names (figures and report tables; set in `par_labels` in `main.R`)

"correct" is the accumulator that matches the image (emotional for valence 6, 7, 8; neutral for valence 2, 3, 4). It is unrelated to the "true" (generating) value in the recovery plots.

| EMC2 name | Display name | Meaning |
|---|---|---|
| `v_cellvt2` … `v_cellvt8` | `drift_correct_valence2` … `drift_correct_valence8` | Drift rate of the correct accumulator at that valence |
| `v_cellvnpos` | `drift_incorrect_positive` | Drift rate of the neutral accumulator on positive images (valence 6, 7, 8) |
| `v_cellvnneg` | `drift_incorrect_negative` | Drift rate of the emotional accumulator on negative images (valence 2, 3, 4) |
| `sv_cellvt2` … `sv_cellvt8` | `SV_correct_valence2` … `SV_correct_valence8` | Drift-rate SD (log scale) of the correct accumulator at that valence |
| `B_lRemotional`, `B_lRneutral` | `B_emotional`, `B_neutral` | Threshold distance above A (b = A + B, log scale) per accumulator |
| `t0` | `t0` | Non-decision time (log scale) |

## 2. Generating true parameters

* `population_lba_constrained_fixA()` (in `models/lba_constrained_fixA/lba_constrained_fixA.R`) turns the population values above into the 17 population means and the 17 x 17 covariance on the estimation scale. It checks that A and the non-tracking sv equal the design constants
* `draw_participants_lba_constrained_fixA()` draws the agents from that multivariate normal with EMC2 `make_random_effects()`, seed = 20261106 + 1e6 + 1e3 * 30 + 1. No agent is changed after the draw, and `map_to_fitted()` is the identity, so the true values are the drawn values
* Change on 2026-12-01: this replaces the earlier generator (agents drawn from `lba_cellmeans`, then forced into this model's form by `self_consistent`). The same seed now gives different agents, and npos/nneg now have SD 0.25 instead of 0.18. Results from before this date came from the earlier generator
* Artifacts: `true_population_N030.rds`, `true_parameters_N030.rds`, `rng_state_N030.rds`
* Output: `02_true_parameters_dots_N030` (dot histograms of the true agent values with the population density)

## 3. Generating data

* Generating definition: `generate_lba_constrained_fixA()` in `models/lba_constrained_fixA/lba_constrained_fixA.R`.
* Artifacts: `simulated_data_N030.rds` (+ `.csv` copy), `exclusion_counts_N030.rds`

## 4. Recovering parameters

* Fitting definition: `models/lba_constrained_fixA/lba_constrained_fixA_emc2.R` (EMC2 design, blocked covariance, priors)
* Fitted fresh; no earlier fit is reused. `code/04` stores the MD5 of `simulated_data_N030.rds` with the fit and stops if an existing fit or `fit_done` marker belongs to different data
* Artifacts: `emc_fit_N030.RData`, `fit_data_md5_N030.rds`, `fit_done_N030.rds` (includes max R-hat, min ESS, converged), `draws_pop_N030.rds`, `draws_sbj_N030.rds`, `chains_mu_N030.rds`, `convergence_N030.rds`, `recovered_parameters_N030.rds`, `recovery_table_N030.rds`

## 5. Findings / Summary

* (Leave this section blank until the model is fitted and the Word/PDF report has been inspected.)
* Required deliverables in `output/`: `12_recovery_report.docx` (narrative, embedded figures, APA captions) and `11_recovery_figures_N030.pdf` (multi-page vector PDF: Figure 1 population locations, Figure 2 population scales, Figure 3 true vs recovered per parameter, trace plots, posterior correlations); each figure is also saved as PDF and PNG (`07_`, `08_`, `09_`, `10_`).

## 6. Manuscript excerpt: example 1

[Placeholder. After the researcher inspects the results, a short paragraph describing the recovery design: sample size, generating population distributions, exclusions, and the fitted model.]

## 7. Manuscript excerpt: example 2

[Placeholder. After the researcher inspects the results, a short paragraph reporting the recovery result: population coverage and participant-level Pearson r, bias and precision.]
