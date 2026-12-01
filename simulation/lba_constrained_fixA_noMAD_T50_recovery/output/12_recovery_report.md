# Parameter recovery: lba_constrained_fixA (EMC2 LBA)

## Design

Data were generated from lba_cellmeans (agents constrained to the fitted model: self-recovery) and fitted with lba_constrained_fixA. N = 30 participants, 1 session(s); trials per valence group 2: 50, 3: 50, 4: 50, 6: 50, 7: 50, 8: 50 (300 per participant).

| Quantity | Value |
|---|---|
| Tracking drift rate v, intensity 1-3 | 1.5, 2.1, 2.7 |
| Non-tracking drift rate v | 0.8 |
| Non-tracking sv | 1 |
| Tracking sv at intensity 1 | 0.8 |
| Weber strength | 1 |
| Threshold distance B (emotional, neutral) | 1.5, 1.7 |
| Start-point A | 0.4 |
| Non-decision time t0 | 0.3 |
| Between-participant SD (estimation scale) | v = 0.25; sv = 0.15; B = 0.2; A = 0.25; t0 = 0.15 |
| Within-family correlation (v, sv, B) | 0.3 |

Estimation: EMC2 3.5.0, 4 chains, blocked covariance by parameter family. Burn-in at least 1500 iterations; sampling at least 1500 iterations, extended in steps of 100 until R-hat < 1.1 and ESS > 150 for mu and alpha, up to 1800 iterations per stage (all per chain).

## Exclusions

| N | total | no_response | too_fast | kept |
|---|---|---|---|---|
| 30 | 9000 | 14 | 0 | 8986 |

## Convergence

| N | selection | rhat_max | ess_min |
|---|---|---|---|
| 30 | mu | 1.01 | 618.40 |
| 30 | alpha | 1.01 | 1637.20 |

## N = 30

### Participant level, per parameter

r = Pearson correlation; bias = mean of recovered - true; slope = OLS slope of recovered on true;
shrinkage = recovered SD / true SD (estimation scale).

| family | parameter | r | bias_mean | ols_slope | median_posterior_sd | true_sd | recovered_sd | shrinkage_ratio |
|---|---|---|---|---|---|---|---|---|
| v | drift_correct_valence2 | 0.67 | -0.04 | 0.41 | 0.23 | 0.24 | 0.14 | 0.61 |
| v | drift_correct_valence3 | 0.58 | -0.05 | 0.38 | 0.20 | 0.27 | 0.18 | 0.66 |
| v | drift_correct_valence4 | 0.86 | 0.01 | 0.56 | 0.16 | 0.25 | 0.16 | 0.65 |
| v | drift_correct_valence6 | 0.85 | -0.02 | 0.82 | 0.19 | 0.28 | 0.27 | 0.97 |
| v | drift_correct_valence7 | 0.56 | 0.06 | 0.46 | 0.21 | 0.23 | 0.18 | 0.82 |
| v | drift_correct_valence8 | 0.49 | 0.08 | 0.24 | 0.23 | 0.28 | 0.14 | 0.49 |
| v | drift_incorrect_positive | 0.54 | -0.03 | 0.32 | 0.18 | 0.18 | 0.11 | 0.60 |
| v | drift_incorrect_negative | 0.38 | 0.07 | 0.18 | 0.16 | 0.17 | 0.08 | 0.47 |
| sv | SV_correct_valence2 | 0.55 | 0.00 | 0.45 | 0.14 | 0.13 | 0.10 | 0.81 |
| sv | SV_correct_valence3 | 0.76 | -0.03 | 0.73 | 0.14 | 0.14 | 0.14 | 0.96 |
| sv | SV_correct_valence4 | 0.62 | -0.02 | 0.24 | 0.12 | 0.13 | 0.05 | 0.39 |
| sv | SV_correct_valence6 | 0.74 | 0.05 | 0.49 | 0.14 | 0.15 | 0.10 | 0.65 |
| sv | SV_correct_valence7 | 0.68 | 0.01 | 0.49 | 0.14 | 0.18 | 0.13 | 0.72 |
| sv | SV_correct_valence8 | 0.49 | 0.04 | 0.53 | 0.14 | 0.12 | 0.13 | 1.08 |
| B | B_emotional | 0.90 | 0.00 | 0.92 | 0.09 | 0.17 | 0.18 | 1.01 |
| B | B_neutral | 0.91 | -0.04 | 0.90 | 0.09 | 0.18 | 0.18 | 1.00 |
| t0 | t0 | 0.80 | 0.02 | 0.68 | 0.10 | 0.13 | 0.11 | 0.85 |

### Participant level, by family

| family | n_parameters | median_r | mean_bias | median_ols_slope | median_posterior_sd | median_shrinkage_ratio |
|---|---|---|---|---|---|---|
| v | 8 | 0.57 | 0.01 | 0.40 | 0.20 | 0.63 |
| sv | 6 | 0.65 | 0.01 | 0.49 | 0.14 | 0.76 |
| B | 2 | 0.90 | -0.02 | 0.91 | 0.09 | 1.01 |
| t0 | 1 | 0.80 | 0.02 | 0.68 | 0.10 | 0.85 |

