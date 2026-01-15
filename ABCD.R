

########
########
######## Approach that works using splitting of the tensor of adjacency
######## No calibration for the threshold, and no uses parallel
########
########



#Brain Networks/
#  │
#├── ABCD.R
#├── CUSUM.R
#├── SBS.R
#├── utility.R
#└── abcd_sample/
#  ├── MID/
#  ├── nback/
#  ├── rest/
#  └── SST/

#Inside each task folder (MID, nback, rest, SST), you’ve added:
#Four subject folders (sub-NDARINVB9V0KP7H, etc.)
#Each subject folder contains the session path ses-baselineYear1Arm1/func/
#You've copied the .ptseries.nii file up into the task-level folder — so now 
#each task folder directly contains the .ptseries.nii files for all four subjects, 
#eliminating the need to navigate into nested folders during data loading.




#install.packages("remotes")
#remotes::install_github("jonclayden/RNifti")
library(RNifti)



##### rest (one of the tasks)
#df1 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVB9V0KP7H_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df2 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVDX7DPE6L_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df3 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVEWDP96RH_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df4 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVKF3MM2R1_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")


##### MID (one of the tasks)
#df1 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/MID/sub-NDARINVB9V0KP7H_ses-baselineYear1Arm1_task-MID_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df2 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/MID/sub-NDARINVDX7DPE6L_ses-baselineYear1Arm1_task-MID_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df3 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/MID/sub-NDARINVEWDP96RH_ses-baselineYear1Arm1_task-MID_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df4 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/MID/sub-NDARINVKF3MM2R1_ses-baselineYear1Arm1_task-MID_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")



##### SST (one of the tasks)
#df1 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/SST/sub-NDARINVB9V0KP7H_ses-baselineYear1Arm1_task-SST_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df2 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/SST/sub-NDARINVDX7DPE6L_ses-baselineYear1Arm1_task-SST_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df3 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/SST/sub-NDARINVEWDP96RH_ses-baselineYear1Arm1_task-SST_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
#df4 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/SST/sub-NDARINVKF3MM2R1_ses-baselineYear1Arm1_task-SST_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")


##### nBack (one of the tasks)

#This loads a .nii (NIfTI) file corresponding to:
#Subject ID: sub-NDARINVB9V0KP7H
#Session: baselineYear1Arm1
#Task: nback (a working memory task)
#Atlas: Gordon2014FreeSurferSubcortical (352 brain regions)
#Data type: filtered time series per region over the session
#Each object df1, df2, df3, and df4 is a time-by-region matrix, e.g., 
#T×352, where 
#T is the number of time points (e.g., TRs).
df1 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/nBack/sub-NDARINVB9V0KP7H_ses-baselineYear1Arm1_task-nback_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
df2 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/nBack/sub-NDARINVDX7DPE6L_ses-baselineYear1Arm1_task-nback_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
df3 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/nBack/sub-NDARINVEWDP96RH_ses-baselineYear1Arm1_task-nback_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
df4 <- readNifti("/Users/carlos/Desktop/Brain Networks/abcd_sample/nBack/sub-NDARINVKF3MM2R1_ses-baselineYear1Arm1_task-nback_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")



#sub-NDARINVB9V0KP7H	This is a unique subject ID from the ABCD Study. This file contains data from one specific participant.
#ses-baselineYear1Arm1	This indicates the session: baseline visit (i.e., when the participant first entered the study, typically around ages 9–10).
#task-nback	This is the cognitive task the subject was performing during the fMRI scan — here, the n-back working memory task.
#bold	This is BOLD (Blood-Oxygen-Level Dependent) fMRI data — standard in functional MRI.
#atlas-Gordon2014FreeSurferSubcortical	The time series have been parcellated (summarized by brain regions) using the Gordon cortical atlas + subcortical structures. Usually gives 352 regions.
#desc-filtered_timeseries.ptseries.nii	This is a parcellated time series stored in a CIFTI .ptseries.nii format — each row is a brain region, each column a time point.

#The file you are loading contains the baseline fMRI time 
#series of one child while performing the n-back working memory task, 
#reduced to ~352 brain regions. This time series will be used to compute 
#functional brain networks (correlation matrices) to analyze dynamic connectivity during that task.


#The nBack task is a working memory challenge where:
# Subjects are shown sequences of stimuli (e.g., letters, shapes),
#And must respond if the current stimulus matches the one from “n” steps earlier.
#Engages prefrontal cortex and working memory circuits.
#In ABCD:
# It’s used to probe cognitive function and memory-related networks.
#Useful for change point analysis because task demands vary across time blocks (0-back, 2-back, etc.), producing structured, repeated activations.


#You’ve got the 4 nBack time series loaded.
#You understand the time × region matrix structure.
#You know one subject (df3) has 734 time points, while others have 740.
#You're ready to:
#Use this matrix to construct adjacency matrices over time windows.
#Build multilayer networks.
#Apply the original or modified scan statistic.

########
######## Using the task read above
########
df1 <- df1[,,,1,,] # sub 1
df2 <- df2[,,,1,,] # sub 2
df3 <- df3[,,,1,,] # sub 3
df4 <- df4[,,,1,,] # sub 4

dim(df1)
dim(df2)
dim(df3)
dim(df4)

#you are dropping the first four singleton dimensions (which are all 1s: spatial and non-informative), and extracting the actual data matrix of shape:
# T x R
#where:
#T: number of time points (e.g., 734 or 740),
#R=352: number of brain regions (333 cortical + 19 subcortical).
#1 x 1 x 1 x 1 x T x R
#The indexing df1[,,,1,,] is R’s way of slicing out the 5th dimension (time) and 6th dimension (region), while dropping the dummy spatial dimensions.
#After this operation:
#df1 becomes a matrix of shape 
#T×352,
#Each row = time point,
#Each column = brain region,
#Each entry = fMRI signal at that time and region.

########
######## Making it as list
########


data_list <- list(df1, df2, df3, df4); #rm(df1, df2, df3, df4)

#This creates a list where:
#data_list[[1]] is subject 1 (l = 1),
#data_list[[2]] is subject 2 (l = 2),
#data_list[[3]] is subject 3 (l = 3),
#data_list[[4]] is subject 4 (l = 4),
#and each entry is a 
#𝑇x352 matrix of time series data from the nBack task.
#There are no adjacency matrices yet. That is, no Aℓ(t)∈Rn×n, which represent networks per time and patient.


# Parameters
window_size_sec <- 50  # seconds
stride_sec <- 5        # seconds
TR_sec <- 1            # Assume TR = 1 second (change if needed)


n_timepoints <- min(nrow(df1), nrow(df2), nrow(df3), nrow(df4))
window_size <- window_size_sec / TR_sec  # window size in TRs
stride <- stride_sec / TR_sec            # stride in TRs
n_layers <- length(data_list)
n_regions <- ncol(df1)
n_windows <- floor((n_timepoints - window_size) / stride) + 1


network_array <- array(NA, dim = c(n_windows, n_regions, n_regions, n_layers))


for (l in 1:n_layers) {
  fmri_data <- data_list[[l]]
  
  for (i in 1:n_windows) {
    start_idx <- (i - 1) * stride + 1
    end_idx <- start_idx + window_size - 1
    
    window_data <- fmri_data[start_idx:end_idx, ]
    corr_matrix <- cor(window_data)
    binary_matrix <- ifelse(corr_matrix > 0.5, 1, 0)
    network_array[i, , , l] <- binary_matrix
  }
}


dim(network_array)

#To go from your raw fMRI time series (data_list) to a tensor of adjacency matrices representing the dynamic multilayer network 
#for use in the D-MRDPG model with patient-as-layer interpretation.
#Setup
#data_list: contains the time series of 4 patients: each is a 
#T×352 matrix.
#Define:
#window_size_sec = 50, stride_sec = 5: Sliding window parameters.
#TR_sec = 1: Time resolution of fMRI (TR = repetition time).
#Compute:
#n_timepoints: common minimum number of time points across all subjects.
#window_size, stride: in time points.
#n_windows: number of valid sliding windows.
#network_array: a 4D array to store binary adjacency matrices:
#For each subject ℓ∈{1,…,4},
#For each sliding window 
#i∈{1,…,n  windows},
#Take windowed time series of shape 
#window_size×352,
#Compute correlation matrix ∈R352×352
#Binarize it using threshold 0.5 (you can change this),
#Store the result as an adjacency matrix in network_array[i, , , l].



library(rTensor)
source("SBS.R")
source("CUSUM.R") # source("utility.R")
#source("competitor.R")


dim(network_array)

#137: number of sliding windows → so T=137,
#352: number of brain regions (nodes),
#352: again, brain regions → adjacency matrices are 352×352,
#4: number of layers (patients) → so L=4.


A.tensor <- network_array[1:136,,,] # check


