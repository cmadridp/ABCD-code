#construct_intervals: builds a multiscale collection of candidate intervals.

#cusum_on_intervals: computes CUSUM statistics across these intervals using a user-supplied CUSUM function.

#seeded_binary_seg: runs seeded binary segmentation to identify change points based on gain thresholding, with support for "Greedy" or "Narrowest" selection strategies.




construct_intervals <- function(T, alpha = sqrt(1/2), m = 4) {
  layers <- ceiling(log(T, 1/alpha))
  
  # Since we flatten at the end anyway, no need to store as a list
  intervals <- matrix(NA, nrow = 0, ncol = 2) 
  
  for (k in 1:layers) {
    # Slight variation in these calculations
    # Since I_1 is (1, T] not (0, T] (1 indexing in R)
    nk <- 2 * ceiling((1/alpha)^(k-1)) - 1
    lk <- (T) * alpha^(k - 1)
    sk <- ifelse(nk == 1, 0, ((T) - lk) / (nk - 1))
    
    # We can always end in this case
    if(ceiling(lk) < m) {break}
    
    for (i in 1:nk) {
      start <- floor((i - 1) * sk)
      end <- min(ceiling((i - 1) * sk + lk), T)
      
      # In case of lk < m, but ceiling(lk) = m
      # some intervals may still have length = m 
      if ((end - start) >= m) {
        intervals <- rbind(intervals, c(start, end))
      }
    }
    
  }
  # Eliminate any overlapping or duplicate intervals
  return(unique(intervals))
}



plot_intervals <- function(intervals) {
  # Prepare the plot area
  plot(1, type = "n", xlab = "Time", ylab = "Layer", 
       xlim = c(0, max(intervals[, 2])), 
       ylim = c(0, nrow(intervals)), yaxt = 'n', 
       main = "Interval Plot")
  
  # Set the initial y position
  y_pos <- 0
  height_increment <- 0.8  # Controls how much the y position increases for each interval
  
  # Iterate over each row of the intervals matrix (reversed order)
  for (i in nrow(intervals):1) {
    start <- intervals[i, 1]
    end <- intervals[i, 2]
    # Plot each interval as a horizontal line
    segments(x0 = start, x1 = end, y0 = y_pos, y1 = y_pos, col = "blue", lwd = 2)
    # Increase the y position for the next interval
    y_pos <- y_pos + height_increment
  }
}

cusum_on_intervals <- function(CUSUM, obj, intervals, verbose = TRUE, ...) {
  # Fit CUSUM statistic on intervals
  # Intervals should be a list, or a single vector (which is converted)
  
  # ... caries arguments for CUSUM(obj, s, e, t, ...) 
  # pass by name when calling
  # e.g. seeded_binary_segmentation(my_CUSUM, my_obj, 40, rank = hat.rank)
  
  if (is.vector(intervals)) {
    intervals <- matrix(intervals, nrow = 1)
  }
  
  results <- matrix(nrow = nrow(intervals), ncol = 4)
  colnames(results) = c("Candidates", "Gain", "Start", "End")
  
  for (i in 1:nrow(intervals)) {
    # Calculate candidate and maximal gain, keep s and e
    max_gain = 0
    candidate = NA
    
    epsilon <- ceiling((intervals[i, 2]-intervals[i, 1])/64)
    s = intervals[i, 1] + epsilon
    e = intervals[i, 2] - epsilon

    if ((e-s) > 1) {
      for (t in (s+1):(e-1)) {
        # Calculate candidate and maximal gain, keep s and e
        gain <- CUSUM(obj, s, e, t, verbose, ...)  # Pass additional arguments to CUSUM 
        if (gain > max_gain) {
          max_gain <- gain
          candidate <- t
        }
      }
      if (verbose) {
        print(paste0("candidate = ", candidate, ", max_gain = ", max_gain, ", s = ", s, ", e = ", e, ", interval = ", i, "."))
      }
    }
    
    results[i, ] <- c(candidate, max_gain, s, e)
  }
  
  return(results[!is.na(results[, 1]), , drop = FALSE])
  
}

