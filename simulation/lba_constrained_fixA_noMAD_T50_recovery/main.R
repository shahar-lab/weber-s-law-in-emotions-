rm(list = ls())

#### SETUP ####

library(EMC2)
library(here)
library(tidyverse)
library(posterior)
library(ggplot2)
library(ggdist)
library(patchwork)
library(tidybayes)
library(officer)
library(flextable)

# Directories (to clone this study, change fitted_model and folder_name only)
folder_name   <- "lba_constrained_fixA_noMAD_T50_recovery"
project_root  <- here()
code_dir      <- file.path(project_root, "simulation", folder_name, "code")
artifacts_dir <- file.path(project_root, "simulation", folder_name, "artifacts")
output_dir    <- file.path(project_root, "simulation", folder_name, "output")
models_dir    <- file.path(project_root, "models")

# Models. Self-recovery: the data are generated from the fitted model's own population.
# The generating model must provide population_<model>(), draw_participants_<model>() and generate_<model>().
generative_model <- "lba_constrained_fixA"
fitted_model     <- "lba_constrained_fixA"

# The EMC2 file (design, blocks, priors) is sourced before the generating file, for both models
for (model_name in unique(c(generative_model, fitted_model))) {
  source(file.path(models_dir, model_name, paste0(model_name, "_emc2.R")))
  source(file.path(models_dir, model_name, paste0(model_name, ".R")))
}

# Generic interface of the two models (every script uses these names, never a model name)
population_generative <- get(paste0("population_", generative_model))
draw_participants     <- get(paste0("draw_participants_", generative_model))
generate_data         <- get(paste0("generate_", generative_model))
design_fitted     <- get(paste0("design_", fitted_model))
prior_fitted      <- get(paste0("prior_", fitted_model))
par_groups_fitted <- get(paste0("par_groups_", fitted_model))
map_fitted        <- if (generative_model == fitted_model) identity else get(paste0("map_generator_to_", fitted_model))
prep_data_fitted  <- if (exists(paste0("prep_data_", fitted_model))) get(paste0("prep_data_", fitted_model)) else identity

# Figure layout shared by every plotting script
fig_width  <- 10   # inches
facet_ncol <- 4    # facet / panel columns

# File names: <stem>_N050.<ext>; artifacts are read back by every script, output files carry the script's NN
artifact_path <- function(stem, N, ext = "rds") file.path(artifacts_dir, sprintf("%s_N%03d.%s", stem, N, ext))
output_path   <- function(stem, N, ext) file.path(output_dir, sprintf("%s_N%03d.%s", stem, N, ext))

# Readable display names for the fitted model's parameters (figures and report tables only; EMC2 keeps its own names).
#   correct   = the accumulator that matches the image (emotional for valence 6, 7, 8; neutral for valence 2, 3, 4)
#   incorrect = the other accumulator, one drift per image direction (positive = valence 6, 7, 8; negative = 2, 3, 4)
#   B         = threshold distance above the start-point range (threshold b = A + B), per accumulator
par_labels <- c(
  setNames(paste0("drift_correct_valence", c(2, 3, 4, 6, 7, 8)), paste0("v_cellvt",  c(2, 3, 4, 6, 7, 8))),
  v_cellvnpos = "drift_incorrect_positive",
  v_cellvnneg = "drift_incorrect_negative",
  setNames(paste0("SV_correct_valence",    c(2, 3, 4, 6, 7, 8)), paste0("sv_cellvt", c(2, 3, 4, 6, 7, 8))),
  B_lRemotional = "B_emotional",
  B_lRneutral   = "B_neutral",
  t0            = "t0")
label_par <- function(x) unname(ifelse(x %in% names(par_labels), par_labels[as.character(x)], as.character(x)))

# Generating parameters (data frame, or one named vector) -> data frame of the fitted model's parameters
# (identity here, because the generating and fitted models are the same)
map_to_fitted <- function(params) {
  mapped <- map_fitted(params)
  as.data.frame(if (is.null(dim(mapped))) t(mapped) else mapped, check.names = FALSE)
}


#### GENERATING TRUE PARAMETERS ####
# No unit-interval transform in this model: v is on the real line; sv, B, t0 are drawn on the log scale.

n_subjects_set <- 30    # exploratory, sized for a run of about 3 hours; the seed depends on N, so these are new agents

