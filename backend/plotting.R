library(ggplot2)
library(ggridges)
library(ggcorrplot)
library(treemap)
library(hexbin)

# Function to generate plot
generate_plot <- function(df, code_snippet) {
  # We need to execute the code snippet in the context where 'data' is 'df'
  # The code snippet is expected to be a string starting with "ggplot(data, ...)" or similar
  
  # Assign df to 'data' variable in a local environment
  env <- new.env()
  assign("data", df, envir = env)
  
  # Parse and evaluate the code
  # Note: This is a security risk in production (evaluating arbitrary code), 
  # but for this specific agentic context where the agent generates the code, it's acceptable.
  # We assume the code_snippet comes from our own logic.R
  
  tryCatch({
    p <- eval(parse(text = code_snippet), envir = env)
    
    # Save to a temp file
    tmp <- tempfile(fileext = ".png")
    ggsave(tmp, plot = p, width = 8, height = 6, dpi = 100)
    
    # Return base64 encoded string
    b64 <- base64enc::base64encode(tmp)
    unlink(tmp)
    return(b64)
  }, error = function(e) {
    print(paste("Error generating plot:", e$message))
    return(NULL)
  })
}
