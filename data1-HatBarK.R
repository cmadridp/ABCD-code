


######
###### Generating function 
######
simulate_DMMSBM_core <- function(
    n = 300, L = 1000, m = 4, Tn = 1500,
    K_vec = c(4, 5, 6, 4),   # local communities per component
    cps   = c(500, 1000),
    C_sets = list(c(1, 3), c(2, 4)),
    base_p = 0.05,
    assort_boost = 0.10,
    dense_delta = 0.1, #previus 0.2
    sparse_delta = 0.08,
    sparse_frac = 0.3,
    layer_mix = NULL,        # default: equal
    seed = 1L
) {
  stopifnot(length(K_vec) == m)
  if (is.null(layer_mix)) layer_mix <- rep(1 / m, m)
  stopifnot(abs(sum(layer_mix) - 1) < 1e-12)
  
  set.seed(seed)
  
  ## -------------------------------------------------------
  ## STEP 1: Layer labels w_ell  (MMSBM/D-MMSBM)
  ## -------------------------------------------------------
  comp_sizes <- as.integer(round(L * layer_mix))
  while (sum(comp_sizes) < L)
    comp_sizes[which.max(layer_mix - comp_sizes / L)] <-
    comp_sizes[which.max(layer_mix - comp_sizes / L)] + 1L
  while (sum(comp_sizes) > L)
    comp_sizes[which.max(comp_sizes)] <-
    comp_sizes[which.max(comp_sizes)] - 1L
  
  # w_labels[l] in {1,...,m}
  w_labels <- sample(rep(seq_len(m), times = comp_sizes))  # length L
  
  ## -------------------------------------------------------
  ## STEP 2: Node-community memberships Z_(j)
  ##         (sampled uniformly & independently per component)
  ## -------------------------------------------------------
  Z_list <- vector("list", m)
  for (j in seq_len(m)) {
    Kj <- K_vec[j]
    # For component j, each node chooses a community in {1,...,Kj} uniformly
    comm_j <- sample.int(Kj, n, replace = TRUE)
    Zj <- matrix(0L, nrow = n, ncol = Kj)
    Zj[cbind(seq_len(n), comm_j)] <- 1L
    Z_list[[j]] <- Zj
  }
  
  # Concatenate Z_(j) to form \tilde{Z} (n x Ktilde)
  tildeZ  <- do.call(cbind, Z_list)
  Ktilde  <- sum(K_vec)
  
  ## -------------------------------------------------------
  ## STEP 2b: Derive global communities from \tilde{Z}
  ##          (distinct row patterns u^(a), a = 1,...,Kbar)
  ## -------------------------------------------------------
  # Distinct row patterns of \tilde{Z}
  patterns <- unique(tildeZ, MARGIN = 1)
  Kbar     <- nrow(patterns)
  
  # Map each node i to a global community label g_true[i] in {1,...,Kbar}
  row_key       <- apply(tildeZ, 1, paste0, collapse = "")
  pattern_key   <- apply(patterns, 1, paste0, collapse = "")
  g_true        <- match(row_key, pattern_key)  # length n, values in {1,...,Kbar}
  stopifnot(all(!is.na(g_true)))
  
  ## -------------------------------------------------------
  ## STEP 2c: Build codebook and M_list from patterns
  ##          codebook[a, j] = local label in component j for global group a
  ## -------------------------------------------------------
  codebook <- matrix(NA_integer_, nrow = Kbar, ncol = m)
  col_start <- c(1, 1 + cumsum(K_vec)[-m])   # starting columns of each component in tildeZ
  col_end   <- cumsum(K_vec)
  
  for (a in seq_len(Kbar)) {
    u_a <- patterns[a, ]   # 1 x Ktilde
    for (j in seq_len(m)) {
      idx_start <- col_start[j]
      idx_end   <- col_end[j]
      block     <- u_a[idx_start:idx_end]  # length K_j, one-hot
      lab_j     <- which(block == 1L)
      # Sanity: each block should have exactly one 1
      if (length(lab_j) != 1L) {
        stop("Non one-hot pattern detected in tildeZ block.")
      }
      codebook[a, j] <- lab_j
    }
  }
  
  # M_list: mapping from GLOBAL groups -> local memberships in each component
  M_list <- vector("list", m)
  for (j in seq_len(m)) {
    Kj <- K_vec[j]
    Mj <- matrix(0L, nrow = Kbar, ncol = Kj)
    Mj[cbind(seq_len(Kbar), codebook[, j])] <- 1L
    M_list[[j]] <- Mj
  }
  
  ## -------------------------------------------------------
  ## STEP 3: Change-point segmentation and B_(j)(t)
  ##         (as in Model 1: piecewise-constant in segments)
  ## -------------------------------------------------------
  seg_ids <- cut(seq_len(Tn), breaks = c(0, cps, Tn), labels = FALSE)
  nseg    <- max(seg_ids)
  seg_len <- as.integer(table(factor(seg_ids, levels = 1:nseg)))
  
  make_B0 <- function(Kj) {
    B <- matrix(base_p, Kj, Kj)
    diag(B) <- pmin(base_p + assort_boost, 0.99)
    B
  }
  B0_list <- lapply(K_vec, make_B0)
  
  B_list <- vector("list", nseg)
  for (s in seq_len(nseg)) {
    B_list[[s]] <- vector("list", m)
    for (j in seq_len(m)) {
      B <- B0_list[[j]]
      if (s > 1 && (j %in% C_sets[[s - 1]])) {
        Kj <- K_vec[j]
        # Dense background perturbation
        B  <- pmin(pmax(B + dense_delta * (matrix(1, Kj, Kj) - diag(Kj)) / Kj, 0), 0.99)
        # Sparse extra bumps
        nnz <- max(1L, round(sparse_frac * Kj * Kj))
        idx <- arrayInd(sample(Kj * Kj, nnz), c(Kj, Kj))
        for (r in seq_len(nrow(idx))) {
          B[idx[r, 1], idx[r, 2]] <- pmin(B[idx[r, 1], idx[r, 2]] + sparse_delta, 0.99)
        }
        diag(B) <- pmin(diag(B), 0.99)
      }
      B_list[[s]][[j]] <- B
    }
  }
  
  ## -------------------------------------------------------
  ## STEP 4: Probability matrices per segment/component
  ##         P_(j)^{(s)} = Z_(j) B_(j)^{(s)} Z_(j)^T
  ## -------------------------------------------------------
  P_by_seg <- vector("list", nseg)
  for (s in seq_len(nseg)) {
    P_by_seg[[s]] <- vector("list", m)
    for (j in seq_len(m)) {
      Zj <- Z_list[[j]]
      B  <- B_list[[s]][[j]]
      P  <- Zj %*% B %*% t(Zj)
      diag(P) <- 0
      P_by_seg[[s]][[j]] <- P
    }
  }
  
  ## -------------------------------------------------------
  ## RETURN: truth object, including derived Kbar and globals
  ## -------------------------------------------------------
  list(
    truth = list(
      n = n, L = L, m = m, T = Tn,
      K_vec = K_vec,
      Ktilde = Ktilde,
      Kbar   = Kbar,       # derived number of global communities
      # global structure (derived, not prespecified)
      patterns = patterns, # distinct rows of tildeZ (u^(a))
      codebook = codebook, # Kbar x m, local label per component
      g_true   = g_true,   # length n, global label of each node
      M_list   = M_list,   # mapping from global -> local communities
      Z_list   = Z_list,   # {Z_(j)}
      tildeZ   = tildeZ,   # concatenated memberships
      # dynamics
      cps     = cps,
      seg_ids = seg_ids,
      seg_len = seg_len,
      C_sets  = C_sets,
      B_segments = B_list,
      # layers
      w_labels  = w_labels,  # {w_ell}
      layer_mix = layer_mix,
      # probabilities
      P_by_seg = P_by_seg    # P_(j)^{(s)}; tensor via (seg_ids, w_labels)
    )
  )
}



