getPowerSet<- function(set, specificVar = NULL) {
  n <- length(set)
  power_set <- list()
  count <- 0
  
  # There are 2^n subsets for a set of size n
  num_subsets <- 2^n
  
  for (i in 0:(num_subsets - 1)) {
    # Deciding which elements are included based on binary representation
    binary_rep <- as.logical(intToBits(i)[1:n])
    subset <- set[binary_rep]
    count <- count + 1
    power_set[[count]] <- subset
  }
  return(power_set[2:length(power_set)])
}

# Example to use subsets for referencing dataframe columns
# set <- c("a", "b", "c")
# power_set <- getPowerSet(set)
# 
# # Assuming 'df' is your dataframe
# # Example dataframe
# df <- data.frame(a = 1:3, b = 4:6, c = 7:9)
# 
# # Example to use first subset to select columns from dataframe
# print(df[, power_set[[2]]])


