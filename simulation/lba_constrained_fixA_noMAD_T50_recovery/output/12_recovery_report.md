# Parameter recovery: lba_constrained_fixA (EMC2 LBA)

## Design

Data were generated from lba_constrained_fixA (agents drawn from the fitted model's own population: self-recovery) and fitted with lba_constrained_fixA. N = 30 participants, 1 session(s); trials per valence group 2: 50, 3: 50, 4: 50, 6: 50, 7: 50, 8: 50 (300 per participant).

| Quantity | Value |
|---|---|
| Tracking drift rate v, intensity 1-3 | 1.5, 2.1, 2.7 |
| Non-tracking drift rate v | 0.8 |
| Non-tracking sv (fixed) | 1 |
| Tracking sv at intensity 1 | 0.8 |
| Weber strength | 1 |
| Threshold distance B (emotional, neutral) | 1.5, 1.7 |
| Start-point A (fixed) | 0.4 |
| Non-decision time t0 | 0.3 |
| Between-participant SD (estimation scale) | v = 0.25; sv = 0.15; B = 0.2; t0 = 0.15 |
| Within-family correlation (v, sv, B) | 0.3 |

Estimation: EMC2 3.5.0, 4 chains, blocked covariance by parameter family. Burn-in at least 1500 iterations; sampling at least 1500 iterations, extended in steps of 100 until R-hat < 1.1 and ESS > 150 for mu and alpha, up to 1800 iterations per stage (all per chain).

## Exclusions

| N | total | no_response | too_fast | kept |
|---|---|---|---|---|
| 30 | 9000 | 17 | 0 | 8983 |

## Convergence

| N | selection | rhat_max | ess_min |
|---|---|---|---|
| 30 | mu | 1.02 | 720.50 |
| 30 | alpha | 1.01 | 1572.10 |

## N = 30

### Participant level, per parameter

r = Pearson correlation; bias = mean of recovered - true; slope = OLS slope of recovered on true;
shrinkage = recovered SD / true SD (estimation scale).

| family | parameter | r | bias_mean | ols_slope | median_posterior_sd | true_sd | recovered_sd | shrinkage_ratio |
|---|---|---|---|---|---|---|---|---|
| v | drift_correct_valence2 | 0.21 | 0.04 | 0.12 | 0.24 | 0.20 | 0.12 | 0.59 |
| v | drift_correct_valence3 | 0.48 | 0.02 | 0.42 | 0.23 | 0.24 | 0.21 | 0.87 |
| v | drift_correct_valence4 | 0.85 | 0.00 | 0.88 | 0.20 | 0.30 | 0.31 | 1.03 |
| v | drift_correct_valence6 | 0.78 | -0.01 | 0.51 | 0.17 | 0.29 | 0.19 | 0.66 |
| v | drift_correct_valence7 | 0.67 | 0.00 | 0.35 | 0.19 | 0.28 | 0.15 | 0.52 |
| v | drift_correct_valence8 | 0.73 | 0.05 | 0.27 | 0.22 | 0.29 | 0.11 | 0.37 |
| v | drift_incorrect_positive | 0.73 | 0.03 | 0.35 | 0.19 | 0.24 | 0.11 | 0.48 |
| v | drift_incorrect_negative | 0.78 | -0.01 | 0.42 | 0.18 | 0.23 | 0.12 | 0.54 |
| sv | SV_correct_valence2 | 0.53 | 0.07 | 0.37 | 0.14 | 0.15 | 0.10 | 0.69 |
| sv | SV_correct_valence3 | 0.73 | 0.07 | 0.50 | 0.13 | 0.16 | 0.11 | 0.69 |
| sv | SV_correct_valence4 | 0.80 | 0.04 | 0.78 | 0.15 | 0.15 | 0.14 | 0.97 |
| sv | SV_correct_valence6 | 0.63 | 0.00 | 0.42 | 0.13 | 0.16 | 0.11 | 0.67 |
| sv | SV_correct_valence7 | 0.72 | 0.02 | 0.66 | 0.14 | 0.17 | 0.16 | 0.92 |
| sv | SV_correct_valence8 | 0.62 | 0.04 | 0.47 | 0.13 | 0.11 | 0.08 | 0.75 |
| B | B_emotional | 0.87 | -0.01 | 0.99 | 0.10 | 0.18 | 0.20 | 1.14 |
| B | B_neutral | 0.87 | 0.01 | 0.92 | 0.10 | 0.18 | 0.20 | 1.06 |
| t0 | t0 | 0.71 | 0.01 | 0.48 | 0.10 | 0.15 | 0.10 | 0.68 |

### Participant level, by family

| family | n_parameters | median_r | mean_bias | median_ols_slope | median_posterior_sd | median_shrinkage_ratio |
|---|---|---|---|---|---|---|
| v | 8 | 0.73 | 0.02 | 0.39 | 0.20 | 0.57 |
| sv | 6 | 0.67 | 0.04 | 0.49 | 0.14 | 0.72 |
| B | 2 | 0.87 | 0.00 | 0.96 | 0.10 | 1.10 |
| t0 | 1 | 0.71 | 0.01 | 0.48 | 0.10 | 0.68 |

### Population level (90% HDI)

| type | family | parameter | median | hdi_lower | hdi_upper | true | covered |
|---|---|---|---|---|---|---|---|
| mu | v | drift_correct_valence2 | 2.78 | 2.62 | 2.92 | 2.70 | TRUE |
| mu | v | drift_correct_valence3 | 2.07 | 1.94 | 2.21 | 2.10 | TRUE |
| mu | v | drift_correct_valence4 | 1.51 | 1.37 | 1.65 | 1.50 | TRUE |
| mu | v | drift_correct_valence6 | 1.47 | 1.36 | 1.58 | 1.50 | TRUE |
| mu | v | drift_correct_valence7 | 2.14 | 2.01 | 2.25 | 2.10 | TRUE |
| mu | v | drift_correct_valence8 | 2.74 | 2.61 | 2.88 | 2.70 | TRUE |
| mu | v | drift_incorrect_positive | 0.82 | 0.71 | 0.95 | 0.80 | TRUE |
| mu | v | drift_incorrect_negative | 0.76 | 0.65 | 0.88 | 0.80 | TRUE |
| mu | sv | SV_correct_valence2 | 0.43 | 0.34 | 0.51 | 0.36 | TRUE |
| mu | sv | SV_correct_valence3 | 0.15 | 0.07 | 0.23 | 0.11 | TRUE |
| mu | sv | SV_correct_valence4 | -0.21 | -0.30 | -0.12 | -0.22 | TRUE |
| mu | sv | SV_correct_valence6 | -0.22 | -0.30 | -0.15 | -0.22 | TRUE |
| mu | sv | SV_correct_valence7 | 0.09 | 0.01 | 0.18 | 0.11 | TRUE |
| mu | sv | SV_correct_valence8 | 0.38 | 0.30 | 0.46 | 0.36 | TRUE |
| mu | B | B_emotional | 0.41 | 0.32 | 0.49 | 0.41 | TRUE |
| mu | B | B_neutral | 0.55 | 0.47 | 0.63 | 0.53 | TRUE |
| mu | t0 | t0 | -1.19 | -1.25 | -1.12 | -1.20 | TRUE |
| sigma | v | drift_correct_valence2 | 0.28 | 0.17 | 0.39 | 0.25 | TRUE |
| sigma | v | drift_correct_valence3 | 0.32 | 0.21 | 0.44 | 0.25 | TRUE |
| sigma | v | drift_correct_valence4 | 0.38 | 0.28 | 0.49 | 0.25 | FALSE |
| sigma | v | drift_correct_valence6 | 0.27 | 0.18 | 0.36 | 0.25 | TRUE |
| sigma | v | drift_correct_valence7 | 0.25 | 0.15 | 0.33 | 0.25 | TRUE |
| sigma | v | drift_correct_valence8 | 0.25 | 0.14 | 0.34 | 0.25 | TRUE |
| sigma | v | drift_incorrect_positive | 0.22 | 0.14 | 0.32 | 0.25 | TRUE |
| sigma | v | drift_incorrect_negative | 0.22 | 0.14 | 0.30 | 0.25 | TRUE |
| sigma | sv | SV_correct_valence2 | 0.18 | 0.11 | 0.25 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence3 | 0.18 | 0.12 | 0.25 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence4 | 0.21 | 0.14 | 0.29 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence6 | 0.17 | 0.11 | 0.23 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence7 | 0.22 | 0.15 | 0.29 | 0.15 | FALSE |
| sigma | sv | SV_correct_valence8 | 0.15 | 0.10 | 0.22 | 0.15 | TRUE |
| sigma | B | B_emotional | 0.22 | 0.17 | 0.29 | 0.20 | TRUE |
| sigma | B | B_neutral | 0.22 | 0.17 | 0.29 | 0.20 | TRUE |
| sigma | t0 | t0 | 0.14 | 0.10 | 0.19 | 0.15 | TRUE |

### Trade-offs: parameter pairs whose recovery errors correlate with |r| >= 0.5 (15 of 136 pairs)

| parameter_1 | parameter_2 | r |
|---|---|---|
| B_emotional | B_neutral | 0.79 |
| B_emotional | t0 | -0.75 |
| drift_correct_valence6 | B_emotional | 0.72 |
| B_neutral | t0 | -0.71 |
| drift_incorrect_negative | B_emotional | 0.65 |
| drift_incorrect_positive | B_neutral | 0.65 |
| drift_correct_valence6 | B_neutral | 0.58 |
| drift_correct_valence6 | drift_correct_valence7 | 0.58 |
| drift_correct_valence3 | B_neutral | 0.56 |
| SV_correct_valence7 | SV_correct_valence8 | 0.54 |
| drift_correct_valence6 | t0 | -0.52 |
| drift_correct_valence4 | B_neutral | 0.52 |
| drift_correct_valence7 | B_emotional | 0.51 |
| SV_correct_valence2 | SV_correct_valence3 | 0.50 |
| drift_correct_valence6 | drift_incorrect_negative | 0.50 |

### Figures

![02_true_parameters_dots_N030.png](02_true_parameters_dots_N030.png)

*Figure 0.* True participant values (dots) with the population density (line), N = 30.

![07_population_location_N030.png](07_population_location_N030.png)

*Figure 1.* Posterior density of each population location parameter (mu) for N = 30 simulated participants. The point and bar mark the posterior median and the 90% highest-density interval; the blue dotted line marks the generating population value and the red line the mean of the simulated participants' true values. Each x axis spans the whole range of the participants' true values.

![08_population_scale_N030.png](08_population_scale_N030.png)

*Figure 2.* Posterior density of each population scale parameter (sigma) for N = 30 simulated participants. The point and bar mark the posterior median and the 90% highest-density interval; the blue dotted line marks the generating population value and the red line the SD of the simulated participants' true values. Each x axis starts at 0.

![09_individual_recovery_N030.png](09_individual_recovery_N030.png)

*Figure 3.* True versus recovered parameter values for N = 30 simulated participants, one panel per parameter. Each point is one participant (recovered = posterior median); the solid line is the OLS fit, the dashed line is the identity, and r is Pearson's correlation.

![10_trace_N030.png](10_trace_N030.png)

*Figure 4.* Trace of every population mean (mu) per chain, sampling stage; dashed line = true value.

![10_correlation_N030.png](10_correlation_N030.png)

*Figure 5.* Posterior correlation of the population means (mu).