num_layer <- 4
num_node <- ncol(data_list[[1]])
num_time <- dim(A.tensor)[1]


# proposed method
hat.rank <- c(10, 10, num_layer)
threshold_ratio <- c(2, 5, 10)
threshold_list <- rev(threshold_ratio * num_node*sqrt(num_layer)*(log(num_time/2))^(3/2))
intervals <- construct_intervals(num_time/2, sqrt(1/2), 4)




A.tensor.even <- A.tensor[seq(2, num_time, by = 2), , , ]
B.tensor.odd  <- A.tensor[seq(1, num_time-1, by = 2), , , ] 


# ======================================================
# Approach 1: Standard CUSUM Inner Product (The one we should use) This correspond to step 4 in Oscar's notes for Change point detection, not the Component identification.
# ======================================================
gains <- cusum_on_intervals(CUSUM_step1, A.tensor.even, verbose = TRUE, intervals, obj.B = B.tensor.odd)
results_g <- seeded_binary_seg(CUSUM_step1, A.tensor.even, num_time/2, CUSUM_res = gains, verbose = FALSE,
                               threshold = threshold_list, method = "Greedy", obj.B = B.tensor.odd)

output <- list()

for (i in 1:(length(results_g)-1)) {
  detected_CP_g <- sort(results_g[[i+1]]$results[, 1])
  detected_CP_gl1 <- refinement1(detected_CP_g, A.tensor.even, B.tensor.odd, hat.rank)
  
  output[[i]] <- list()
  output[[i]]$threshold <- results_g[[i+1]]$threshold
  output[[i]]$thres_ratio <- rev(threshold_ratio)[i]
  output[[i]]$detected_CP <- 2* detected_CP_gl1
  
}

output


####
#### Not needed but it could be needed, if the Frobenius norm is changed to use the maximum over layers, fro now not needed!
####
####
# Construct odd/even tensors
A.tensor.even <- A.tensor[seq(2, num_time, by = 2), , , ]
B.tensor.odd  <- A.tensor[seq(1, num_time - 1, by = 2), , , ]

# Compute gains using max-layer CUSUM inner product
gains <- cusum_on_intervals(CUSUM_maxlayer_inner, A.tensor.even, verbose = TRUE, intervals, obj.B = B.tensor.odd)

# Apply seeded binary segmentation with Greedy method
results_g <- seeded_binary_seg(
  CUSUM_maxlayer_inner, A.tensor.even, num_time / 2,
  CUSUM_res = gains, verbose = FALSE,
  threshold = threshold_list, method = "Greedy", obj.B = B.tensor.odd
)

# Process results and refine
output <- list()
for (i in 1:(length(results_g) - 1)) {
  detected_CP_g <- sort(results_g[[i + 1]]$results[, 1])
  detected_CP_gl1 <- refinement1(detected_CP_g, A.tensor.even, B.tensor.odd, hat.rank)
  
  output[[i]] <- list()
  output[[i]]$threshold <- results_g[[i + 1]]$threshold
  output[[i]]$thres_ratio <- rev(threshold_ratio)[i]
  output[[i]]$detected_CP <- 2 * detected_CP_gl1
}

output







########
######## Approach that works as above without using splitting of the tensor of adjacency
######## No calibration for the threshold, and uses parallel
########

library(RNifti)

# ------------------------------
# Load fMRI Data (nBack task)
# ------------------------------
subjects <- c(
  "sub-NDARINVB9V0KP7H",
  "sub-NDARINVDX7DPE6L",
  "sub-NDARINVEWDP96RH",
  "sub-NDARINVKF3MM2R1"
)

