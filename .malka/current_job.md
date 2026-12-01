# Approved Job Card (confirmed by the researcher, 2026-12-01)

Job Card
JOB
Sample-size simulation: 90% HDI width of the Weber steps (log sv) in perception, action, and perception - action, at three sample sizes
FOLDER
simulation/lba_constrained_fixA_sample_size_hdi/ (new)
ROUTED READS
- 04-simulations/context.md
- 04-simulations/template_main.R
- 04-simulations/template_summary.md
- visualization/plot-types/plot-posterior.md
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/COLOR_STANDARD.md
CHECKS
- Which `models/` definition generates and which is fitted
- Population location and scale per parameter (set in `main.R`)
- `n_subjects`, `n_trials`, `n_sessions`
- Sampler (Stan, brms, or other)
- Logistic transform onto the unit interval, or none
- Which parameters or effects
- Effect vs bounded vs other
- Single figure or composite
SPECIFICATION
- Generating and fitted model: lba_constrained_fixA (self-recovery). No unit-interval transform.
- Population: as simulation/lba_constrained_fixA_noMAD_T50_recovery/main.R (tracking v 1.5/2.1/2.7; non-tracking v 0.8, sv 1 fixed; tracking sv0 0.8; B 1.5/1.7; A 0.4 fixed; t0 0.30; SDs v 0.25, log sv 0.15, log B 0.20, log t0 0.15; within-family cor 0.3).
- Conditions (between-subjects, independent groups): perception = Weber strength 1; action = Weber strength 0. Nothing else differs.
- n_subjects per condition: 50, 100, 150. One dataset per condition x N (6 fits). Seed = 20261106 + 1e6 * condition index + 1e3 * N + 1.
- n_trials 22/24/23/24/23/22 (valence 2/3/4/6/7/8), n_sessions 1.
- Exclusions: (a) no response or RT > 10 s, (b) RT < 0.15 s. No MAD.
- Sampler: EMC2, 4 chains, blocked covariance, model priors; preburn 150; burn >= 1500 until max R-hat < 1.1; adapt 600 unique; sample >= 1500 until R-hat < 1.1 and ESS > 150 on mu and alpha; max 18 steps of 100 per stage. Unconverged fits are kept and flagged. 3 fits in parallel; resumable.
- Quantities (population mu, log sv): steps 7-6, 8-7 (positive), 3-4, 2-3 (negative), and their mean; per condition and perception - action (draw-wise difference of independent posteriors).
- HDI: 90% only. No reference line on the width figure.
- Outputs: HDI-width figure (x = N, y = width, facet = quantity, colour = condition, points + lines, hollow = unconverged); interval figure (median + 90% HDI per quantity x N x condition, zero line, true value marked); CSV table; multi-page PDF; summary.md. No Word report.
