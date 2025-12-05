FROM rstudio/plumber

# Install system dependencies for R packages
RUN apt-get update -qq && apt-get install -y \
  libssl-dev \
  libcurl4-gnutls-dev \
  libxml2-dev \
  libcairo2-dev \
  libxt-dev \
  libssh2-1-dev

# Install R packages
RUN R -e "install.packages(c('ggplot2', 'dplyr', 'magrittr', 'jsonlite', 'readr', 'readxl', 'ggridges', 'treemap', 'ggcorrplot', 'hexbin', 'tidyr', 'lubridate'), repos='https://cloud.r-project.org/')"

# Copy backend code
COPY . /app
WORKDIR /app

# Expose port
EXPOSE 8000

# Run API
ENTRYPOINT ["R", "-e", "pr <- plumber::plumb('api.R'); pr$run(host='0.0.0.0', port=8000)"]