cusum_on_intervals_opt <- function(CUSUM, obj, intervals, verbose = TRUE, ...) {
  if (is.vector(intervals)) {
    intervals <- matrix(intervals, nrow = 1)
  }
  
  results <- matrix(NA, nrow = nrow(intervals), ncol = 4)
  colnames(results) <- c("Candidates", "Gain", "Start", "End")
  
  for (i in seq_len(nrow(intervals))) {
    int_start <- intervals[i, 1]
    int_end   <- intervals[i, 2]
    epsilon   <- ceiling((int_end - int_start) / 64)
    s <- int_start + epsilon
    e <- int_end   - epsilon
    
    max_gain <- 0
    candidate <- NA
    
    if ((e - s) > 1) {
      for (t in seq.int(s + 1, e - 1)) {
        gain <- CUSUM(obj = obj, s = s, e = e, t = t, obj.B = obj, verbose = FALSE, ...)  # pass explicitly
        if (gain > max_gain) {
          max_gain <- gain
          candidate <- t
        }
      }
      if (verbose) {
        message("candidate = ", candidate,
                ", max_gain = ", round(max_gain, 4),
                ", s = ", s, ", e = ", e,
                ", interval = ", i, ".")
      }
    }
    
    results[i, ] <- c(candidate, max_gain, s, e)
  }
  
  return(results[!is.na(results[, 1]), , drop = FALSE])
}


cusum_on_intervals_parallel <- function(CUSUM, obj, intervals, verbose = TRUE, ..., ncores = 12) {
  if (is.vector(intervals)) {
    intervals <- matrix(intervals, nrow = 1)
  }
  
  # Function to compute for one interval
  process_one_interval <- function(i) {
    int_start <- intervals[i, 1]
    int_end   <- intervals[i, 2]
    epsilon   <- ceiling((int_end - int_start) / 64)
    s <- int_start + epsilon
    e <- int_end   - epsilon
    
    if ((e - s) <= 1) return(NULL)
    
    t_candidates <- (s + 1):(e - 1)
    t_stats <- sapply(t_candidates, function(t) {
      CUSUM(obj, s, e, t, ..., verbose = FALSE)
    })
    
    max_gain <- max(t_stats)
    candidate <- t_candidates[which.max(t_stats)]
    
    if (verbose) {
      message("Interval ", i, ": candidate = ", candidate, ", max_gain = ", round(max_gain, 4),
              ", s = ", s, ", e = ", e)
    }
    
    return(c(candidate, max_gain, s, e))
  }
  
  # Run in parallel over intervals
  results_list <- parallel::mclapply(seq_len(nrow(intervals)), process_one_interval,
                                     mc.cores = ncores)
  results_mat <- do.call(rbind, results_list)
  colnames(results_mat) <- c("Candidates", "Gain", "Start", "End")
  return(results_mat)
}




cusum_on_intervals_parallel_safe <- function(CUSUM, obj, intervals, verbose = TRUE, ..., ncores = 12) {
  if (is.vector(intervals)) intervals <- matrix(intervals, nrow = 1)
  
  # early exit if no intervals
  if (is.null(intervals) || nrow(intervals) == 0) {
    out0 <- matrix(numeric(0), nrow = 0, ncol = 4)
    colnames(out0) <- c("Candidates", "Gain", "Start", "End")
    return(out0)
  }
  
  process_one_interval <- function(i) {
    int_start <- intervals[i, 1]
    int_end   <- intervals[i, 2]
    epsilon   <- ceiling((int_end - int_start) / 64)
    s <- int_start + epsilon
    e <- int_end   - epsilon
    if ((e - s) <= 1) return(NULL)
    
    t_candidates <- (s + 1):(e - 1)
    t_stats <- sapply(t_candidates, function(t) CUSUM(obj, s, e, t, ..., verbose = FALSE))
    max_gain <- max(t_stats)
    candidate <- t_candidates[which.max(t_stats)]
    
    if (verbose) message("Interval ", i, ": candidate = ", candidate,
                         ", max_gain = ", round(max_gain, 4), ", s = ", s, ", e = ", e)
    c(candidate, max_gain, s, e)
  }
  
  # Run in parallel; on macOS you might prefer mc.cores = 1
  res_list <- parallel::mclapply(seq_len(nrow(intervals)), process_one_interval, mc.cores = ncores)
  
  # Drop NULLs
  res_list <- Filter(Negate(is.null), res_list)
  
  if (length(res_list) == 0) {
    out0 <- matrix(numeric(0), nrow = 0, ncol = 4)
    colnames(out0) <- c("Candidates", "Gain", "Start", "End")
    return(out0)
  }
  
  res_mat <- do.call(rbind, res_list)
  
  # If a single row came back as a vector, force matrix
  if (is.null(dim(res_mat))) res_mat <- matrix(res_mat, nrow = 1)
  
  colnames(res_mat) <- c("Candidates", "Gain", "Start", "End")
  res_mat
}


