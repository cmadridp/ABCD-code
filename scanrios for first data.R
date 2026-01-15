
##Scenario 1
sim <- simulate_DMMSBM_core_global(
  n = 300, L = 1000, m = 4, Tn = 200,
  K_vec = c(4,5,6,4), Kbar = 6,       # choose Kbar you want
  cps = c(50, 150),
  C_sets = list(c(1,3), c(2,4))
)
truth <- sim$truth

##Scenario 4
sim3 <- simulate_DMMSBM_core_global_exact(
  n     = 300,
  L     = 1500,
  m     = 4,
  Tn    = 300,
  K_vec = c(4, 5, 6, 4),
  Kbar  = 6,
  cps   = c(100, 200),          # two change points
  C_sets = list(
    c(2),                       # components changing after t = 100
    c(3)                        # components changing after t = 200
  ),
  base_p       = 0.05,          # same baseline as Scenario 1
  assort_boost = 0.10,
  dense_delta  = 0.02,          # same jump size as Scenario 1
  sparse_delta = 0.08,
  sparse_frac  = 0.20,
  layer_mix    = c(0.7, 0.1, 0.1, 0.1),  # layer-sparse change
  seed         = 3
)
truth3 <- sim3$truth


##Scenario 3
sim4 <- simulate_DMMSBM_core_global_exact(
  n     = 300,
  L     = 1000,
  m     = 4,
  Tn    = 200,
  K_vec = c(4, 5, 6, 4),
  Kbar  = 6,
  cps   = c(50, 150),              # same change points as Scenario 1
  C_sets = list(
    c(1, 3),                       # components changing after t = 50
    c(2, 4)                        # components changing after t = 150
  ),
  base_p       = 0.05,             # same baseline
  assort_boost = 0.10,
  dense_delta  = 0.002,            # <<< very small dense bump
  sparse_delta = 0.01,             # <<< very small sparse bump
  sparse_frac  = 0.02,             # <<< very few sparse entries
  seed   = 4
)
###

####Scenario 2
sim2 <- simulate_DMMSBM_core_global_exact(
  n     = 300,
  L     = 1500,
  m     = 4,
  Tn    = 300,
  K_vec = c(4,5,6,4),
  Kbar  = 6,
  cps   = c(40, 80, 160, 240, 280),          # 5 change points
  C_sets = list(                            # component sets
    c(1,4),   # after t=40
    c(2,3),   # after t=80
    c(1,2,3), # after t=160
    c(4),     # after t=240
    c(2,4)    # after t=280
  ),
  seed  = 123
)

truth <- sim$truth