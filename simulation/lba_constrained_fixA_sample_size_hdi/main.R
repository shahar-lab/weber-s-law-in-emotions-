rm(list = ls())

#### SETUP ####

library(EMC2)
library(here)
library(tidyverse)
library(ggdist)
library(parallel)
library(tools)

# Directories
folder_name   <- "lba_constrained_fixA_sample_size_hdi"
project_root  <- here()
code_dir      <- file.path(project_root, "simulation", folder_name, "code")
artifacts_dir <- file.path(project_root, "simulation", folder_name, "artifacts")
output_dir    <- file.path(project_root, "simulation", folder_name, "output")
models_dir    <- file.path(project_root, "models")

# Models. The data are generated from the fitted model's own population, once per condition.
generative_model <- "lba_constrained_fixA"
fitted_model     <- "lba_constrained_fixA"

for (model_name in unique(c(generative_model, fitted_model))) {
  source(file.path(models_dir, model_name, paste0(model_name, "_emc2.R")))
  source(file.path(models_dir, model_name, paste0(model_name, ".R")))
}
population_generative <- get(paste0("population_", generative_model))
draw_participants     <- get(paste0("draw_participants_", generative_model))
generate_data         <- get(paste0("generate_", generative_model))

# One simulated dataset (and one fit) per condition x sample size; files are named <stem>_<condition>_N<NNN>.rds
artifact_path <- function(stem, job_id, ext = "rds") file.path(artifacts_dir, sprintf("%s_%s.%s", stem, job_id, ext))


#### GENERATING TRUE PARAMETERS ####
# Between-subjects design: each condition is its own group of agents, drawn from the population below.
# The conditions differ only in Weber strength (how log sv of the correct accumulator grows with intensity):
#   perception 1 -> log-sv steps 0.34 (7-6, 3-4) and 0.25 (8-7, 2-3);  action 0 -> no steps.

weber_strength_by_condition <- c(perception = 1, action = 0)
n_subjects_set              <- c(50, 100, 150)   # per condition

jobs <- expand_grid(condition = names(weber_strength_by_condition), N = n_subjects_set) |>
  mutate(job_id = sprintf("%s_N%03d", condition, N))

# Population values on the natural scale (as in lba_constrained_fixA_noMAD_T50_recovery); weber_strength is set per condition
gen <- list(
  v_track           = c(1.5, 2.1, 2.7),  # correct (tracking) accumulator, intensity 1..3
  v_other           = 0.8,               # incorrect (non-tracking) accumulator (npos and nneg)
  sv_other          = 1.0,               # incorrect accumulator: fixed in the model
  sv0_track         = 0.8,               # correct-accumulator sv at the lowest intensity
  weber_strength    = NA,                # set per condition from weber_strength_by_condition
  B_emo             = 1.5,
  B_neu             = 1.7,
  A                 = 0.4,               # fixed in the model
  t0                = 0.30,
  sd                = c(v = 0.25, sv = 0.15, B = 0.20, t0 = 0.15),  # between-participant SD, estimation scale
  within_family_cor = 0.3
)

# Seed per job: base_seed + 1e6 * condition index + 1e3 * N + replicate
base_seed       <- 20261106
replicate_index <- 1

source(file.path(code_dir, "01_generate_true_parameters.R"))


#### GENERATING DATA ####

n_trials   <- c("2" = 22, "3" = 24, "4" = 23, "6" = 24, "7" = 23, "8" = 22)   # preregistered, 138 per participant
n_sessions <- 1

# Basic trimming only: (a) no response or rt > max_rt, (b) rt < min_rt. No MAD cutoff.
excl <- list(max_rt = 10, min_rt = 0.15)

source(file.path(code_dir, "02_generate_data.R"))


#### FITTING ####
# Same sampler settings as lba_constrained_fixA_noMAD_T50_recovery. All counts are per chain.
# A fit that misses the sample criteria within max_tries steps is kept and flagged as not converged.
# Finished fits are skipped on a rerun; an interrupted fit resumes from its autosave.

n_chains      <- 4
n_workers     <- 2        # fits run in parallel, each on n_chains cores (3 when no other long fit is running)
compress_rt   <- FALSE
step_size     <- 100
max_tries     <- 18       # at most 1800 iterations per stage
stop_criteria <- list(
  preburn = list(iter = 150),
  burn    = list(iter = 1500, max_gd = 1.1, selection = c("mu", "alpha"), omit_mpsrf = TRUE),
  adapt   = list(min_unique = 600),
  sample  = list(iter = 1500, max_gd = 1.1, min_es = 150, selection = c("mu", "alpha"), omit_mpsrf = TRUE))

source(file.path(code_dir, "03_fit_models.R"))


#### HDI WIDTH OF THE WEBER STEPS ####
# Weber steps of the correct accumulator on the population means (log sv), and their mean.
# Perception - action is the draw-wise difference of two independent posteriors at the same N.

weber_steps <- tribble(
  ~quantity,          ~higher,       ~lower,
  "Positive: 7 - 6",  "sv_cellvt7",  "sv_cellvt6",
  "Positive: 8 - 7",  "sv_cellvt8",  "sv_cellvt7",
  "Negative: 3 - 4",  "sv_cellvt3",  "sv_cellvt4",
  "Negative: 2 - 3",  "sv_cellvt2",  "sv_cellvt3")
mean_step_label <- "Mean of the four steps"
hdi_width_level <- 0.90

source(file.path(code_dir, "04_extract_weber_steps.R"))
source(file.path(code_dir, "05_summarise_hdi.R"))


#### VISUALIZATION AND OUTPUT ####

condition_labels <- c(perception = "Perception", action = "Action", difference = "Perception - Action")
condition_colors <- c("Perception" = "#0072B2", "Action" = "#E69F00", "Perception - Action" = "#009E73")

source(file.path(code_dir, "06_plot_hdi_width.R"))
source(file.path(code_dir, "07_plot_intervals.R"))
source(file.path(code_dir, "08_plot_posterior_densities.R"))
source(file.path(code_dir, "09_compile_pdf.R"))