cusum_on_intervals_parallel1 <- function(CUSUM, obj, intervals, verbose = TRUE,
                                         ..., ncores = 12, show_topk = 0,
                                         keep_gains = FALSE) {
  if (is.vector(intervals)) intervals <- matrix(intervals, nrow = 1)
  nI <- nrow(intervals)
  
  if (verbose) {
    cat(sprintf("[CUSUM] %d intervals | cores=%d | start=%s\n",
                nI, ncores, format(Sys.time(), "%H:%M:%S")))
  }
  
  process_one_interval <- function(i) {
    t0 <- Sys.time()
    int_start <- intervals[i, 1]; int_end <- intervals[i, 2]
    epsilon <- ceiling((int_end - int_start) / 64)
    s <- int_start + epsilon; e <- int_end - epsilon
    if ((e - s) <= 1) {
      return(list(i=i, candidate=NA_integer_, max_gain=NA_real_,
                  s=s, e=e, epsilon=epsilon, n_cand=0L,
                  elapsed=as.numeric(difftime(Sys.time(), t0, units="secs")),
                  topk=NULL, gains=if (keep_gains) numeric(0) else NULL,
                  skipped=TRUE, n_na=0L))
    }
    t_candidates <- (s + 1):(e - 1)
    t_stats <- vapply(t_candidates, function(tt) {
      tryCatch(CUSUM(obj, s, e, tt, ..., verbose = FALSE), error = function(e) NA_real_)
    }, numeric(1))
    n_na <- sum(is.na(t_stats))
    if (all(is.na(t_stats))) {
      return(list(i=i, candidate=NA_integer_, max_gain=NA_real_,
                  s=s, e=e, epsilon=epsilon, n_cand=length(t_candidates),
                  elapsed=as.numeric(difftime(Sys.time(), t0, units="secs")),
                  topk=NULL, gains=if (keep_gains) t_stats else NULL,
                  skipped=FALSE, n_na=n_na))
    }
    which_ok <- which(!is.na(t_stats))
    max_idx  <- which_ok[which.max(t_stats[which_ok])]
    candidate <- t_candidates[max_idx]; max_gain <- t_stats[max_idx]
    
    topk <- NULL
    if (show_topk > 0) {
      ord <- order(t_stats, decreasing = TRUE, na.last = NA)
      k <- min(show_topk, length(ord))
      topk <- data.frame(t = t_candidates[ord[seq_len(k)]],
                         gain = t_stats[ord[seq_len(k)]])
    }
    
    list(i=i, candidate=candidate, max_gain=max_gain,
         s=s, e=e, epsilon=epsilon, n_cand=length(t_candidates),
         elapsed=as.numeric(difftime(Sys.time(), t0, units="secs")),
         topk=topk, gains=if (keep_gains) t_stats else NULL,
         skipped=FALSE, n_na=n_na)
  }
  
  # -------- choose backend with progress --------
  apply_fun <- NULL
  if (verbose && requireNamespace("pbmcapply", quietly = TRUE) &&
      .Platform$OS.type != "windows") {
    # Unix/macOS: fork + progress
    apply_fun <- function(X, FUN) pbmcapply::pbmclapply(X, FUN, mc.cores = ncores)
  } else if (verbose && requireNamespace("pbapply", quietly = TRUE)) {
    # Windows-friendly: PSOCK cluster + progress
    cl <- parallel::makeCluster(ncores)
    on.exit(parallel::stopCluster(cl), add = TRUE)
    pbapply::pboptions(type = "timer")
    apply_fun <- function(X, FUN) pbapply::pblapply(X, FUN, cl = cl)
  } else {
    # No progress fallback
    if (.Platform$OS.type == "windows") {
      cl <- parallel::makeCluster(ncores)
      on.exit(parallel::stopCluster(cl), add = TRUE)
      apply_fun <- function(X, FUN) parallel::parLapplyLB(cl, X, FUN)
    } else {
      apply_fun <- function(X, FUN) parallel::mclapply(X, FUN, mc.cores = ncores)
    }
  }
  
  out_list <- apply_fun(seq_len(nI), process_one_interval)
  
  if (verbose) {
    for (res in out_list) {
      if (res$skipped) {
        cat(sprintf("Interval %d: SKIPPED (s=%d, e=%d, eps=%d)\n",
                    res$i, res$s, res$e, res$epsilon))
      } else {
        cat(sprintf("Interval %d: cand=%d  gain=%.4f  s=%d e=%d eps=%d  n_cand=%d  NA=%d  time=%.2fs\n",
                    res$i, res$candidate, res$max_gain,
                    res$s, res$e, res$epsilon, res$n_cand, res$n_na, res$elapsed))
        if (!is.null(res$topk)) {
          cat("  topk:", paste(sprintf("(t=%d, g=%.4f)", res$topk$t, res$topk$gain),
                               collapse = " "), "\n")
        }
      }
    }
    total_time <- sum(vapply(out_list, function(z) z$elapsed, numeric(1)))
    cat(sprintf("[CUSUM] done | total child-time ~ %.2fs | end=%s\n",
                total_time, format(Sys.time(), "%H:%M:%S")))
  }
  
  results_mat <- do.call(rbind, lapply(out_list, function(res) {
    c(res$candidate, res$max_gain, res$s, res$e)
  }))
  colnames(results_mat) <- c("Candidates", "Gain", "Start", "End")
  
  attr(results_mat, "logs") <- out_list
  if (keep_gains) attr(results_mat, "gains") <- lapply(out_list, `[[`, "gains")
  results_mat
}