### Population level (90% HDI)

| type | family | parameter | median | hdi_lower | hdi_upper | true | covered |
|---|---|---|---|---|---|---|---|
| mu | v | drift_correct_valence2 | 2.67 | 2.54 | 2.82 | 2.70 | TRUE |
| mu | v | drift_correct_valence3 | 2.02 | 1.89 | 2.14 | 2.10 | TRUE |
| mu | v | drift_correct_valence4 | 1.50 | 1.40 | 1.60 | 1.50 | TRUE |
| mu | v | drift_correct_valence6 | 1.40 | 1.25 | 1.52 | 1.50 | TRUE |
| mu | v | drift_correct_valence7 | 2.13 | 2.00 | 2.25 | 2.10 | TRUE |
| mu | v | drift_correct_valence8 | 2.80 | 2.66 | 2.94 | 2.70 | TRUE |
| mu | v | drift_incorrect_positive | 0.76 | 0.64 | 0.88 | 0.80 | TRUE |
| mu | v | drift_incorrect_negative | 0.89 | 0.79 | 1.00 | 0.80 | TRUE |
| mu | sv | SV_correct_valence2 | 0.33 | 0.25 | 0.40 | 0.36 | TRUE |
| mu | sv | SV_correct_valence3 | 0.08 | -0.01 | 0.16 | 0.11 | TRUE |
| mu | sv | SV_correct_valence4 | -0.24 | -0.31 | -0.17 | -0.22 | TRUE |
| mu | sv | SV_correct_valence6 | -0.14 | -0.22 | -0.07 | -0.22 | TRUE |
| mu | sv | SV_correct_valence7 | 0.17 | 0.09 | 0.25 | 0.11 | TRUE |
| mu | sv | SV_correct_valence8 | 0.41 | 0.33 | 0.50 | 0.36 | TRUE |
| mu | B | B_emotional | 0.44 | 0.36 | 0.51 | 0.41 | TRUE |
| mu | B | B_neutral | 0.51 | 0.44 | 0.60 | 0.53 | TRUE |
| mu | t0 | t0 | -1.18 | -1.25 | -1.11 | -1.20 | TRUE |
| sigma | v | drift_correct_valence2 | 0.27 | 0.18 | 0.39 | 0.25 | TRUE |
| sigma | v | drift_correct_valence3 | 0.28 | 0.18 | 0.37 | 0.25 | TRUE |
| sigma | v | drift_correct_valence4 | 0.23 | 0.16 | 0.32 | 0.25 | TRUE |
| sigma | v | drift_correct_valence6 | 0.35 | 0.25 | 0.46 | 0.25 | FALSE |
| sigma | v | drift_correct_valence7 | 0.28 | 0.19 | 0.39 | 0.25 | TRUE |
| sigma | v | drift_correct_valence8 | 0.27 | 0.17 | 0.39 | 0.25 | TRUE |
| sigma | v | drift_incorrect_positive | 0.22 | 0.14 | 0.31 | 0.18 | TRUE |
| sigma | v | drift_incorrect_negative | 0.18 | 0.11 | 0.25 | 0.18 | TRUE |
| sigma | sv | SV_correct_valence2 | 0.18 | 0.11 | 0.24 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence3 | 0.21 | 0.14 | 0.28 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence4 | 0.13 | 0.07 | 0.18 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence6 | 0.17 | 0.11 | 0.24 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence7 | 0.20 | 0.14 | 0.28 | 0.15 | TRUE |
| sigma | sv | SV_correct_valence8 | 0.20 | 0.13 | 0.27 | 0.15 | TRUE |
| sigma | B | B_emotional | 0.20 | 0.15 | 0.26 | 0.20 | TRUE |
| sigma | B | B_neutral | 0.20 | 0.16 | 0.26 | 0.20 | TRUE |
| sigma | t0 | t0 | 0.15 | 0.11 | 0.21 | 0.15 | TRUE |

### Trade-offs: parameter pairs whose recovery errors correlate with |r| >= 0.5 (15 of 136 pairs)

| parameter_1 | parameter_2 | r |
|---|---|---|
| drift_incorrect_negative | B_emotional | 0.69 |
| B_emotional | B_neutral | 0.68 |
| B_emotional | t0 | -0.67 |
| drift_correct_valence4 | B_neutral | 0.66 |
| drift_correct_valence4 | drift_incorrect_negative | 0.63 |
| drift_correct_valence7 | B_emotional | 0.63 |
| drift_correct_valence3 | drift_incorrect_positive | 0.60 |
| drift_correct_valence8 | drift_incorrect_positive | 0.59 |
| B_neutral | t0 | -0.58 |
| drift_correct_valence8 | B_emotional | 0.58 |
| drift_correct_valence7 | drift_incorrect_negative | 0.58 |
| drift_incorrect_positive | drift_incorrect_negative | 0.57 |
| drift_correct_valence3 | B_neutral | 0.56 |
| drift_correct_valence7 | B_neutral | 0.55 |
| drift_correct_valence2 | drift_incorrect_positive | 0.54 |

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