####################################################################################
####################################################################################
####################################################################################
####################################################################################
######
###### Generating data using the generating function
######
##Scenario 1
sim <- simulate_DMMSBM_core(
  n   = 250,
  L   = 1500,
  m   = 4,
  Tn  = 200,
  K_vec = c(5, 5, 5, 5),
  cps   = c(50, 150),
  C_sets = list(c(1, 3), c(2, 4)),
  seed = 1L
)
truth <- sim$truth




.sample_from_P_no_selfloops <- function(P) {
  n <- nrow(P)
  M <- matrix(0L, n, n)
  ut <- which(upper.tri(P), arr.ind = TRUE)
  M[ut] <- rbinom(nrow(ut), 1, P[ut])
  M <- M + t(M)
  diag(M) <- 0L
  M
}




make_dmmsbm_sampler_deterministic <- function(truth,
                                              rep       = 1L,
                                              base_seed = 1L) {
  Tn <- truth$T
  L  <- truth$L
  
  function(t, ell, binary = TRUE) {
    s <- truth$seg_ids[t]
    j <- truth$w_labels[ell]
    P <- truth$P_by_seg[[s]][[j]]
    if (!binary) return(P)
    
    index <- (t - 1L) * L + ell                 # unique for each (t, ell)
    seed  <- as.integer(base_seed + (rep +1L) * (Tn * L) + index)
    
    set.seed(seed)
    .sample_from_P_no_selfloops(P)
  }
}