seeded_binary_seg <- function(CUSUM, obj, T, threshold = NULL, alpha = sqrt(1/2), m = 4, method = "Greedy", 
                              CUSUM_res = NULL, verbose = TRUE, ...) {
  # Method can be "Greedy" or "Narrowest"
    # Greedy selects the highest Gain over the threshold first
    # Narrowest selects shorted interval with Gain over threshold first
  # Thresholds should be numeric vector, or left unspecified
    # If unspecified, no selection is done
    # Otherwise, solution path computed for each threshold. 
  # if CUSUM results on intervals already exist, they can be passed in to skip computation
  # ... caries arguments for CUSUM(obj, s, e, t, ...) 
    # pass by name when calling
    # e.g. seeded_binary_segmentation(my_CUSUM, my_obj, 40, rank = hat.rank)
  
  
  if (is.null(CUSUM_res)) {
    intervals <- construct_intervals(T, alpha, m)
    results <- cusum_on_intervals(CUSUM, obj, intervals, verbose, ...)
  } else {
    results <- CUSUM_res
  }
  
  # Implement selection
  solution_path = list(list(threshold = -1, results = results))
  if (is.null(threshold)) {return(solution_path)}
  
  threshold <- sort(threshold, decreasing = TRUE)
  if (method == "Greedy") {
    results <- results[order(results[, 2], decreasing = TRUE), ]
    
    # For greedy, index list is outside band loop
    # Since decreasing threshold will not eliminate past candidates
    index_list <- numeric()
    i = 1
    cur_thres_idx = 1
    
    if (verbose) {
      cat("Number of rows ", nrow(results), "\n")
      cat("Number of thresholds ", length(threshold), "\n")
    }

    while(i <= nrow(results) && cur_thres_idx <= length(threshold)){
      if (verbose) {cat("Interval", results[i, 3], "-", results[i, 4], " with threshold index", cur_thres_idx, "\n")}
      # Go to next threshold (if threshold too large)
      # Select candidate (if above threshold and not covered yet)
      # Next row (if above threshold but covered)
      
      if (results[i, 2] < threshold[cur_thres_idx]) {
        subset = results[index_list, , drop = FALSE]
        solution_path <- c(solution_path, 
                           list(list(threshold = threshold[cur_thres_idx], results = subset)))
        cur_thres_idx <- cur_thres_idx + 1
      } 
      else if (all(results[index_list, 1] < results[i, 3] | results[index_list, 1] > results[i, 4])) {
        index_list <- c(index_list, i)
        i <- i+1
      } 
      else {
        i <- i+1
      }
    }
    
    while (cur_thres_idx <= length(threshold)) {
      # This means all rows were above the current threshold
      # So we fill in the remaining threshold entries with all 
      subset = results[index_list, , drop = FALSE]
      solution_path <- c(solution_path, 
                         list(list(threshold = threshold[cur_thres_idx], results = subset)))
      cur_thres_idx <- cur_thres_idx + 1
    }

    return(solution_path)
  }
  
  else if (method == "Narrowest") {
    if (verbose) {
      cat("Number of rows ", nrow(results), "\n")
      cat("Number of thresholds ", length(threshold), "\n")
    }
    
    results <- results[order(results[, 4] - results[, 3], -results[, 2]), ]
    for (band in threshold) {
      if (verbose) {cat("Current threshold: ", band, "\n")}
      index_list <- numeric()
      i = 1
      while(i <= nrow(results)){
        if (verbose) {cat("\tInterval", results[i, 3], "-", results[i, 4], " has cp ", results[i, 1], " with gain ", results[i, 2], "\n")}
        if (results[i, 2] >= band && all(results[index_list, 1] < results[i, 3] | 
                                        results[index_list, 1] > results[i, 4])) {
          index_list <- c(index_list, i)
        }
        i <- i+1
      }
      subset = results[index_list, , drop = FALSE]
      solution_path <- c(solution_path, list(list(threshold = band, results = subset)))
    }
    return(solution_path)
  }
  else {
    stop("Method must be \"Greedy\" or \"Narrowest\"")
  }
  
}

