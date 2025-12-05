library(dplyr)
library(magrittr)
library(lubridate)

# Helper to detect column type
get_col_types <- function(df) {
  sapply(df, function(x) {
    if (is.numeric(x)) return("numeric")
    if (is.factor(x) || is.character(x)) return("categorical")
    if (is.Date(x) || is.POSIXt(x)) return("date")
    return("other")
  })
}

# Main analysis function
analyze_data <- function(df) {
  col_types <- get_col_types(df)
  numeric_cols <- names(col_types[col_types == "numeric"])
  categorical_cols <- names(col_types[col_types == "categorical"])
  date_cols <- names(col_types[col_types == "date"])
  
  recommendations <- list()
  
  # Rule 1: 1 Numeric Variable (Histogram, Density)
  if (length(numeric_cols) >= 1) {
    for (col in numeric_cols) {
      recommendations[[length(recommendations) + 1]] <- list(
        rule_no = 1,
        chart_type = "Histogram",
        reasoning = paste("Single numeric variable:", col, "- Good for distribution analysis."),
        variables = list(x = col),
        code_snippet = paste0("ggplot(data, aes(x = ", col, ")) + geom_histogram(binwidth = 30, fill='skyblue', color='black') + theme_minimal()")
      )
      recommendations[[length(recommendations) + 1]] <- list(
        rule_no = 1,
        chart_type = "Density Plot",
        reasoning = paste("Single numeric variable:", col, "- Good for smooth distribution."),
        variables = list(x = col),
        code_snippet = paste0("ggplot(data, aes(x = ", col, ")) + geom_density(fill='skyblue', alpha=0.5) + theme_minimal()")
      )
    }
  }
  
  # Rule 2: 1 Numeric + 1 Categorical (Boxplot, Violin)
  if (length(numeric_cols) >= 1 && length(categorical_cols) >= 1) {
    for (num in numeric_cols) {
      for (cat in categorical_cols) {
        # Check if categorical has low cardinality (e.g., < 20) to be useful
        if (n_distinct(df[[cat]]) < 20) {
          recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 2,
            chart_type = "Boxplot",
            reasoning = paste("Numeric:", num, "vs Categorical:", cat),
            variables = list(x = cat, y = num),
            code_snippet = paste0("ggplot(data, aes(x = ", cat, ", y = ", num, ", fill = ", cat, ")) + geom_boxplot() + theme_minimal()")
          )
           recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 2,
            chart_type = "Violin Plot",
            reasoning = paste("Numeric:", num, "vs Categorical:", cat),
            variables = list(x = cat, y = num),
            code_snippet = paste0("ggplot(data, aes(x = ", cat, ", y = ", num, ", fill = ", cat, ")) + geom_violin() + theme_minimal()")
          )
        }
      }
    }
  }
  
  # Rule 3: 2 Numeric Variables (Scatter Plot)
  if (length(numeric_cols) >= 2) {
    combos <- combn(numeric_cols, 2, simplify = FALSE)
    for (combo in combos) {
      recommendations[[length(recommendations) + 1]] <- list(
        rule_no = 3,
        chart_type = "Scatter Plot",
        reasoning = paste("Relationship between", combo[1], "and", combo[2]),
        variables = list(x = combo[1], y = combo[2]),
        code_snippet = paste0("ggplot(data, aes(x = ", combo[1], ", y = ", combo[2], ")) + geom_point(color='blue', alpha=0.6) + theme_minimal()")
      )
    }
  }
  
  # Rule 4: 2 Numeric (Time/Ordered) -> Line Plot
  # Usually requires one variable to be time-like or sequential. 
  # If we have a Date column, use that as X.
  if (length(date_cols) >= 1 && length(numeric_cols) >= 1) {
    for (date_col in date_cols) {
      for (num in numeric_cols) {
        recommendations[[length(recommendations) + 1]] <- list(
          rule_no = 4,
          chart_type = "Line Plot",
          reasoning = paste("Time series:", date_col, "vs", num),
          variables = list(x = date_col, y = num),
          code_snippet = paste0("ggplot(data, aes(x = ", date_col, ", y = ", num, ")) + geom_line(color='darkblue') + theme_minimal()")
        )
      }
    }
  }
  
  # Rule 5: 1 Categorical (Bar Chart, Pie Chart)
  if (length(categorical_cols) >= 1) {
    for (cat in categorical_cols) {
       if (n_distinct(df[[cat]]) < 20) {
          recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 5,
            chart_type = "Bar Chart",
            reasoning = paste("Frequency of", cat),
            variables = list(x = cat),
            code_snippet = paste0("ggplot(data, aes(x = ", cat, ")) + geom_bar(fill='steelblue') + theme_minimal()")
          )
       }
    }
  }
  
  # Rule 6: 3 Numeric Variables (Bubble Chart)
  if (length(numeric_cols) >= 3) {
     combos <- combn(numeric_cols, 3, simplify = FALSE)
     # Limit to first few combinations to avoid explosion
     for (i in 1:min(length(combos), 5)) {
       combo <- combos[[i]]
       recommendations[[length(recommendations) + 1]] <- list(
         rule_no = 6,
         chart_type = "Bubble Chart",
         reasoning = paste("3 Numeric vars:", combo[1], combo[2], "size:", combo[3]),
         variables = list(x = combo[1], y = combo[2], size = combo[3]),
         code_snippet = paste0("ggplot(data, aes(x = ", combo[1], ", y = ", combo[2], ", size = ", combo[3], ")) + geom_point(alpha=0.5) + theme_minimal()")
       )
     }
  }
  
  # Rule 7: Multiple Numeric (Heatmap/Correlation)
  if (length(numeric_cols) >= 3) {
      recommendations[[length(recommendations) + 1]] <- list(
        rule_no = 7,
        chart_type = "Correlation Heatmap",
        reasoning = "Correlation between multiple numeric variables",
        variables = list(cols = numeric_cols),
        code_snippet = "library(ggcorrplot); corr <- cor(na.omit(data %>% select_if(is.numeric))); ggcorrplot(corr, lab = TRUE)"
      )
  }
  
  # Rule 8: 1 Categorical + 1 Numeric (Ridgeline)
  if (length(numeric_cols) >= 1 && length(categorical_cols) >= 1) {
      # Just take the first valid pair to save space
      cat <- categorical_cols[1]
      num <- numeric_cols[1]
      if (n_distinct(df[[cat]]) < 15) {
         recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 8,
            chart_type = "Ridgeline Plot",
            reasoning = paste("Density comparison of", num, "by", cat),
            variables = list(x = num, y = cat),
            code_snippet = paste0("library(ggridges); ggplot(data, aes(x = ", num, ", y = ", cat, ", fill = ", cat, ")) + geom_density_ridges() + theme_ridges()")
         )
      }
  }
  
  # Rule 9: 2 Numeric (Hexbin) - for large datasets
  if (nrow(df) > 1000 && length(numeric_cols) >= 2) {
      recommendations[[length(recommendations) + 1]] <- list(
        rule_no = 9,
        chart_type = "Hexbin Plot",
        reasoning = "Large dataset density visualization",
        variables = list(x = numeric_cols[1], y = numeric_cols[2]),
        code_snippet = paste0("ggplot(data, aes(x = ", numeric_cols[1], ", y = ", numeric_cols[2], ")) + geom_hex() + theme_minimal()")
      )
  }
  
  # Rule 10: 1 Categorical (Pie Chart)
  if (length(categorical_cols) >= 1) {
    for (cat in categorical_cols) {
       if (n_distinct(df[[cat]]) < 10) {
          recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 10,
            chart_type = "Pie Chart",
            reasoning = paste("Proportion of", cat),
            variables = list(x = cat),
            code_snippet = paste0("ggplot(data, aes(x = '', fill = ", cat, ")) + geom_bar(width = 1) + coord_polar('y', start = 0) + theme_void()")
          )
       }
    }
  }

  # Rule 11: 1 Categorical (Donut Chart)
  if (length(categorical_cols) >= 1) {
    for (cat in categorical_cols) {
       if (n_distinct(df[[cat]]) < 10) {
          recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 11,
            chart_type = "Donut Chart",
            reasoning = paste("Proportion of", cat),
            variables = list(x = cat),
            code_snippet = paste0("ggplot(data, aes(x = 2, fill = ", cat, ")) + geom_bar(width = 1) + coord_polar('y', start = 0) + xlim(0.5, 2.5) + theme_void()")
          )
       }
    }
  }

  # Rule 12: 1 Date + 1 Numeric (Area Chart)
  if (length(date_cols) >= 1 && length(numeric_cols) >= 1) {
    for (date_col in date_cols) {
      for (num in numeric_cols) {
        recommendations[[length(recommendations) + 1]] <- list(
          rule_no = 12,
          chart_type = "Area Chart",
          reasoning = paste("Evolution of", num, "over", date_col),
          variables = list(x = date_col, y = num),
          code_snippet = paste0("ggplot(data, aes(x = ", date_col, ", y = ", num, ")) + geom_area(fill='lightblue', alpha=0.5) + geom_line(color='blue') + theme_minimal()")
        )
      }
    }
  }

  # Rule 13: 2 Categorical (Stacked Bar)
  if (length(categorical_cols) >= 2) {
      cat1 <- categorical_cols[1]
      cat2 <- categorical_cols[2]
      if (n_distinct(df[[cat1]]) < 15 && n_distinct(df[[cat2]]) < 10) {
         recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 13,
            chart_type = "Stacked Bar Chart",
            reasoning = paste("Composition of", cat1, "by", cat2),
            variables = list(x = cat1, fill = cat2),
            code_snippet = paste0("ggplot(data, aes(x = ", cat1, ", fill = ", cat2, ")) + geom_bar(position='stack') + theme_minimal()")
         )
      }
  }

  # Rule 14: 1 Numeric + 1 Categorical (Jitter Plot)
  if (length(numeric_cols) >= 1 && length(categorical_cols) >= 1) {
    for (num in numeric_cols) {
      for (cat in categorical_cols) {
        if (n_distinct(df[[cat]]) < 20) {
          recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 14,
            chart_type = "Jitter Plot",
            reasoning = paste("Distribution of", num, "by", cat),
            variables = list(x = cat, y = num),
            code_snippet = paste0("ggplot(data, aes(x = ", cat, ", y = ", num, ", color = ", cat, ")) + geom_jitter(width=0.2) + theme_minimal()")
          )
        }
      }
    }
  }

  # Rule 15: 1 Categorical + 1 Numeric (Treemap)
  if (length(categorical_cols) >= 1 && length(numeric_cols) >= 1) {
      cat <- categorical_cols[1]
      num <- numeric_cols[1]
      if (n_distinct(df[[cat]]) > 2 && n_distinct(df[[cat]]) < 50) {
          recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 15,
            chart_type = "Treemap",
            reasoning = paste("Hierarchical view of", num, "by", cat),
            variables = list(group = cat, size = num),
            code_snippet = paste0("library(treemap); treemap(data, index='", cat, "', vSize='", num, "', type='index', title='')")
          )
      }
  }

  # Rule 16: 2 Categorical (Grouped Bar, Heatmap)
  if (length(categorical_cols) >= 2) {
      cat1 <- categorical_cols[1]
      cat2 <- categorical_cols[2]
      if (n_distinct(df[[cat1]]) < 10 && n_distinct(df[[cat2]]) < 10) {
         recommendations[[length(recommendations) + 1]] <- list(
            rule_no = 16,
            chart_type = "Grouped Bar Chart",
            reasoning = paste("Counts of", cat1, "grouped by", cat2),
            variables = list(x = cat1, fill = cat2),
            code_snippet = paste0("ggplot(data, aes(x = ", cat1, ", fill = ", cat2, ")) + geom_bar(position='dodge') + theme_minimal()")
         )
      }
  }

  return(recommendations)
}