data_list <- lapply(subjects, function(id) {
  path <- paste0("/Users/carlos/Desktop/Brain Networks/abcd_sample/MID/", id,
                 "_ses-baselineYear1Arm1_task-MID_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
  df <- readNifti(path)
  df[,,,1,,]  # extract the time series matrix
})





# ------------------------------
# Construct Binary Adjacency Tensors
# ------------------------------
# Parameters
window_size_sec <- 50
stride_sec <- 5
TR_sec <- 1

n_timepoints <- min(sapply(data_list, nrow))
window_size <- window_size_sec / TR_sec
stride <- stride_sec / TR_sec
n_layers <- length(data_list)
n_regions <- ncol(data_list[[1]])
n_windows <- floor((n_timepoints - window_size) / stride) + 1

# Allocate array: [time, region, region, layer]
network_array <- array(NA, dim = c(n_windows, n_regions, n_regions, n_layers))

for (l in seq_along(data_list)) {
  for (i in 1:n_windows) {
    idx <- ((i - 1) * stride + 1):( (i - 1) * stride + window_size )
    corr_mat <- cor(data_list[[l]][idx, ])
    network_array[i, , , l] <- ifelse(corr_mat > 0.5, 1, 0)
  }
}

# ------------------------------
# Setup and Common Parameters
# ------------------------------
source("SBS.R")
source("CUSUM.R")


A.tensor <- network_array[1:136, , , ]
num_layer <- dim(A.tensor)[4]
num_node <- dim(A.tensor)[2]
num_time <- dim(A.tensor)[1]

hat.rank <- c(10, 10, num_layer)


#threshold_ratio <- c(2)
#threshold_list <- rev(threshold_ratio * num_node * sqrt(num_layer) * (log(num_time / 2))^(3/2))


#Threshhold
#threshold_ratio <- c(3, 8,8.5) for nback
threshold_ratio <- c(1.9, 1.8,5.8,6) 
threshold_list <- rev(threshold_ratio * num_node*sqrt(num_layer)*(log(num_time/2))^(3/2))

# ======================================================
# Timing Initialization
# ======================================================
timing_summary <- list()

# ======================================================
# Construct Multiscale Intervals
# ======================================================
cat("Constructing intervals...\n")
t0 <- Sys.time()
intervals <- construct_intervals(num_time , sqrt(1/2), 4)
t1 <- Sys.time()
timing_summary$Interval_Construction <- as.numeric(difftime(t1, t0, units = "secs"))

# ======================================================
# Approach 1: Standard CUSUM Inner Product (The one we should use) This correspond to step 4 in Oscar's notes for Change point detection, not the Component identification.
# ======================================================
cat("Running Inner Product CUSUM...\n")
t0 <- Sys.time()
gains_inner <- cusum_on_intervals_parallel(CUSUM_step1_opt_fast, A.tensor, verbose = TRUE, intervals, obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$CUSUM_Inner <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Running Inner Product Segmentation...\n")
t0 <- Sys.time()
results_inner <- seeded_binary_seg(CUSUM_step1_opt_fast, A.tensor, num_time , CUSUM_res = gains_inner,
                                   verbose = FALSE, threshold = threshold_list, method = "Greedy", obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$Segmentation_Inner <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Second Stages...\n")
t0 <- Sys.time()
inner_stage1 <- list()
inner_stage2 <- list()

for (i in seq_along(results_inner)[-1]) {
  CPs_raw <- sort(results_inner[[i]]$results[, 1])
  inner_stage1[[i - 1]] <- list(
    method = "InnerProduct_Stage1",
    threshold = results_inner[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_raw
  )
  
  CPs_refined <- refinement1_parallel(CPs_raw, A.tensor, A.tensor, hat.rank)
  inner_stage2[[i - 1]] <- list(
    method = "InnerProduct_Stage2",
    threshold = results_inner[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_refined
  )
}
t1 <- Sys.time()
timing_summary$Stage_Org_Inner <- as.numeric(difftime(t1, t0, units = "secs"))

# ======================================================
# Approach 2: Max-Layer Frobenius Inner Product (might be needed but right not not)
# ======================================================

# ------------------------------
# Calibrate Threshold for MaxLayer CUSUM
# ------------------------------



cat("Running MaxLayer CUSUM...\n")
t0 <- Sys.time()
gains_maxlayer <- cusum_on_intervals_parallel(CUSUM_maxlayer_inner_opt_fast, A.tensor, verbose = TRUE, intervals, obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$CUSUM_MaxLayer <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Running MaxLayer Segmentation...\n")
t0 <- Sys.time()
results_maxlayer <- seeded_binary_seg(CUSUM_maxlayer_inner_opt_fast, A.tensor, num_time, CUSUM_res = gains_maxlayer,
                                      verbose = FALSE, threshold = threshold_list, method = "Greedy", obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$Segmentation_MaxLayer <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Organizing MaxLayer Stages...\n")
t0 <- Sys.time()
maxlayer_stage1 <- list()
maxlayer_stage2 <- list()

for (i in seq_along(results_maxlayer)[-1]) {
  CPs_raw <- sort(results_maxlayer[[i]]$results[, 1])
  maxlayer_stage1[[i - 1]] <- list(
    method = "MaxLayer_Stage1",
    threshold = results_maxlayer[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_raw
  )
  
  CPs_refined <- refinement1_parallel(CPs_raw, A.tensor, A.tensor, hat.rank)
  maxlayer_stage2[[i - 1]] <- list(
    method = "MaxLayer_Stage2",
    threshold = results_maxlayer[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_refined
  )
}
t1 <- Sys.time()
timing_summary$Stage_Org_MaxLayer <- as.numeric(difftime(t1, t0, units = "secs"))

# ------------------------------
# Helper Functions
# ------------------------------
hausdorff_distance <- function(set1, set2) {
  if (length(set1) == 0 || length(set2) == 0) {
    return(list(d1to2 = Inf, d2to1 = Inf, haus = Inf))
  }
  d1to2 <- max(sapply(set1, function(c1) min(abs(set2 - c1))))
  d2to1 <- max(sapply(set2, function(c2) min(abs(set1 - c2))))
  list(d1to2 = d1to2, d2to1 = d2to1, haus = max(d1to2, d2to1))
}

compare_CP_outputs_all_pairs <- function(output1, output2, key_i, key_j) {
  results <- data.frame(
    threshold1 = numeric(),
    threshold2 = numeric(),
    thres_ratio1 = numeric(),
    thres_ratio2 = numeric(),
    n_CP1 = integer(),
    n_CP2 = integer(),
    n1_minus_n2 = integer(),
    n2_minus_n1 = integer(),
    abs_diff = integer(),
    HD_1_to_2 = numeric(),
    HD_2_to_1 = numeric(),
    HD_symmetric = numeric(),
    Comparison = character(),
    stringsAsFactors = FALSE
  )
  
  for (i in seq_along(output1)) {
    for (j in seq_along(output2)) {
      cp1 <- output1[[i]]$detected_CP
      cp2 <- output2[[j]]$detected_CP
      hd <- hausdorff_distance(cp1, cp2)
      
      row <- data.frame(
        threshold1 = output1[[i]]$threshold,
        threshold2 = output2[[j]]$threshold,
        thres_ratio1 = output1[[i]]$thres_ratio,
        thres_ratio2 = output2[[j]]$thres_ratio,
        n_CP1 = length(cp1),
        n_CP2 = length(cp2),
        n1_minus_n2 = length(cp1) - length(cp2),
        n2_minus_n1 = length(cp2) - length(cp1),
        abs_diff = abs(length(cp1) - length(cp2)),
        HD_1_to_2 = hd$d1to2,
        HD_2_to_1 = hd$d2to1,
        HD_symmetric = hd$haus,
        Comparison = paste0(key_i, "[[", i, "]] vs ", key_j, "[[", j, "]]"),
        stringsAsFactors = FALSE
      )
      
      results <- rbind(results, row)
    }
  }
  
  return(results)
}

# ------------------------------
# Combine Outputs Across All Pairs
# ------------------------------
all_outputs <- list(
  Inner_Stage1 = inner_stage1,
  Inner_Stage2 = inner_stage2,
  MaxLayer_Stage1 = maxlayer_stage1,
  MaxLayer_Stage2 = maxlayer_stage2
)

all_comparisons <- list()
keys <- names(all_outputs)

for (i in seq_along(keys)) {
  for (j in seq_along(keys)) {
    key_i <- keys[[i]]
    key_j <- keys[[j]]
    if (key_i != key_j) {
      comparison_label <- paste(key_i, "vs", key_j)
      result_df <- compare_CP_outputs_all_pairs(all_outputs[[i]], all_outputs[[j]], key_i, key_j)
      all_comparisons[[comparison_label]] <- result_df
    }
  }
}

# ------------------------------
# Combine and View Results
# ------------------------------
combined_results_all <- do.call(rbind, all_comparisons)
rownames(combined_results_all) <- NULL

print(combined_results_all)
# Optionally write to CSV:
# write.csv(combined_results_all, "pairwise_all_threshold_comparisons.csv", row.names = FALSE)

# write.csv(combined_results, "pairwise_change_point_comparisons.csv", row.names = FALSE)

# ------------------------------
# Timing Summary
# ------------------------------
cat("\n==============================\nTiming Summary (in seconds):\n==============================\n")
timing_df <- data.frame(
  Step = names(timing_summary),
  Time_s = round(unlist(timing_summary), 3),
  row.names = NULL
)
print(timing_df)
timing_df$Time_min <- round(timing_df$Time_s / 60, 2)
print(timing_df)



















########
########
######## Calibration for the threshold (takes too much time, needs improvement)
########

library(RNifti)

# ------------------------------
# Load fMRI Data (nBack task)
# ------------------------------
subjects <- c(
  "sub-NDARINVB9V0KP7H",
  "sub-NDARINVDX7DPE6L",
  "sub-NDARINVEWDP96RH",
  "sub-NDARINVKF3MM2R1"
)

data_list <- lapply(subjects, function(id) {
  path <- paste0("/Users/carlos/Desktop/Brain Networks/abcd_sample/nBack/", id,
                 "_ses-baselineYear1Arm1_task-nback_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii")
  df <- readNifti(path)
  df[,,,1,,]  # extract the time series matrix
})

# ------------------------------
# Construct Binary Adjacency Tensors
# ------------------------------
# Parameters
window_size_sec <- 5
stride_sec <- 5
TR_sec <- 1

n_timepoints <- min(sapply(data_list, nrow))
window_size <- window_size_sec / TR_sec
stride <- stride_sec / TR_sec
n_layers <- length(data_list)
n_regions <- ncol(data_list[[1]])
n_windows <- floor((n_timepoints - window_size) / stride) + 1

# Allocate array: [time, region, region, layer]
network_array <- array(NA, dim = c(n_windows, n_regions, n_regions, n_layers))

for (l in seq_along(data_list)) {
  for (i in 1:n_windows) {
    idx <- ((i - 1) * stride + 1):( (i - 1) * stride + window_size )
    corr_mat <- cor(data_list[[l]][idx, ])
    network_array[i, , , l] <- ifelse(corr_mat > 0.5, 1, 0)
  }
}

# ------------------------------
# Setup and Common Parameters
# ------------------------------
source("SBS.R")
source("CUSUM.R")

A.tensor <- network_array[1:136, , , ]
num_layer <- dim(A.tensor)[4]
num_node <- dim(A.tensor)[2]
num_time <- dim(A.tensor)[1]




hat.rank <- c(10, 10, num_layer)


#threshold_ratio <- c(2)
#threshold_list <- rev(threshold_ratio * num_node * sqrt(num_layer) * (log(num_time / 2))^(3/2))


#Threshhold
# ------------------------------
# Calibrate Threshold via Resting-State
# ------------------------------
# ------------------------------
# Calibrate Threshold for Inner Product CUSUM
# ------------------------------

# Step 1: Load resting-state files
rest_paths <- c(
  "/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVB9V0KP7H_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii",
  "/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVDX7DPE6L_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii",
  "/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVEWDP96RH_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii",
  "/Users/carlos/Desktop/Brain Networks/abcd_sample/rest/sub-NDARINVKF3MM2R1_ses-baselineYear1Arm1_task-rest_bold_atlas-Gordon2014FreeSurferSubcortical_desc-filtered_timeseries.ptseries.nii"
)

rest_data_list <- lapply(rest_paths, function(path) {
  df <- readNifti(path)
  df[,,,1,,]
})

# --- Rest: construct binary adjacency tensors in the SAME structure ---

# reuse the same window params already defined:
# window_size_sec <- 5; stride_sec <- 5; TR_sec <- 1
window_size <- window_size_sec / TR_sec
stride      <- stride_sec / TR_sec

# --- Rest: construct binary adjacency tensors in the SAME structure ---

# reuse the same window params already defined:
# window_size_sec <- 5; stride_sec <- 5; TR_sec <- 1
window_size <- window_size_sec / TR_sec
stride      <- stride_sec / TR_sec

# load rest (you already have rest_paths)
rest_data_list <- lapply(rest_paths, function(path) {
  df <- readNifti(path)
  df[,,,1,,]  # time x region; same extraction as task
})

# compute windows using the min timepoints across layers (same as task)
n_timepoints_rest <- min(sapply(rest_data_list, nrow))
n_layers_rest     <- length(rest_data_list)
n_regions_rest    <- ncol(rest_data_list[[1]])
n_windows_rest    <- floor((n_timepoints_rest - window_size) / stride) + 1

# must match task atlas dims
stopifnot(n_regions_rest == n_regions)

# allocate in the SAME order: [time, region, region, layer]
rest_array <- array(NA, dim = c(n_windows_rest, n_regions_rest, n_regions_rest, n_layers_rest))

for (l in seq_along(rest_data_list)) {
  for (i in 1:n_windows_rest) {
    idx <- ((i - 1) * stride + 1):((i - 1) * stride + window_size)
    corr_mat <- cor(rest_data_list[[l]][idx, ])
    # threshold exactly as in task
    B <- ifelse(corr_mat > 0.5, 1, 0)
    diag(B) <- 0  # optional: enforce zero diagonal, same as later processing
    rest_array[i, , , l] <- B
  }
}

# If you want the REST tensor to be EXACTLY the same size as your A.tensor choice:
A.tensor_rest <- rest_array[1:136, , , ]  # same [time, node, node, layer] cut as task

# And, if you want to use the same variable names:
# A.tensor <- rest_array[1:50, , , ]

num_layer_rest <- dim(A.tensor_rest)[4]
num_node_rest  <- dim(A.tensor_rest)[2]
num_time_rest  <- dim(A.tensor_rest)[1]



## Pick what to calibrate on
use_same_length_as_task <- TRUE
rest_calib <- if (use_same_length_as_task) A.tensor_rest else rest_array

## Permute time within layer
permute_tensor <- function(tensor) {
  Tlen <- dim(tensor)[1]
  L    <- dim(tensor)[4]
  out  <- tensor
  for (l in seq_len(L)) {
    perm_idx <- sample(Tlen)
    out[,,,l] <- tensor[perm_idx, , , l]
  }
  out
}

set.seed(1)
B <- 10
max_stats <- numeric(B)

cat("Calibrating threshold (Inner-Product CUSUM) using resting-state permutations...\n")

for (b in seq_len(B)) {
  print(b)
  rest_perm <- permute_tensor(rest_calib)
  
  gains_mat <- cusum_on_intervals_parallel_safe(
    CUSUM_step1_opt_fast,
    obj       = rest_perm,
    obj.B     = rest_perm,                         # <-- pass through ...
    intervals = construct_intervals(dim(rest_perm)[1]),
    verbose   = FALSE,
    ncores    = parallel::detectCores() - 1
  )
  
  
  if (!is.matrix(gains_mat) || nrow(gains_mat) == 0) next
  
  # Column 2 is Gain (and named "Gain" by the wrapper)
  gain_col <- as.numeric(gains_mat[, "Gain"])
  max_stats[b] <- max(gain_col, na.rm = TRUE)
}

# Remove zeros if some iterations were skipped
max_stats <- max_stats[is.finite(max_stats) & max_stats > -Inf]

if (length(max_stats) == 0) {
  stop("Calibration produced no valid statistics. Check intervals / CUSUM output.")
}

threshold_inner      <- stats::quantile(max_stats, 0.95, na.rm = TRUE)
threshold_list_inner <- rep(threshold_inner, 1)

cat(sprintf("Calibrated 95%% threshold: %.4f (B=%d, valid=%d)\n",
            threshold_inner, B, length(max_stats)))


# ======================================================
# Timing Initialization
# ======================================================
timing_summary <- list()

# ======================================================
# Construct Multiscale Intervals
# ======================================================
cat("Constructing intervals...\n")
t0 <- Sys.time()
intervals <- construct_intervals(num_time , sqrt(1/2), 4)
t1 <- Sys.time()
timing_summary$Interval_Construction <- as.numeric(difftime(t1, t0, units = "secs"))

# ======================================================
# Approach 1: Standard CUSUM Inner Product
# ======================================================
cat("Running Inner Product CUSUM...\n")
t0 <- Sys.time()
gains_inner <- cusum_on_intervals_parallel(CUSUM_step1_opt_fast, A.tensor, verbose = TRUE, intervals, obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$CUSUM_Inner <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Running Inner Product Segmentation...\n")
t0 <- Sys.time()
results_inner <- seeded_binary_seg(CUSUM_step1_opt_fast, A.tensor, num_time , CUSUM_res = gains_inner,
                                   verbose = FALSE, threshold = threshold_list, method = "Greedy", obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$Segmentation_Inner <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Organizing Inner Product Stages...\n")
t0 <- Sys.time()
inner_stage1 <- list()
inner_stage2 <- list()

for (i in seq_along(results_inner)[-1]) {
  CPs_raw <- sort(results_inner[[i]]$results[, 1])
  inner_stage1[[i - 1]] <- list(
    method = "InnerProduct_Stage1",
    threshold = results_inner[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_raw
  )
  
  CPs_refined <- refinement1(CPs_raw, A.tensor, A.tensor, hat.rank)
  inner_stage2[[i - 1]] <- list(
    method = "InnerProduct_Stage2",
    threshold = results_inner[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_refined
  )
}
t1 <- Sys.time()
timing_summary$Stage_Org_Inner <- as.numeric(difftime(t1, t0, units = "secs"))

# ======================================================
# Approach 2: Max-Layer Frobenius Inner Product
# ======================================================

# ------------------------------
# Calibrate Threshold for MaxLayer CUSUM
# ------------------------------

set.seed(1)
B <- 1
max_stats_ml <- numeric(B)

cat("Calibrating threshold for MaxLayer CUSUM using resting-state data...\n")
for (b in 1:B) {
  rest_perm <- permute_tensor(rest_array)
  
  gains_null <- cusum_on_intervals_parallel(
    CUSUM_maxlayer_inner_opt,
    rest_perm,
    obj.B = rest_perm,
    intervals = construct_intervals(dim(rest_perm)[1])
  )
  
  max_stats_ml[b] <- max(gains_null$stat)
}

threshold_maxlayer <- quantile(max_stats_ml, 0.95)
threshold_list_maxlayer <- rep(threshold_maxlayer, 1)



cat("Running MaxLayer CUSUM...\n")
t0 <- Sys.time()
gains_maxlayer <- cusum_on_intervals_parallel(CUSUM_maxlayer_inner_opt, A.tensor, verbose = TRUE, intervals, obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$CUSUM_MaxLayer <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Running MaxLayer Segmentation...\n")
t0 <- Sys.time()
results_maxlayer <- seeded_binary_seg(CUSUM_maxlayer_inner_opt, A.tensor, num_time, CUSUM_res = gains_maxlayer,
                                      verbose = FALSE, threshold = threshold_list, method = "Greedy", obj.B = A.tensor)
t1 <- Sys.time()
timing_summary$Segmentation_MaxLayer <- as.numeric(difftime(t1, t0, units = "secs"))

cat("Organizing MaxLayer Stages...\n")
t0 <- Sys.time()
maxlayer_stage1 <- list()
maxlayer_stage2 <- list()

for (i in seq_along(results_maxlayer)[-1]) {
  CPs_raw <- sort(results_maxlayer[[i]]$results[, 1])
  maxlayer_stage1[[i - 1]] <- list(
    method = "MaxLayer_Stage1",
    threshold = results_maxlayer[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_raw
  )
  
  CPs_refined <- refinement1(CPs_raw, A.tensor, A.tensor, hat.rank)
  maxlayer_stage2[[i - 1]] <- list(
    method = "MaxLayer_Stage2",
    threshold = results_maxlayer[[i]]$threshold,
    thres_ratio = rev(threshold_ratio)[i - 1],
    detected_CP = 1 * CPs_refined
  )
}
t1 <- Sys.time()
timing_summary$Stage_Org_MaxLayer <- as.numeric(difftime(t1, t0, units = "secs"))

# ------------------------------
# Helper Functions
# ------------------------------
hausdorff_distance <- function(set1, set2) {
  if (length(set1) == 0 || length(set2) == 0) return(list(d1to2 = Inf, d2to1 = Inf, haus = Inf))
  d1to2 <- max(sapply(set1, function(c1) min(abs(set2 - c1))))
  d2to1 <- max(sapply(set2, function(c2) min(abs(set1 - c2))))
  list(d1to2 = d1to2, d2to1 = d2to1, haus = max(d1to2, d2to1))
}

compare_CP_outputs <- function(output1, output2) {
  results <- data.frame(
    threshold = numeric(),
    thres_ratio = numeric(),
    n_CP1 = integer(),
    n_CP2 = integer(),
    n1_minus_n2 = integer(),
    n2_minus_n1 = integer(),
    abs_diff = integer(),
    HD_1_to_2 = numeric(),
    HD_2_to_1 = numeric(),
    HD_symmetric = numeric()
  )
  
  for (i in seq_along(output1)) {
    cp1 <- output1[[i]]$detected_CP
    cp2 <- output2[[i]]$detected_CP
    
    hd <- hausdorff_distance(cp1, cp2)
    
    row <- data.frame(
      threshold = output1[[i]]$threshold,
      thres_ratio = output1[[i]]$thres_ratio,
      n_CP1 = length(cp1),
      n_CP2 = length(cp2),
      n1_minus_n2 = length(cp1) - length(cp2),
      n2_minus_n1 = length(cp2) - length(cp1),
      abs_diff = abs(length(cp1) - length(cp2)),
      HD_1_to_2 = hd$d1to2,
      HD_2_to_1 = hd$d2to1,
      HD_symmetric = hd$haus
    )
    
    results <- rbind(results, row)
  }
  
  return(results)
}

# ------------------------------
# Combine Outputs
# ------------------------------
all_outputs <- list(
  Inner_Stage1 = inner_stage1,
  Inner_Stage2 = inner_stage2,
  MaxLayer_Stage1 = maxlayer_stage1,
  MaxLayer_Stage2 = maxlayer_stage2
)

all_comparisons <- list()
keys <- names(all_outputs)

for (i in seq_along(keys)) {
  for (j in seq_along(keys)) {
    if (i != j) {
      key_i <- keys[[i]]
      key_j <- keys[[j]]
      comparison_label <- paste(key_i, "vs", key_j)
      
      result_df <- compare_CP_outputs(all_outputs[[i]], all_outputs[[j]])
      result_df$Comparison <- comparison_label
      
      all_comparisons[[comparison_label]] <- result_df
    }
  }
}

# ------------------------------
# Combine and View Results
# ------------------------------
combined_results <- do.call(rbind, all_comparisons)
rownames(combined_results) <- NULL

print(combined_results)
# write.csv(combined_results, "pairwise_change_point_comparisons.csv", row.names = FALSE)

# ------------------------------
# Timing Summary
# ------------------------------
cat("\n==============================\nTiming Summary (in seconds):\n==============================\n")
timing_df <- data.frame(
  Step = names(timing_summary),
  Time_s = round(unlist(timing_summary), 3),
  row.names = NULL
)
print(timing_df)
timing_df$Time_min <- round(timing_df$Time_s / 60, 2)
print(timing_df)





######
###### Generating data with EXACT global communities (barK exact)
######

simulate_DMMSBM_core_global_exact <- function(
    n = 300, L = 1000, m = 4, Tn = 1500,
    K_vec = c(4,5,6,4),       # local communities per component
    Kbar  = 6,                # exact number of GLOBAL communities (distinct patterns)
    cps   = c(500, 1000),
    C_sets = list(c(1,3), c(2,4)),
    base_p = 0.05,
    assort_boost = 0.10,
    dense_delta = 0.02,
    sparse_delta = 0.08,
    sparse_frac = 0.2,
    layer_mix = NULL,         # default: equal
    seed = 1
) {
  stopifnot(length(K_vec) == m)
  if (is.null(layer_mix)) layer_mix <- rep(1/m, m)
  stopifnot(abs(sum(layer_mix) - 1) < 1e-12)
  
  set.seed(seed)
  
  # ---------- feasibility checks ----------
  # (A) Need enough tuples to assign Kbar distinct patterns
  total_combos <- prod(K_vec)
  if (Kbar > total_combos) {
    stop(sprintf("Kbar = %d exceeds product prod(K_vec) = %d; cannot make Kbar distinct tuples.",
                 Kbar, total_combos))
  }
  # (B) Surjectivity requires Kbar >= K_j for every j
  if (Kbar < max(K_vec)) {
    stop(sprintf("Kbar = %d < max(K_vec) = %d; cannot be surjective onto all local labels.",
                 Kbar, max(K_vec)))
  }
  # (C) Nonempty global groups requires n >= Kbar
  if (n < Kbar) {
    stop(sprintf("n = %d < Kbar = %d; cannot make all global groups nonempty.", n, Kbar))
  }
  
  # ---------- build an EXACT global codebook (Kbar x m) ----------
  # Each row a is a tuple (k1,...,km) with k_j in {1..K_j}.
  # Goal: (i) all rows unique; (ii) for each j, all labels 1..K_j appear (surjection).
  # Strategy: greedy set-cover to ensure surjectivity, then fill with unique tuples.
  
  # Enumerate the full Cartesian grid of tuples
  grids <- do.call(expand.grid, lapply(K_vec, function(Kj) seq_len(Kj)))
  names(grids) <- paste0("comp", seq_len(m))
  # Randomize order to avoid structure; then we’ll greedily pick rows
  ord <- sample(nrow(grids))
  pool <- as.matrix(grids[ord, , drop = FALSE])  # (total_combos x m), entries in 1..K_vec[j]
  
  # Track which labels per component have been covered
  covered <- lapply(K_vec, function(Kj) rep(FALSE, Kj))
  chosen_idx <- integer(0)
  
  # Phase 1: ensure surjectivity per component
  # Keep selecting rows that cover the maximum number of yet-uncovered labels
  while (any(vapply(seq_len(m), function(j) !all(covered[[j]]), logical(1)))) {
    # score each remaining tuple by how many uncovered labels (across components) it would newly cover
    remaining <- setdiff(seq_len(nrow(pool)), chosen_idx)
    if (length(remaining) == 0) stop("Exhausted combinations before achieving surjectivity (should not happen).")
    scores <- sapply(remaining, function(r) {
      sum(vapply(seq_len(m), function(j) !covered[[j]][pool[r, j]], logical(1)))
    })
    # pick the best row; break ties arbitrarily
    best_r <- remaining[ which.max(scores) ]
    chosen_idx <- c(chosen_idx, best_r)
    # update covered
    for (j in seq_len(m)) covered[[j]][ pool[best_r, j] ] <- TRUE
  }
  
  # Phase 2: complete to Kbar unique tuples
  if (length(chosen_idx) < Kbar) {
    remaining <- setdiff(seq_len(nrow(pool)), chosen_idx)
    # just add arbitrary distinct rows
    chosen_idx <- c(chosen_idx, head(remaining, Kbar - length(chosen_idx)))
  } else if (length(chosen_idx) > Kbar) {
    # If we over-selected in phase 1 (rare), trim while preserving surjectivity.
    # Simple trimming: try removing extra rows if they don't break coverage.
    keep <- rep(TRUE, length(chosen_idx))
    # attempt to drop last-picked rows first
    for (pos in seq_along(chosen_idx)[length(chosen_idx):1]) {
      if (sum(keep) <= Kbar) break
      tmp_idx <- chosen_idx[keep]
      # test coverage if we drop 'pos'
      test_keep <- keep; test_keep[pos] <- FALSE
      tmp_idx2 <- chosen_idx[test_keep]
      test_cov <- lapply(K_vec, function(Kj) rep(FALSE, Kj))
      for (r in tmp_idx2) for (j in seq_len(m)) test_cov[[j]][ pool[r, j] ] <- TRUE
      if (all(vapply(seq_len(m), function(j) all(test_cov[[j]]), logical(1)))) {
        keep[pos] <- FALSE
      }
    }
    chosen_idx <- chosen_idx[keep]
    if (length(chosen_idx) != Kbar) stop("Could not trim to exact Kbar while keeping surjectivity.")
  }
  
  codebook <- pool[chosen_idx, , drop = FALSE]  # Kbar x m matrix of labels
  # Sanity: uniqueness & surjectivity
  stopifnot(nrow(unique(codebook)) == Kbar)
  for (j in seq_len(m)) stopifnot(setequal(codebook[, j], seq_len(K_vec[j])))
  
  # ---------- sample EXACT nonempty global memberships g_true ----------
  # Ensure every global group has >= 1 node, then distribute the rest
  base_counts <- rep(1L, Kbar)
  rem <- n - Kbar
  if (rem > 0) {
    add <- table(factor(sample.int(Kbar, rem, replace = TRUE), levels = seq_len(Kbar)))
    base_counts <- base_counts + as.integer(add)
  }
  g_true <- rep.int(seq_len(Kbar), times = base_counts)
  g_true <- sample(g_true)  # shuffle across nodes
  
  # ---------- build M_list (global->local maps) and Z_list (local memberships) ----------
  # M_j is Kbar x K_j one-hot: row a has 1 at column codebook[a,j]
  M_list <- vector("list", m)
  for (j in seq_len(m)) {
    Kj <- K_vec[j]
    Mj <- matrix(0L, nrow = Kbar, ncol = Kj)
    Mj[cbind(seq_len(Kbar), codebook[, j])] <- 1L
    M_list[[j]] <- Mj
  }
  
  # Z_list: n x K_j, row i gets the local label dictated by its global group
  Z_list <- vector("list", m)
  for (j in seq_len(m)) {
    Kj <- K_vec[j]
    Zj <- matrix(0L, n, Kj)
    Zj[cbind(seq_len(n), codebook[g_true, j])] <- 1L
    Z_list[[j]] <- Zj
  }
  
  # ---------- change-point segmentation ----------
  seg_ids <- cut(seq_len(Tn), breaks = c(0, cps, Tn), labels = FALSE)
  nseg <- max(seg_ids)
  
  # ---------- baseline B0_j and piecewise B_j(s) ----------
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
        B <- pmin(pmax(B + dense_delta * (matrix(1, Kj, Kj) - diag(Kj)) / Kj, 0), 0.99)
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
  
  # ---------- layer labels ----------
  comp_sizes <- as.integer(round(L * layer_mix))
  while (sum(comp_sizes) < L)
    comp_sizes[which.max(layer_mix - comp_sizes / L)] <-
    comp_sizes[which.max(layer_mix - comp_sizes / L)] + 1
  while (sum(comp_sizes) > L)
    comp_sizes[which.max(comp_sizes)] <-
    comp_sizes[which.max(comp_sizes)] - 1
  c_labels <- sample(rep(seq_len(m), times = comp_sizes))
  
  # ---------- probability tensors per segment ----------
  P_by_seg <- vector("list", nseg)
  for (s in seq_len(nseg)) {
    P_by_seg[[s]] <- vector("list", m)
    for (j in seq_len(m)) {
      P <- Z_list[[j]] %*% B_list[[s]][[j]] %*% t(Z_list[[j]])
      P_by_seg[[s]][[j]] <- P
    }
  }
  seg_len <- as.integer(table(factor(seg_ids, levels = 1:nseg)))
  
  # ---------- return ----------
  list(
    truth = list(
      n = n, L = L, m = m, T = Tn,
      K_vec = K_vec, Kbar = Kbar,
      # exact global structure
      codebook = codebook,   # Kbar x m, the (k1,...,km) per global group
      g_true   = g_true,     # length n, all groups nonempty
      M_list   = M_list,     # Kbar x K_j, surjective for every j
      Z_list   = Z_list,     # local memberships
      # dynamics
      cps = cps, seg_ids = seg_ids, seg_len = seg_len, C_sets = C_sets,
      # layers
      c_labels = c_labels,
      # probabilities
      B_segments = B_list,
      P_by_seg   = P_by_seg
    )
  )
}


sim <- simulate_DMMSBM_core_global(
  n = 300, L = 1000, m = 4, Tn = 200,
  K_vec = c(4,5,6,4), Kbar = 6,       # choose Kbar you want
  cps = c(50, 150),
  C_sets = list(c(1,3), c(2,4))
)
truth <- sim$truth

# sample one symmetric Bernoulli adjacency from a probability matrix P (zero diagonal)
.sample_from_P_with_selfloops <- function(P) {
  n <- nrow(P)
  M <- matrix(0L, n, n)
  ut <- which(upper.tri(P), arr.ind = TRUE)
  M[ut] <- rbinom(nrow(ut), 1, P[ut])
  M <- M + t(M)
  diag(M) <- rbinom(n, 1, diag(P))
  M
}

make_dmmsbm_sampler_deterministic <- function(truth, base_seed = 1L) {
  function(t, ell, binary = TRUE) {
    s <- truth$seg_ids[t]
    j <- truth$c_labels[ell]
    P <- truth$P_by_seg[[s]][[j]]
    if (!binary) return(P)
    # Deterministic per (t, ell) seed ⇒ same A(t,ell) everywhere
    set.seed(base_seed + 1e6L * t + ell)
    .sample_from_P_with_selfloops(P)
  }
}

sampler <- make_dmmsbm_sampler_deterministic(truth, base_seed = 1L)


## ---- (A) Attach one realized dataset via segment-level counts ----
set.seed(1)  # reproducible
n        <- truth$n
L        <- truth$L
seg_len  <- truth$seg_len
P_by_seg <- truth$P_by_seg
c_labels <- truth$c_labels

counts_by_seg <- vector("list", L)  # per layer
for (ell in 1:L) {
  j <- c_labels[ell]
  counts_by_seg[[ell]] <- vector("list", length(seg_len))
  for (s in seq_along(seg_len)) {
    P <- P_by_seg[[s]][[j]]
    diag(P) <- 0                     # loop-free graphs
    ut <- which(upper.tri(P), arr.ind = TRUE)
    C <- matrix(0L, n, n)
    if (nrow(ut) > 0) {
      C[ut] <- rbinom(nrow(ut), size = seg_len[s], prob = P[ut])
    }
    counts_by_seg[[ell]][[s]] <- C   # store ONLY upper triangle counts
  }
}
truth$counts_by_seg <- counts_by_seg


###
### Step 1 (part 1)
###

## ---- (B) Exact time-average from the stored counts ----
compute_barA_streaming <- function(truth, sampler, zero_diag = TRUE) {
  n <- truth$n; L <- truth$L; Tn <- truth$T
  barA <- array(0, dim = c(n, n, L))
  
  for (ell in 1:L) {
    # Welford-style running mean across t
    for (t in 1:Tn) {
      A_tell <- sampler(t, ell, binary = TRUE)
      if (zero_diag) diag(A_tell) <- 0L
      barA[,,ell] <- barA[,,ell] + (A_tell - barA[,,ell]) / t
    }
  }
  barA
}

barA <- compute_barA_streaming(truth, sampler, zero_diag = TRUE)  # EXACT avg of the SAME A(t,ell)






###
### checking step 1 first part 
###




# Deterministic expectation of barA from truth (no randomness)
barA_expectation <- function(truth, zero_diag = TRUE) {
  n <- truth$n; L <- truth$L; Tn <- truth$T
  wts <- truth$seg_len / Tn
  out <- array(0, dim = c(n, n, L))
  for (ell in 1:L) {
    j <- truth$c_labels[ell]
    acc <- matrix(0, n, n)
    for (s in seq_along(truth$seg_len)) acc <- acc + wts[s] * truth$P_by_seg[[s]][[j]]
    if (zero_diag) diag(acc) <- 0
    out[,,ell] <- acc
  }
  out
}

# Frobenius norm over all entries
fro <- function(X) sqrt(sum(X^2))

barA_det <- barA_expectation(truth, zero_diag = TRUE)  # E[barA]
Delta    <- barA - barA_det

# Theoretical per-entry SD (stack segments)
per_entry_sd <- array(0, dim = dim(barA))
for (ell in 1:truth$L) {
  j <- truth$c_labels[ell]
  V <- matrix(0, truth$n, truth$n)
  for (s in seq_along(truth$seg_len)) {
    P <- truth$P_by_seg[[s]][[j]]
    V <- V + truth$seg_len[s] * P * (1 - P)
  }
  per_entry_sd[,,ell] <- sqrt(V) / truth$T
}

# Global RMS error should be in the ballpark of its expected scale
rms_err  <- fro(Delta) / sqrt(length(Delta))
rms_sd   <- mean(per_entry_sd)
cat(sprintf("RMS(abs(barA - EbarA)) = %.4g ; mean per-entry SD ≈ %.4g\n", rms_err, rms_sd))

# z-scores should look roughly N(0,1)
z <- (barA - barA_det) / per_entry_sd
z <- z[is.finite(z) & per_entry_sd > 0]
quantile(abs(z), c(.5,.9,.99, .995))
mean(abs(z) <= 3)   # ideally high (e.g., > 0.98)


###
### Step 1 (last part) — EXACT per Alg. H-PCA and your display equations
###

## ============== Matricizations (M1, M3) =================
# barA: array [n, n, L]
M1_from_barA <- function(barA) {
  n <- dim(barA)[1]; L <- dim(barA)[3]
  # n x (n*L)
  matrix(aperm(barA, c(1, 2, 3)), nrow = n, ncol = n * L)
}

M3_from_barA <- function(barA) {
  n <- dim(barA)[1]; L <- dim(barA)[3]
  # L x (n*n)
  matrix(aperm(barA, c(3, 1, 2)), nrow = L, ncol = n * n)
}

## ============== EXACT H-PCA (Alg. \ref{hpca}) =================
HPCA_exact <- function(Sigma, r) {
  stopifnot(is.matrix(Sigma), r >= 1, r <= nrow(Sigma))
  
  # Initialise
  S_hat <- Sigma
  diag(S_hat) <- 0
  
  # T <- 5 * log{ sigma_min(Sigma) / n }
  svals <- svd(Sigma, nu = 0, nv = 0)$d
  sigma_min <- min(svals)
  n <- nrow(Sigma)
  # Follow the algorithm exactly: no clipping, no epsilon.
  # If sigma_min <= 0, the algorithm is undefined; enforce the assumption.
  if (sigma_min <= 0) stop("H-PCA undefined: sigma_min(Sigma) <= 0.")
  T_real <- 5 * log(sigma_min / n)
  # The for-loop is over t ∈ {0} ∪ [T-1], i.e., run exactly floor(T_real) iterations.
  T <- as.integer(floor(T_real))
  
  if (T > 0) {
    for (t in seq_len(T)) {
      sv <- svd(S_hat)
      U_r <- sv$u[, seq_len(r), drop = FALSE]
      V_r <- sv$v[, seq_len(r), drop = FALSE]
      D_r <- sv$d[seq_len(r)]
      S_tilde <- U_r %*% (D_r * t(V_r))
      diag(S_hat) <- diag(S_tilde)
    }
  }
  # Output: top-r left singular vectors of S_hat^{(T)}
  sv_final <- svd(S_hat)
  sv_final$u[, seq_len(r), drop = FALSE]
}

## ============== Build Gram matrices =====================
# \mathcal M_1(\bar A)\mathcal M_1(\bar A)^\top and \mathcal M_3(\bar A)\mathcal M_3(\bar A)^\top
M1 <- M1_from_barA(barA)          # n x (n*L)
GZ <- M1 %*% t(M1)                # n x n

M3 <- M3_from_barA(barA)          # L x (n*n)
GW <- M3 %*% t(M3)                # L x L

## ============== Run H-PCA with ranks r and m exactly =====
r <- truth$Kbar    # this is your r in the display for U_Z
m <- truth$m       # this is m in the display for U_W

UZ_hat <- HPCA_exact(GZ, r = r)   # \widehat U_Z = H-PCA(M1 M1^T, r)
UW_hat <- HPCA_exact(GW, r = m)   # \widehat U_W = H-PCA(M3 M3^T, m)

###
### checking 
###
# choose the same ranks used in HPCA
r_z <- r          # or: r_z <- ncol(UZ_hat)
r_w <- m          # or: r_w <- ncol(UW_hat)


UZ_plain <- svd(GZ)$u[, seq_len(r_z), drop = FALSE]
UW_plain <- svd(GW)$u[, seq_len(r_w), drop = FALSE]

proj_err <- function(U, V) norm(U %*% t(U) - V %*% t(V), "F")
cat("Subspace dist  Z (HPCA vs PCA):", proj_err(UZ_hat, UZ_plain), "\n")
cat("Subspace dist  W (HPCA vs PCA):", proj_err(UW_hat, UW_plain), "\n")

# True global-community indicator (n x Kbar)
G_true <- matrix(0L, truth$n, truth$Kbar)
G_true[cbind(seq_len(truth$n), truth$g_true)] <- 1L
U_true_Z <- qr.Q(qr(G_true))  # orthonormal basis

# True layer-component one-hot (L x m)
W_true <- matrix(0L, truth$L, truth$m)
W_true[cbind(seq_len(truth$L), truth$c_labels)] <- 1L
U_true_W <- qr.Q(qr(W_true))

cat("Subspace dist Z (HPCA vs TRUE):", proj_err(UZ_hat, U_true_Z), "\n")
cat("Subspace dist W (HPCA vs TRUE):", proj_err(UW_hat, U_true_W), "\n")

stopifnot(all(dim(M1) == c(truth$n, truth$n * truth$L)))
stopifnot(all(dim(GZ) == c(truth$n, truth$n)))
stopifnot(all(dim(M3) == c(truth$L, truth$n * truth$n)))
stopifnot(all(dim(GW) == c(truth$L, truth$L)))
stopifnot(ncol(UZ_hat) == truth$Kbar, nrow(UZ_hat) == truth$n)
stopifnot(ncol(UW_hat) == truth$m,     nrow(UW_hat) == truth$L)


###
### STEP 2 — Recovery of global node memberships and layer labels
###

## Inputs from Step 1:
##   UZ_hat : n x r  (left singular matrix for nodes)
##   UW_hat : L x m  (left singular matrix for layers)
## Ranks:
Kbar <- if (exists("truth") && !is.null(truth$Kbar)) truth$Kbar else ncol(UZ_hat)  # \bar K
Mcomp <- if (exists("truth") && !is.null(truth$m))     truth$m     else ncol(UW_hat) # m

## ---- (a) Global node memberships via k-means on rows of \hat U_Z ----
set.seed(1)
km_Z <- kmeans(UZ_hat, centers = Kbar, nstart = 20)

# \widetilde U_Z: replace each row by its cluster centroid (Kbar distinct rows)
tilde_U_Z <- km_Z$centers[km_Z$cluster, , drop = FALSE]   # n x r, rows are one of Kbar centers

# Distinct row patterns \{\hat u^{(a)}\}_{a=1}^{\bar K}
u_hat <- km_Z$centers                                      # Kbar x r (each is \hat u^{(a)})

# Estimated global communities \widehat{\mathcal C}_a
C_labels <- km_Z$cluster                                   # in {1, ..., Kbar}
C_hat <- split(seq_len(nrow(UZ_hat)), C_labels)            # list: { \widehat{\mathcal C}_1, ..., \widehat{\mathcal C}_{\bar K} }

## ---- (b) Layer labels via k-means on rows of \hat U_W ----
set.seed(1)
km_W <- kmeans(UW_hat, centers = Mcomp, nstart = 20)

# \widetilde U_W: replace each row by its cluster centroid (m distinct rows)
tilde_U_W <- km_W$centers[km_W$cluster, , drop = FALSE]    # L x m

# For each layer \ell, \widehat w_\ell \in {1,...,m}
w_hat <- km_W$cluster

# Layer sets \widehat{\mathcal L}_j = { \ell : \widehat w_\ell = j }
L_hat <- split(seq_len(nrow(UW_hat)), w_hat)

## ---- Named outputs matching the text ----
# tilde_U_Z  ( = \widetilde U_Z ), u_hat ( = { \hat u^{(a)} } ), C_hat ( = { \widehat{\mathcal C}_a } )
# tilde_U_W  ( = \widetilde U_W ), w_hat ( = \{ \widehat w_\ell \} ),   L_hat ( = { \widehat{\mathcal L}_j } )

###
### checking step 2
###
# ARI needs mclust; permutation alignment needs clue
if (!requireNamespace("mclust", quietly = TRUE)) stop("Install 'mclust'")
if (!requireNamespace("clue",   quietly = TRUE)) stop("Install 'clue'")
library(mclust); library(clue)

## ---- Layers ----
ari_layers <- adjustedRandIndex(w_hat, truth$c_labels)
cat("ARI (layers):", round(ari_layers, 4), "\n")

tabL <- table(w_hat, truth$c_labels)         # confusion
P_L  <- solve_LSAP(max(tabL) - tabL)         # Hungarian alignment
misL <- 1 - sum(tabL[cbind(seq_len(nrow(tabL)), P_L)]) / length(w_hat)
cat("Miscluster rate (layers):", round(misL, 4), "\n")

## ---- Nodes (GLOBAL) ----
# true global labels from simulator (you already have truth$g_true in Option A)
ari_nodes <- adjustedRandIndex(C_labels, truth$g_true)
cat("ARI (nodes, GLOBAL):", round(ari_nodes, 4), "\n")

tabZ <- table(C_labels, truth$g_true)
P_Z  <- solve_LSAP(max(tabZ) - tabZ)
misZ <- 1 - sum(tabZ[cbind(seq_len(nrow(tabZ)), P_Z)]) / length(C_labels)
cat("Miscluster rate (nodes, GLOBAL):", round(misZ, 4), "\n")


# Distinct rows count
n_dist_rows_Z <- nrow(unique(tilde_U_Z))
stopifnot(n_dist_rows_Z == Kbar)

n_dist_rows_W <- nrow(unique(tilde_U_W))
stopifnot(n_dist_rows_W == Mcomp)

# Each row equals its assigned center (numerical tolerance)
recon_err_Z <- max(rowSums(abs(tilde_U_Z - km_Z$centers[C_labels, , drop=FALSE])))
recon_err_W <- max(rowSums(abs(tilde_U_W - km_W$centers[w_hat,   , drop=FALSE])))
cat("Max per-row deviation from centroid — Z:", signif(recon_err_Z, 3), "\n")
cat("Max per-row deviation from centroid — W:", signif(recon_err_W, 3), "\n")


if (!requireNamespace("cluster", quietly = TRUE)) stop("Install 'cluster'")
library(cluster)

silZ <- silhouette(C_labels, dist(UZ_hat))
silW <- silhouette(w_hat,   dist(UW_hat))
cat("Mean silhouette Z:", round(mean(silZ[, 3]), 3), "\n")
cat("Mean silhouette W:", round(mean(silW[, 3]), 3), "\n")
set.seed(1)
runs <- 10
labsZ <- matrix(NA_integer_, nrow = nrow(UZ_hat), ncol = runs)
labsW <- matrix(NA_integer_, nrow = nrow(UW_hat), ncol = runs)

for (r in 1:runs) {
  labsZ[, r] <- kmeans(UZ_hat, centers = Kbar, nstart = 1)$cluster
  labsW[, r] <- kmeans(UW_hat, centers = Mcomp, nstart = 1)$cluster
}

# Pairwise ARIs across runs (should be high)
ARI_mat_Z <- matrix(NA_real_, runs, runs)
for (i in 1:runs) for (j in 1:runs)
  ARI_mat_Z[i, j] <- adjustedRandIndex(labsZ[, i], labsZ[, j])

ARI_mat_W <- matrix(NA_real_, runs, runs)
for (i in 1:runs) for (j in 1:runs)
  ARI_mat_W[i, j] <- adjustedRandIndex(labsW[, i], labsW[, j])

cat("Median ARI across Z runs:", round(median(ARI_mat_Z[upper.tri(ARI_mat_Z)]), 3), "\n")
cat("Median ARI across W runs:", round(median(ARI_mat_W[upper.tri(ARI_mat_W)]), 3), "\n")
par(mfrow = c(1, 2))
plot(UW_hat[, 1], UW_hat[, 2], col = w_hat, pch = 19,
     main = "Layers: UW_hat (colored by \\hat w)")
if (!is.null(truth$c_labels))
  points(UW_hat[, 1], UW_hat[, 2], col = truth$c_labels, pch = 1, cex = 1.1)

plot(UZ_hat[, 1], UZ_hat[, 2], col = C_labels, pch = 19,
     main = "Nodes: UZ_hat (colored by \\hat C)")
if (!is.null(truth$g_true))
  points(UZ_hat[, 1], UZ_hat[, 2], col = truth$g_true, pch = 1, cex = 0.8)
par(mfrow = c(1, 1))


###
### STEP 3 — Recovery of local node memberships  (literal, with scoped checks)
###

m_hat        <- length(L_hat)
K_vec        <- truth$K_vec

Ahat_list    <- vector("list", m_hat)   # \widehat A^{(j)}
Uhat_local   <- vector("list", m_hat)   # \widehat U^{(j)}
Utilde_local <- vector("list", m_hat)   # \widetilde U^{(j)}
Clocal_hat   <- vector("list", m_hat)
labels_local <- vector("list", m_hat)
km_local     <- vector("list", m_hat)   # store the exact k-means fit per j

for (j in seq_len(m_hat)) {
  Kj   <- K_vec[j]
  Lset <- L_hat[[j]]
  stopifnot(length(Lset) > 0)
  
  # (1) Aggregate
  Ahat_j <- Reduce(`+`, lapply(Lset, function(ell) barA[,,ell])) / length(Lset)
  Ahat_list[[j]] <- Ahat_j
  
  # (2) Rank-K_j left singular matrix
  svj <- svd(Ahat_j, nu = Kj, nv = 0)
  Uj  <- svj$u[, seq_len(Kj), drop = FALSE]
  Uhat_local[[j]] <- Uj
  
  # (3) K_j-means on rows of Uj (NO normalization)
  set.seed(1)
  kmj <- kmeans(Uj, centers = Kj, nstart = 20)
  km_local[[j]] <- kmj  # keep the exact fit
  
  # (4) Build \tilde U^{(j)} literally from THIS kmj
  Utilde_local[[j]] <- kmj$centers[kmj$cluster, , drop = FALSE]
  labels_local[[j]] <- kmj$cluster
  Clocal_hat[[j]]   <- split(seq_len(nrow(Uj)), kmj$cluster)
  
  # (5) Sanity check IN-SCOPE against THIS kmj
  stopifnot(
    max(abs(Utilde_local[[j]] -
              kmj$centers[kmj$cluster, , drop = FALSE])) < 1e-8
  )
}


###
### checking step 3 
###

# Exactness checks (optional but harmless)
stopifnot(all(mapply(function(Uj, Kj) ncol(Uj) == Kj, Uhat_local, K_vec)))
stopifnot(all(mapply(function(Ut, Kj) nrow(unique(Ut)) == Kj, Utilde_local, K_vec)))

# Every row equals its assigned center (numerical tolerance ~ 1e-12 typical)
recon_err <- mapply(function(Ut, kmj) {
  max(abs(Ut - kmj$centers[kmj$cluster, , drop = FALSE]))
}, Utilde_local, km_local)
print(recon_err)  # should be ~ 0 (≤ 1e-12 to 1e-8)



check_aggr <- function(j, Ahat_list, barA, L_hat) {
  Lset <- L_hat[[j]]
  Abar_j2 <- Reduce(`+`, lapply(Lset, function(ell) barA[,,ell])) / length(Lset)
  max(abs(Abar_j2 - Ahat_list[[j]]))
}
sapply(seq_along(L_hat), check_aggr, Ahat_list=Ahat_list, barA=barA, L_hat=L_hat)
# should be (near) 0
stopifnot(all(mapply(function(Uj, Kj) ncol(Uj)==Kj, Uhat_local, truth$K_vec)))
stopifnot(all(mapply(function(Ut, Kj) nrow(unique(Ut))==Kj, Utilde_local, truth$K_vec)))



# Every row equals its assigned centroid (≈ 0 up to fp tolerance)
recon_err2 <- mapply(function(Ut, kmj) {
  max(abs(Ut - kmj$centers[kmj$cluster, , drop = FALSE]))
}, Utilde_local, km_local)

print(recon_err2)  # should be ~ 0


km_objective <- function(U, labs){
  ctrs <- rowsum(U, labs) / as.vector(table(labs))
  pred <- ctrs[labs, , drop=FALSE]
  sum((U - pred)^2)
}
obj_before <- mapply(function(U) km_objective(U, rep(1, nrow(U))), Uhat_local)
obj_after  <- mapply(km_objective, Uhat_local, labels_local)
cbind(before=obj_before, after=obj_after)   # after << before
if (requireNamespace("mclust", quietly=TRUE)) {
  library(mclust)
  ARI_local <- sapply(seq_along(labels_local), function(j){
    adjustedRandIndex(labels_local[[j]], max.col(truth$Z_list[[j]]))
  })
  print(round(ARI_local, 4))
}

proj_err <- function(U,V) norm(U%*%t(U) - V%*%t(V), "F")
U_true_local <- lapply(truth$Z_list, function(Z) qr.Q(qr(Z)))   # orthonormal span of Z
subspace_err <- mapply(proj_err, Uhat_local, U_true_local)
print(round(subspace_err, 4))
block_recon <- function(A, labs){
  k <- max(labs); n <- nrow(A)
  M <- matrix(0, k, k); sizes <- as.vector(table(labs))
  for(a in 1:k) for(b in 1:k){
    Ia <- which(labs==a); Ib <- which(labs==b)
    M[a,b] <- mean(A[Ia, Ib])
  }
  M[labs, labs]  # expand back to n x n
}
fit_err <- mapply(function(Aj, labs){ 
  norm(Aj - block_recon(Aj, labs), "F")/norm(Aj, "F")
}, Ahat_list, labels_local)
print(round(fit_err, 4))    # smaller is better
if (requireNamespace("cluster", quietly=TRUE)) {
  library(cluster)
  sil_means <- sapply(seq_along(labels_local), function(j){
    mean(silhouette(labels_local[[j]], dist(Uhat_local[[j]]))[,3])
  })
  print(round(sil_means, 3))
}
# Helper: L2 row-normalization (avoid divide-by-zero)
row_normalize <- function(X) {
  s <- sqrt(rowSums(X^2))
  s[s == 0] <- 1
  X / s
}

if (requireNamespace("mclust", quietly = TRUE)) {
  library(mclust)
  set.seed(1); R <- 10
  stability <- sapply(seq_along(labels_local), function(j){
    labsR <- replicate(
      R,
      kmeans(row_normalize(Uhat_local[[j]]),
             centers = truth$K_vec[j], nstart = 1)$cluster
    )
    median(sapply(1:R, function(a) adjustedRandIndex(labsR[,1], labsR[,a])))
  })
  print(round(stability, 3))  # closer to 1 is more stable
}





## --- 0) You already have: truth, sampler, C_hat, L_hat from Steps 0–2 ---

## Build S and denominators once from the global communities
build_S_and_denoms <- function(C_hat) {
  Kbar <- length(C_hat)
  n    <- sum(lengths(C_hat))
  S <- matrix(0L, n, Kbar); sizes <- integer(Kbar)
  for (a in seq_len(Kbar)) {
    S[C_hat[[a]], a] <- 1L; sizes[a] <- length(C_hat[[a]])
  }
  list(S = S, denom = outer(sizes, sizes, "*"))
}

make_reduced_series <- function(Tn, C_hat, L_hat, sampler, truth) {
  Kbar <- length(C_hat); m <- length(L_hat)
  Sd <- build_S_and_denoms(C_hat); S <- Sd$S; denom <- Sd$denom
  Abar_reduced <- array(0, dim = c(Kbar, Kbar, m, Tn))  # [a,b,j,t]
  
  for (t in 1:Tn) {
    for (j in 1:m) {
      Lset <- L_hat[[j]]
      block_sum <- matrix(0, Kbar, Kbar)
      for (ell in Lset) {
        A_tell <- sampler(t, ell, binary = TRUE)   # SAME realization as used in barA
        block_sum <- block_sum + (t(S) %*% A_tell %*% S)
      }
      block_sum <- block_sum / length(Lset)
      Abar_reduced[,,j,t] <- block_sum / denom
    }
  }
  Abar_reduced
}

Abar_reduced <- make_reduced_series(truth$T, C_hat, L_hat, sampler, truth)


## Abar_reduced is [Kbar, Kbar, m, T], entries in [0,1]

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


threshold_ratio <- c(0.0095, 0.8, 0.5, 0.9)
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

