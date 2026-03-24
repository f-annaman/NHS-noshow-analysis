# NHS Appointment No-Show & Wait Time Analysis

## Project Overview
Analysis of **2,800 healthcare appointments** to identify patterns in patient no-shows and waiting times across five departments. Built using **PostgreSQL** and **Python**.

## Key Findings

| Question | Finding |
|----------|---------|
| Overall no-show rate | **23.07%** — nearly 1 in 4 patients did not attend |
| Highest no-show department | **Dermatology (24.51%)**, closely followed by Orthopedics (24.35%) |
| Reminder impact | Marginal difference — reminders alone are not enough (22.92% vs 23.23%) |
| Previous no-shows effect | Patients with a history of no-shows are more likely to miss again |
| Highest wait time department | **Cardiology** — avg. 93 minutes |
| New vs Follow-up appointments | Follow-up appointments have a slightly higher no-show rate (23.40% vs 22.73%) |
| Age group with most no-shows | **35–49 year olds (24.25%)** |

## Recommendations
- **Target high-risk patients** (35–49 age group, 4+ previous no-shows) with stronger interventions beyond a single reminder
- **Review Dermatology & Orthopedics** scheduling — highest no-show rates suggest over-booking or access issues
- **Address Cardiology wait times** — 93-minute average could be driving dissatisfaction and cancellations

## Dataset
- **Records:** 2,800 appointments (Jan–Apr 2024)
- **Departments:** Cardiology, Dermatology, General Medicine, Orthopedics, Pediatrics
- **Fields:** patient age, gender, department, appointment type, scheduled hour, wait time, reminder sent, previous no-shows, appointment status

## Tech Stack
| Tool | Purpose |
|------|---------|
| PostgreSQL 18 | Database storage and SQL querying |
| Python 3 | Data loading, analysis, visualisation |
| pandas | Data manipulation |
| matplotlib / seaborn | Charts and visualisations |
| Jupyter Notebook | Interactive analysis environment |
| psycopg2 | Python–PostgreSQL connector |

## Project Structure
```
nhs-noshow-analysis/
├── data/               ← raw CSV dataset
├── sql/queries.sql     ← all SQL queries (PostgreSQL)
├── notebooks/          ← Jupyter notebook with full analysis + charts
├── requirements.txt    ← Python dependencies
└── README.md
```

## How to Run
```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/nhs-noshow-analysis.git
cd nhs-noshow-analysis

# 2. Create and activate virtual environment
python3 -m venv venv
source venv/bin/activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Start PostgreSQL and create database
brew services start postgresql@18
createdb nhs_analysis

# 5. Launch Jupyter
jupyter notebook

# 6. Open notebooks/analysis.ipynb and run all cells
```

---
*Portfolio project demonstrating SQL querying, Python data analysis, and data visualisation skills.*