# Population values on the natural scale; population_lba_constrained_fixA() (code/01) turns them into mu and the
# covariance on the estimation scale. Agents are drawn from that 17-parameter population directly.
gen <- list(
  v_track           = c(1.5, 2.1, 2.7),  # tracking accumulator, intensity 1..3
  v_other           = 0.8,               # non-tracking accumulator (npos and nneg)
  sv_other          = 1.0,               # non-tracking accumulator: fixed in the model (checked against the design)
  sv0_track         = 0.8,               # tracking sv at the lowest intensity
  weber_strength    = 1,                 # log sv_i = log sv0 + weber_strength * log(v_i / v_1)
  B_emo             = 1.5,               # threshold distance, emotional accumulator
  B_neu             = 1.7,               # threshold distance, neutral accumulator
  A                 = 0.4,               # fixed in the model (checked against the design)
  t0                = 0.30,
  sd                = c(v = 0.25, sv = 0.15, B = 0.20, t0 = 0.15),  # between-participant SD, estimation scale
  within_family_cor = 0.3                # v, sv and B families; no correlation across families
)

# Tracking accumulator: emotional for positive images (valence 6, 7, 8), neutral for negative (4, 3, 2)
pos_vg  <- c("6", "7", "8");  pos_acc <- "emotional"
neg_vg  <- c("4", "3", "2");  neg_acc <- "neutral"

# Seed per N (legacy formula, 'perception' scenario = index 1, replication 1).
base_seed       <- 20261106
scenario_index  <- 1
replicate_index <- 1

source(file.path(code_dir, "01_generate_true_parameters.R"))
source(file.path(code_dir, "02_plot_true_parameters.R"))


#### GENERATING DATA ####

n_trials   <- c("2" = 50, "3" = 50, "4" = 50, "6" = 50, "7" = 50, "8" = 50)   # per valence group (= per tracking cell)
n_sessions <- 1

# Basic trimming only: (a) rt missing or > max_rt, (b) rt < min_rt. No per-participant MAD cutoff in this study.
excl <- list(max_rt = 10, min_rt = 0.15)

source(file.path(code_dir, "03_generate_data.R"))


#### RECOVERING PARAMETERS ####

n_chains      <- 4        # one core per chain (cores_per_chain > 1 rebuilds a cluster every step on Windows)
compress_rt   <- FALSE
# EMC2 runs each stage in steps of step_size iterations. A stage ends when its criteria are met AND it has
# reached `iter`, or when it has used max_tries steps (counted from the start of the stage) AND reached `iter`.
# So each stage runs at least `iter` and at most max_tries * step_size iterations. All counts are per chain.
# Budget: about 3 hours in total (exploratory). Re-running main.R after a non-converged stop extends sampling.
step_size     <- 100
max_tries     <- 18       # at most 1800 iterations per stage
stop_criteria <- list(
  preburn = list(iter = 150),                                             # EMC2 default 50
  burn    = list(iter = 1500, max_gd = 1.1,                               # EMC2 default: no minimum, mean R-hat < 1.1
                 selection = c("mu", "alpha"), omit_mpsrf = TRUE),
  adapt   = list(min_unique = 600),                                       # EMC2 default
  sample  = list(iter = 1500, max_gd = 1.1, min_es = 150,                 # enough for posterior medians and HDIs
                 selection = c("mu", "alpha"), omit_mpsrf = TRUE))
allow_unconverged <- FALSE   # TRUE lets code/04 go on to the report even if the sample criteria are not met

# No fit reuse: new data (50 trials per valence group), so this study is fitted fresh
legacy_run_dir  <- NULL
legacy_fit_name <- "perception_N%03d_r01"

n_draws_pop        <- 2000   # thinned population draws kept
n_draws_sbj        <- 500    # thinned agent-level draws kept
hdi_width          <- 0.90
tradeoff_report_r  <- 0.5    # trade-off pairs with |r| >= this are reported

source(file.path(code_dir, "04_fit_model.R"))
source(file.path(code_dir, "05_extract_draws.R"))
source(file.path(code_dir, "06_summarise_recovery.R"))


#### VISUALIZATION AND OUTPUT ####

height_per_row_density <- 2.2  # Figures 1-2, per facet row
height_per_row_scatter <- 3    # Figure 3, per facet row

source(file.path(code_dir, "07_plot_population_location.R"))
source(file.path(code_dir, "08_plot_population_scale.R"))
source(file.path(code_dir, "09_plot_individual_recovery.R"))
source(file.path(code_dir, "10_plot_diagnostics.R"))
source(file.path(code_dir, "11_compile_recovery_pdf.R"))
source(file.path(code_dir, "12_write_recovery_docx.R"))
