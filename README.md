# R-Visualizer Agent 📊

**R-Visualizer Agent** is a powerful, agentic business intelligence (BI) tool that automates data visualization using the statistical power of **R (ggplot2)** and the modern interactivity of **React**.

Upload your dataset (CSV/Excel), and our AI agent analyzes the data structure to recommend and generate the most effective visualizations automatically.

![Project Screenshot](https://via.placeholder.com/800x450?text=R-Visualizer+Agent+Screenshot)

## 🚀 Features

*   **Agentic Data Analysis:** Automatically detects variable types (numeric, categorical, date) and suggests appropriate charts.
*   **15+ Chart Types Supported:**
    *   Basic: Histogram, Bar, Line, Scatter, Boxplot
    *   Advanced: Violin, Density, Ridgeline, Hexbin, Heatmap
    *   Composition: Pie, Donut, Stacked Bar, Treemap, Area
*   **R & ggplot2 Engine:** Leverages the industry-standard R plotting library for publication-quality graphics.
*   **Modern UI/UX:**
    *   Single-Page Application (SPA) feel with smooth transitions.
    *   Glassmorphism design with premium gradients.
    *   Interactive chart previews and downloads.
*   **Dockerized:** Fully containerized setup for easy deployment.

## 🛠️ Tech Stack

*   **Frontend:** React, Vite, Tailwind CSS, Lucide React
*   **Backend:** R, Plumber API, dplyr, ggplot2
*   **Containerization:** Docker, Docker Compose

## 📦 Installation & Setup

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/YOUR_USERNAME/r-visualizer-agent.git
    cd r-visualizer-agent
    ```

2.  **Run with Docker Compose:**
    ```bash
    docker compose up --build
    ```

3.  **Access the Application:**
    *   Frontend: `http://localhost:5173`
    *   Backend API: `http://localhost:8000`

## 📂 Project Structure

```
r-visualizer-agent/
├── backend/            # R Plumber API & Logic
│   ├── api.R          # API Endpoints
│   ├── logic.R        # Analysis & Chart Generation Rules
│   └── Dockerfile
├── frontend/           # React Application
│   ├── src/           # Components & Pages
│   └── Dockerfile
└── docker-compose.yml  # Orchestration
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License.
