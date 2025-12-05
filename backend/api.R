# api.R
library(plumber)
library(jsonlite)
library(readr)
library(readxl)
library(base64enc)

source("logic.R")
source("plotting.R")

#* @apiTitle R-Visualizer API
#* @apiDescription API for analyzing data and generating ggplot2 charts.

#* Enable CORS
#* @filter cors
function(res) {
  res$setHeader("Access-Control-Allow-Origin", "*")
  res$setHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS")
  res$setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization")
  plumber::forward()
}

#* Handle OPTIONS requests
#* @options /upload
#* @options /plot
function() {}

#* Analyze uploaded dataset
#* @param file:file The uploaded file (CSV or Excel)
#* @parser multi
#* @post /upload
function(req, res) {
  print("--- UPLOAD REQUEST RECEIVED ---")
  print(paste("Content-Type:", req$HTTP_CONTENT_TYPE))
  print("req$files:")
  print(str(req$files))
  print("req$body names:")
  print(names(req$body))
  print("req$args names:")
  print(names(req$args))

  # Check if file is present
  uploaded_file <- NULL
  
  if (!is.null(req$files) && !is.null(req$files$file)) {
    uploaded_file <- req$files$file
  } else if (!is.null(req$body) && !is.null(req$body$file)) {
    print("Found file in req$body, using that.")
    print(str(req$body$file))
    uploaded_file <- req$body$file
  }

  if (is.null(uploaded_file)) {
    print("ERROR: Could not find file in req$files or req$body")
    res$status <- 400
    return(list(error = "No file uploaded"))
  }
  
  # Handle case where uploaded_file might be a list of lists (if multiple files, though we expect one)
  # Or if it's directly the file object.
  # Plumber multipart usually gives a list with 'name', 'datapath', 'type', etc.
  
  if (is.list(uploaded_file)) {
      if (!is.null(uploaded_file$datapath)) {
          # Case 1: Standard Plumber file object (on disk)
          file_path <- uploaded_file$datapath
          file_name <- uploaded_file$name
      } else if (!is.null(uploaded_file$value) && !is.null(uploaded_file$filename)) {
          # Case 2: Raw content in memory (req$body$file structure seen in logs)
          print("File received as raw content in memory. Writing to temp file.")
          file_name <- uploaded_file$filename
          file_path <- file.path(tempdir(), file_name)
          writeBin(uploaded_file$value, file_path)
      } else if (length(uploaded_file) > 0 && is.list(uploaded_file[[1]]) && !is.null(uploaded_file[[1]]$datapath)) {
          # Case 3: Nested list (take first element)
          print("File is inside a nested list, extracting first element.")
          file_path <- uploaded_file[[1]]$datapath
          file_name <- uploaded_file[[1]]$name
      } else {
          print("uploaded_file structure unknown (deep check):")
          print(str(uploaded_file))
          res$status <- 400
          return(list(error = "Invalid file structure received"))
      }
  } else {
      # Fallback/Debug
      print("uploaded_file is not a list:")
      print(str(uploaded_file))
      res$status <- 400
      return(list(error = "Invalid file structure received"))
  }
  
  # Read file
  df <- tryCatch({
    if (grepl("\\.csv$", file_name, ignore.case = TRUE)) {
      read_csv(file_path, show_col_types = FALSE)
    } else if (grepl("\\.xlsx?$", file_name, ignore.case = TRUE)) {
      read_excel(file_path)
    } else {
      stop("Unsupported file format")
    }
  }, error = function(e) {
    return(NULL)
  })
  
  if (is.null(df)) {
    res$status <- 400
    return(list(error = "Could not read file. Please upload CSV or Excel."))
  }
  
  # Analyze data
  recommendations <- tryCatch({
    analyze_data(df)
  }, error = function(e) {
    return(NULL)
  })

  if (is.null(recommendations)) {
    res$status <- 400
    return(list(error = "Data analysis failed. Please check your data format."))
  }
  
  # Convert data to list of lists (records) for JSON preview (limit to 5 rows)
  preview <- head(df, 5)
  
  # We need to serialize the dataframe to be able to plot it later without re-uploading?
  # For simplicity in this stateless API, we might ask the user to re-send data or 
  # we could cache it. 
  # BETTER APPROACH: Return the recommendations. When generating plot, 
  # the frontend sends the data back OR we temporarily save it.
  # Given the "Agent" context, let's save it to a temp file and return an ID.
  
  dataset_id <- paste0(sample(c(letters, 0:9), 10, replace=TRUE), collapse="")
  saveRDS(df, file.path(tempdir(), paste0(dataset_id, ".rds")))
  
  return(list(
    dataset_id = dataset_id,
    columns = names(df),
    preview = preview,
    recommendations = recommendations
  ))
}

#* Generate a plot
#* @param dataset_id The ID returned from /upload
#* @param code_snippet The R code to execute
#* @post /plot
function(req, res, dataset_id, code_snippet) {
  file_path <- file.path(tempdir(), paste0(dataset_id, ".rds"))
  
  if (!file.exists(file_path)) {
    res$status <- 404
    return(list(error = "Dataset not found or expired"))
  }
  
  df <- readRDS(file_path)
  
  # Generate plot
  b64_image <- generate_plot(df, code_snippet)
  
  if (is.null(b64_image)) {
    res$status <- 500
    return(list(error = "Failed to generate plot"))
  }
  
  return(list(image = b64_image))
}
