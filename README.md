# IT Operations & Project Risk Intelligence Platform

![Status](https://img.shields.io/badge/Status-Sprint%201%20(In%20Progress)-F871C1?labelColor=040B2D)
![Database](https://img.shields.io/badge/PostgreSQL-OLTP%20%7C%20OLAP-040B2D?logo=postgresql&logoColor=white&labelColor=D4553E)
![Backend](https://img.shields.io/badge/Python-FastAPI-FFB06B?logo=fastapi&logoColor=040B2D&labelColor=040B2D)
![DevOps](https://img.shields.io/badge/Docker-Compose-D4553E?logo=docker&logoColor=white&labelColor=040B2D)
![BI](https://img.shields.io/badge/Power%20BI-Executive%20Dashboard-F871C1?logo=powerbi&logoColor=040B2D&labelColor=040B2D)

An end-to-end, containerized platform designed to ingest IT project and incident data, predict **sprint delays** and **SLA breaches** using Machine Learning, and automate executive status reporting.

![alt text](image.png)

## > Overview & Business Problem

Currently, the IT industry is evolving so fast that organizations collect massive amounts of data without using it with a clear purpose. IT teams are overwhelmed with information and tasks, making it easy for them to burn out or miss critical details along the way.

**This project was created to help teams stay organized, gain visibility, and minimize operational risks throughout a project's lifecycle.**

### >> What Makes This Project Different
It integrates four core pillars of software engineering in a single deliverable:
- **Software Architecture:** Modular, containerized stack orchestrated with Docker Compose (FastAPI + ETL Worker + ML Engine).
- **Databases (OLTP & OLAP):** Normalized PostgreSQL transactional schema + Star Schema Data Mart for analytics.
- **Data Science & AI:** Predictive models (Scikit-learn) for sprint delay/MTTR forecasting + LLM-powered weekly status reports.
- **Technical Project Management:** Managed end-to-end in Jira (Scrum) and documented in English via a public Notion Wiki.


![alt text](image.png)

## > Live Documentation (Notion Wiki)

Explore the full **Project Charter, Risk Matrix, Architecture Decisions, and Sprint Logs** in my public Notion workspace:
**[View Project Wiki on Notion](https://talented-castanet-4d1.notion.site/IT-Operations-Project-Risk-Intelligence-Platform-4448c8d7d22280a49fdcca4399fafc39?source=copy_link)**



![alt text](image.png)


## > 8-Week Roadmap (4 Sprints)

| Sprint | Focus | Key Deliverables | Status |
| :--- | :--- | :--- | :--- |
| **Sprint 1 (Weeks 1–2)** | Foundations & DB Design | PostgreSQL OLTP schema, ERD diagram, ADR-001, Notion Wiki & Jira Backlog | 🟡 In Progress |
| **Sprint 2 (Weeks 3–4)** | Containers, API & ETL | Docker Compose setup, FastAPI REST endpoints & automated Python ETL pipeline | ⚪ Planned |
| **Sprint 3 (Weeks 5–6)** | Data Science & ML | OLAP Star Schema, EDA notebook, Scikit-learn risk models & analytical SQL | ⚪ Planned |
| **Sprint 4 (Weeks 7–8)** | BI, AI Reporter & Closeout | Power BI Executive Dashboard, LLM Status Report generator & final demo video | ⚪ Planned |


![alt text](image.png)

## > Sprint 1: Database Architecture (OLTP)

The operational database is modeled in **PostgreSQL (3NF)** with 7 core tables (`teams`, `members`, `projects`, `sprints`, `tasks_issues`, `incidents`, `status_history`) to ensure data integrity and track full state transitions for accurate **Cycle Time**, **Lead Time**, and **SLA** metrics.

![OLTP Entity Relationship Diagram](docs/oltp_ER_diagram.png)

Key technical decisions (using `SERIAL` for MVP, `CHECK` constraints over rigid `ENUM` types, and `TIMESTAMPTZ` for time-zone safety) are documented in:
- [`docs/adr/001-postgresql-oltp-design.md`](docs/adr/001-postgresql-oltp-design.md)

![alt text](image.png)

## > Repository Structure (Sprint 1)

```text
it-risk-intelligence-platform/
├── docs/
│   ├── oltp_erd.png                          # Entity-Relationship Diagram (dbdiagram.io)
│   └── adr/
│       └── 001-postgresql-oltp-design.md     # Architecture Decision Record (SQL design)
├── sql/
│   └── oltp_schema.sql                       # PostgreSQL DDL script (tables, constraints & indexes)
└── README.md                                 # Project overview & roadmap
```

__(Additional folders such as docker/, src/api/, src/data_pipeline/, src/ml_engine/, and bi_dashboards/ will be added progressively in Sprints 2–4.)__

![alt text](image.png)


## > Local Setup & Security Best Practices

To prevent exposing credentials in version control, **no secrets or passwords are hardcoded** in `docker-compose.yml`. All sensitive variables are isolated in a local `.env` file excluded via `.gitignore`.

1. Copy the environment template
   ```bash
        cp .env.example .env

![alt text](image.png)

## > Tech Stack
Current Foundation: Python (Pandas, Matplotlib), SQL, PostgreSQL, Java, Power BI, Git/GitHub, Notion.

Mastering in this Project: FastAPI, Docker & Docker Compose, OLAP Star Schema, Scikit-learn, LLM Reporting, Jira (Scrum), Business English.

![alt text](image.png)

## > Author
__Maria del Rosario Coronado__

Systems Engineering Student — UNICEN (Tandil, Argentina)

Targeting roles in Technical Project Management (TPM), IT Project Coordination, and Data Analytics.

GitHub: @mdelrosariocoronado

**Notion Wiki:** IT Operations & Project Risk Intelligence Platform
**[View Project Wiki on Notion](https://talented-castanet-4d1.notion.site/IT-Operations-Project-Risk-Intelligence-Platform-4448c8d7d22280a49fdcca4399fafc39?source=copy_link)**


**LinkedIn:** [Maria del Rosario Coronado](https://www.linkedin.com/in/m-del-rosario-coronado/)