####
#### Doing the repetitions
####


R=50

for (rep in 1:R) {
  
  
  
  sampler <- make_dmmsbm_sampler_deterministic(truth,  rep = rep)
  
  
  ## ---- (A) Attach one realized dataset via segment-level counts ----
  n        <- truth$n
  L        <- truth$L
  seg_len  <- truth$seg_len
  P_by_seg <- truth$P_by_seg
  c_labels <- truth$w_labels
  
  
  
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ###
  ### Step 1 (part 1): compute barA
  ###
  print("bar A will be computed")
  
  compute_barA_streaming <- function(truth, sampler,
                                     zero_diag = TRUE,
                                     verbose = TRUE) {
    n  <- truth$n
    L  <- truth$L
    Tn <- truth$T
    
    barA <- array(0, dim = c(n, n, L))
    
    for (ell in seq_len(L)) {
      if (verbose && (ell %% max(1L, floor(L/10))) == 0L) {
        message(sprintf("barA exact (sampler): layer %d / %d", ell, L))
      }
      
      S <- matrix(0, n, n)
      for (t in seq_len(Tn)) {
        A <- sampler(t, ell, binary = TRUE)
        S <- S + A
      }
      M <- S / Tn
      if (isTRUE(zero_diag)) diag(M) <- 0
      barA[,,ell] <- M
    }
    
    barA
  }
  
  t_barA <- system.time({
    barA <- compute_barA_streaming(truth, sampler)
  })
  time_barA <- unname(t_barA["elapsed"])
  
  print("bar A was computed")
  cat(sprintf("Time for barA computation: %.2f seconds (elapsed)\n", time_barA))
  
  
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ###
  ### Step 1 (last part): compute U-hats
  ###
  print("U hat will be computed")
  
  M1_from_barA <- function(barA) {
    n <- dim(barA)[1]; L <- dim(barA)[3]
    stopifnot(dim(barA)[2] == n)
    matrix(aperm(barA, c(1, 2, 3)), nrow = n, ncol = n * L)
  }
  
  M3_from_barA <- function(barA) {
    n <- dim(barA)[1]; L <- dim(barA)[3]
    stopifnot(dim(barA)[2] == n)
    M3 <- matrix(0, nrow = L, ncol = n * n)
    for (ell in seq_len(L)) {
      M3[ell, ] <- as.vector(t(barA[, , ell]))
    }
    M3
  }
  
  HPCA_exact <- function(Sigma, r) {
    stopifnot(is.matrix(Sigma), r >= 1L, r <= nrow(Sigma), nrow(Sigma) == ncol(Sigma))
    
    S_hat <- Sigma
    diag(S_hat) <- 0
    
    svals <- svd(Sigma, nu = 0, nv = 0)$d
    sigma_min <- min(svals)
    n <- nrow(Sigma)
    if (!is.finite(sigma_min) || sigma_min <= 0) stop("H-PCA undefined: sigma_min(Sigma) <= 0.")
    T_real <- 5 * log(sigma_min / n)
    T <- as.integer(floor(T_real))
    
    if (T > 0L) {
      for (t in 0:(T - 1L)) {
        sv <- svd(S_hat)
        U_r <- sv$u[, seq_len(r), drop = FALSE]
        V_r <- sv$v[, seq_len(r), drop = FALSE]
        D_r <- sv$d[seq_len(r)]
        S_tilde <- U_r %*% (D_r * t(V_r))
        diag(S_hat) <- diag(S_tilde)
      }
    }
    
    sv_final <- svd(S_hat)
    sv_final$u[, seq_len(r), drop = FALSE]
  }
  
  ## NOTE:
  ## If barK is unknown, we cannot set r = barK here.
  ## Use an upper bound for r; a natural one in your simulation is Ktilde = sum(K_j).
  r_upper <- min(truth$n, sum(truth$K_vec))   # known in your simulations
  m_comp  <- truth$m
  
  t_Uhat <- system.time({
    M1 <- M1_from_barA(barA)
    GZ <- M1 %*% t(M1)
    
    M3 <- M3_from_barA(barA)
    GW <- M3 %*% t(M3)
    
    UZ_hat <- HPCA_exact(GZ, r = r_upper)     # uses upper bound rank
    UW_hat <- HPCA_exact(GW, r = m_comp)      # m is known
  })
  time_Uhat <- unname(t_Uhat["elapsed"])
  
  print("U hat was computed")
  cat(sprintf("Time (U-hat step): %.3f seconds\n", time_Uhat))
  
  
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ###
  ### STEP 2: layer labels (needs only UW_hat and m)
  ###
  print("Layer labels (L_hat) will be computed")
  
  t_Lhat <- system.time({
    set.seed(1)
    km_W <- kmeans(UW_hat, centers = m_comp, nstart = 20)
    
    w_hat <- km_W$cluster
    L_hat <- split(seq_len(nrow(UW_hat)), w_hat)
  })
  time_Lhat <- unname(t_Lhat["elapsed"])
  
  print("L_hat was computed")
  cat(sprintf("Time (L-hat step): %.3f seconds\n", time_Lhat))
  
  
  ####################################################################################
  ### STEP 3 (NEW): estimate local memberships (known K_j), then estimate Kbar_hat and C_hat
  ####################################################################################
  print("Local memberships + Kbar_hat will be computed")
  
  top_left_singular <- function(A, K) {
    sv <- svd(A, nu = K, nv = 0)
    sv$u
  }
  
  K_vec  <- truth$K_vec
  m_comp <- length(K_vec)
  n      <- truth$n
  
  t_Kbarhat <- system.time({
    
    Zhat_local_labels <- matrix(NA_integer_, nrow = n, ncol = m_comp)
    
    set.seed(1)
    for (j in seq_len(m_comp)) {
      Lset <- L_hat[[j]]
      if (length(Lset) == 0L) stop(sprintf("Empty L_hat[[%d]]; cannot estimate component %d.", j, j))
      
      Ahat_j <- apply(barA[, , Lset, drop = FALSE], c(1, 2), mean)
      diag(Ahat_j) <- 0
      
      Kj <- K_vec[j]
      Uj <- top_left_singular(Ahat_j, Kj)
      
      km_j <- kmeans(Uj, centers = Kj, nstart = 20)
      Zhat_local_labels[, j] <- km_j$cluster
    }
    
    # global patterns
    pattern_key <- apply(Zhat_local_labels, 1, paste, collapse = "-")
    uniq_keys   <- unique(pattern_key)
    Kbar_hat    <- length(uniq_keys)
    g_hat       <- match(pattern_key, uniq_keys)
    C_hat       <- split(seq_len(n), g_hat)
    
  })
  time_Kbarhat <- unname(t_Kbarhat["elapsed"])
  
  print("Local memberships + Kbar_hat were computed")
  cat(sprintf("Time (local + Kbar_hat step): %.3f seconds\n", time_Kbarhat))
  
  # IMPORTANT: ensure these objects exist outside
  # (recompute once outside to guarantee scope)
  pattern_key <- apply(Zhat_local_labels, 1, paste, collapse = "-")
  uniq_keys   <- unique(pattern_key)
  Kbar_hat    <- length(uniq_keys)
  g_hat       <- match(pattern_key, uniq_keys)
  C_hat       <- split(seq_len(n), g_hat)
  
  cat(sprintf("Estimated Kbar_hat = %d\n", Kbar_hat))
  
  
  
  ####################################################################################
  # --------- CUMULATIVE TIMING SO FAR ----------
  ####################################################################################
  time_total_so_far <- time_barA + time_Uhat + time_Lhat + time_Kbarhat
  cat(sprintf("TOTAL time so far: %.3f seconds\n\n", time_total_so_far))
  
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ### At this point you have:
  ###   - barA
  ###   - UW_hat, UZ_hat (with r_upper)
  ###   - L_hat (estimated)
  ###   - C_hat (estimated, via patterns)
  ###   - Kbar_hat (estimated)
  ###
  ### Then you can call make_reduced_series(truth$T, C_hat, L_hat, ...)
  ####################################################################################
  
  
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####
  ### Step 1 for change point localization  (community- and component-wise averaging)
  ###
  
  ## --- 0) You already have: truth, sampler, C_hat, L_hat from Steps 0–2 ---
  
  make_reduced_series <- function(Tn, C_hat, L_hat, sampler, truth, verbose = TRUE) {
    n    <- truth$n
    Kbar <- length(C_hat)
    m    <- length(L_hat)
    
    # node -> community label g[i] in {1,...,Kbar}
    g <- integer(n)
    for (a in seq_len(Kbar)) g[C_hat[[a]]] <- a
    stopifnot(all(g >= 1L))
    
    # upper-tri indices (i<j)
    ut_mat <- which(upper.tri(matrix(0, n, n)), arr.ind = TRUE)
    i <- ut_mat[, 1]
    j <- ut_mat[, 2]
    
    a <- g[i]; b <- g[j]
    a0 <- pmin(a, b); b0 <- pmax(a, b)
    
    # pair_id aligns with byrow=TRUE: id = (a0-1)*Kbar + b0 corresponds to entry (a0,b0)
    pair_id <- (a0 - 1L) * Kbar + b0
    nbins <- Kbar * Kbar
    
    # denominators |C_a||C_b|
    sizes <- lengths(C_hat)
    denom <- outer(sizes, sizes, "*")
    
    Abar_reduced <- array(0, dim = c(Kbar, Kbar, m, Tn))
    
    for (t in seq_len(Tn)) {
      if (verbose && (t %% max(1L, floor(Tn / 10))) == 0L)
        message(sprintf("reduced: t %d / %d", t, Tn))
      
      for (jcomp in seq_len(m)) {
        Lset <- L_hat[[jcomp]]
        if (length(Lset) == 0L) next
        
        block_counts <- numeric(nbins)
        
        for (ell in Lset) {
          A <- sampler(t, ell, binary = TRUE)   # n x n (realized)
          
          ut_vec <- A[upper.tri(A)]             # vector of 0/1 edges
          if (any(ut_vec == 1L)) {
            block_counts <- block_counts + tabulate(pair_id[ut_vec == 1L], nbins = nbins)
          }
        }
        
        # average over layers in component j
        block_counts <- block_counts / length(Lset)
        
        # put into Kbar x Kbar
        B <- matrix(block_counts, nrow = Kbar, ncol = Kbar, byrow = TRUE)
        
        # symmetrize (since we only counted upper tri)
        B <- B + t(B) - diag(diag(B))
        
        # average over node pairs in communities (a,b)
        Abar_reduced[, , jcomp, t] <- B / denom
      }
    }
    
    Abar_reduced
  }
  
  ####################################################################################
  # -------------------- TIMING: reduced series computation --------------------------
  ####################################################################################
  
  print("bar A reduced will be computed")
  
  t_reduced <- system.time({
    Abar_reduced <- make_reduced_series(truth$T, C_hat, L_hat, sampler, truth)
  })
  time_reduced <- unname(t_reduced["elapsed"])
  
  print("bar A reduced was computed")
  cat(sprintf("Time (reduced-series step): %.3f seconds\n", time_reduced))
  
  ####################################################################################
  # -------------------- CUMULATIVE TIMING SO FAR -----------------------------------
  ####################################################################################
  
  #time_barA <- if (exists("time_barA")) time_barA else 0
  #time_Uhat <- if (exists("time_Uhat")) time_Uhat else 0
  #time_Lhat <- if (exists("time_Lhat")) time_Lhat else 0
  
  time_total_so_far <- time_total_so_far + time_reduced
  
  #cat(sprintf("\nTime (barA step):           %.3f seconds\n", time_barA))
  #cat(sprintf("Time (U-hat step):          %.3f seconds\n", time_Uhat))
  #cat(sprintf("Time (L-hat step):          %.3f seconds\n", time_Lhat))
  #cat(sprintf("Time (reduced-series step): %.3f seconds\n", time_reduced))
  #cat(sprintf("TOTAL time so far:          %.3f seconds\n\n", time_total_so_far))
  
  
  
  ###
  ### End Step 1 for change point localization
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  
  
  
  fmt_time <- function(sec) {
    m <- floor(sec / 60)
    s <- sec %% 60
    sprintf("%dm %.1fs", m, s)
  }
  cat(sprintf("Time (barA step):           %s\n", fmt_time(time_barA)))
  cat(sprintf("Time (U-hat step):          %s\n", fmt_time(time_Uhat)))
  cat(sprintf("Time (L-hat step):          %s\n", fmt_time(time_Lhat)))
  cat(sprintf("Time (reduced-series step): %s\n", fmt_time(time_reduced)))
  cat(sprintf("TOTAL time so far:          %s\n\n", fmt_time(time_total_so_far)))
  
  
  
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####################################################################################
  ####
  ### Step 2 for change point localization
  ###
  ## --- 2) Feed into your CUSUM/SBS code exactly as you wrote ---
  A.tensor  <- aperm(Abar_reduced, c(4, 1, 2, 3))  # [T, Kbar, Kbar, m]
  num_time  <- dim(A.tensor)[1]
  num_node  <- dim(A.tensor)[2]
  num_layer <- dim(A.tensor)[4]
  hat.rank  <- c(num_node, num_node, num_layer)
  
  # ... intervals, cusum_on_intervals_parallel, seeded_binary_seg, refinement ...
  library(rTensor)
  source("SBS.R")
  source("CUSUM.R") # source("utility.R")
  #source("competitor.R")
  
  
  threshold_ratio <- c(0.4)
  
  threshold_list  <- rev(threshold_ratio * num_node * sqrt(num_layer) * (log(num_time/2))^(3/2))
  
  intervals <- construct_intervals(num_time, sqrt(1/2), 4)
  
  gains_inner <- cusum_on_intervals_parallel(
    CUSUM_step1_opt_fast, A.tensor, verbose = TRUE,
    intervals = intervals, obj.B = A.tensor
  )
  
  results_inner <- seeded_binary_seg(
    CUSUM_step1_opt_fast, A.tensor, num_time,
    CUSUM_res = gains_inner, verbose = FALSE,
    threshold = threshold_list, method = "Greedy", obj.B = A.tensor
  )
  
  inner_stage1 <- list(); inner_stage2 <- list()
  for (i in seq_along(results_inner)[-1]) {
    CPs_raw <- sort(results_inner[[i]]$results[, 1])
    inner_stage1[[i - 1]] <- list(
      method     = "InnerProduct_Stage1",
      threshold  = results_inner[[i]]$threshold,
      thres_ratio= rev(threshold_ratio)[i - 1],
      detected_CP= 1 * CPs_raw
    )
    CPs_refined <- refinement1_parallel(CPs_raw, A.tensor, A.tensor, hat.rank)
    inner_stage2[[i - 1]] <- list(
      method     = "InnerProduct_Stage2",
      threshold  = results_inner[[i]]$threshold,
      thres_ratio= rev(threshold_ratio)[i - 1],
      detected_CP= 1 * CPs_refined
    )
  }
  cat("\n===== Replication", rep, "=====\n")
  print(CPs_refined)
  
  
  ###
  ### End Step 2 for change point localization
  ####################################################################################
  ####################################################################################
  ####################################################################################
}





# Compute full CUSUM curve for ONE interval (matching cusum_on_intervals_parallel)
compute_full_cusum_interval <- function(interval_index,
                                        CUSUM_fun,
                                        obj,
                                        intervals,
                                        ...) {
  int_start <- intervals[interval_index, 1]
  int_end   <- intervals[interval_index, 2]
  
  # Same trimming as in cusum_on_intervals_parallel
  epsilon <- ceiling((int_end - int_start) / 64)
  s <- int_start + epsilon
  e <- int_end   - epsilon
  
  if ((e - s) <= 1) {
    stop(sprintf("Interval %d too short after trimming: s = %d, e = %d",
                 interval_index, s, e))
  }
  
  t_candidates <- (s + 1):(e - 1)
  
  # Full CUSUM for all candidate t
  t_stats <- sapply(t_candidates, function(t) {
    CUSUM_fun(obj, s, e, t, ..., verbose = FALSE)
  })
  
  data.frame(
    interval = interval_index,
    s = s,
    e = e,
    t = t_candidates,
    cusum = t_stats
  )
}




# Choose which interval you want to inspect
interval_index <- 7

# Compute full CUSUM curve for that interval
df_int <- compute_full_cusum_interval(
  interval_index = interval_index,
  CUSUM_fun      = CUSUM_step1_opt_fast,
  obj            = A.tensor,
  intervals      = intervals,
  obj.B          = A.tensor  # matches your original call
)

# Find argmax in this interval
imax <- which.max(df_int$cusum)
t_hat <- df_int$t[imax]
g_hat <- df_int$cusum[imax]

# Basic plot
plot(
  df_int$t, df_int$cusum, type = "l",
  xlab = "t (within interval)",
  ylab = "CUSUM(s, e, t)",
  main = sprintf("CUSUM in interval %d  [raw: %d–%d, trimmed: %d–%d]",
                 interval_index,
                 intervals[interval_index, 1], intervals[interval_index, 2],
                 df_int$s[1], df_int$e[1])
)

# Mark argmax within this interval
points(t_hat, g_hat, pch = 19, col = "blue")
abline(v = t_hat, col = "blue", lty = 3)

# Optionally add true change points
if (exists("truth") && !is.null(truth$cps)) {
  abline(v = truth$cps, col = "red", lty = 2)
  legend(
    "topright",
    legend = c("CUSUM", "Argmax in interval", "True change points"),
    col    = c("black", "blue", "red"),
    lty    = c(1, 3, 2),
    pch    = c(NA, 19, NA),
    bty    = "n"
  )
}



