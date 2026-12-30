
-- IT Operations & Project Risk Intelligence Platform
-- OLTP Relational Schema (PostgreSQL) - Sprint 1


-- TEAMS & MEMBERS (Organizational Structure)
CREATE TABLE teams (
    team_id     SERIAL PRIMARY KEY,
    team_name   VARCHAR(100) NOT NULL UNIQUE,
    lead_id     INT, -- Linked later via ALTER TABLE to avoid circular reference
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE members (
    member_id   SERIAL PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    role        VARCHAR(60) NOT NULL, -- e.g., 'Developer', 'QA', 'Tech Lead', 'PM'
    seniority   VARCHAR(20) NOT NULL CHECK (seniority IN ('Junior', 'Semi-Senior', 'Senior', 'Lead')),
    team_id     INT REFERENCES teams(team_id) ON DELETE SET NULL,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Resolve circular relationship: team lead is a member
ALTER TABLE teams
    ADD CONSTRAINT fk_teams_lead
    FOREIGN KEY (lead_id) REFERENCES members(member_id) ON DELETE SET NULL;


--  PROJECTS & SPRINTS (Agile Planning Layer)
CREATE TABLE projects (
    project_id      SERIAL PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    client          VARCHAR(120) NOT NULL,
    methodology     VARCHAR(30) NOT NULL CHECK (methodology IN ('Scrum', 'Kanban', 'Hybrid')),
    status          VARCHAR(30) NOT NULL CHECK (status IN ('Planning', 'Active', 'On Hold', 'Completed', 'Cancelled')),
    start_date      DATE NOT NULL,
    target_end_date DATE NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (target_end_date >= start_date)
);

CREATE TABLE sprints (
    sprint_id            SERIAL PRIMARY KEY,
    project_id           INT NOT NULL REFERENCES projects(project_id) ON DELETE CASCADE,
    sprint_name          VARCHAR(80) NOT NULL,
    planned_story_points INT NOT NULL DEFAULT 0 CHECK (planned_story_points >= 0),
    velocity_target      INT NOT NULL DEFAULT 0 CHECK (velocity_target >= 0),
    start_date           DATE NOT NULL,
    end_date             DATE NOT NULL,
    state                VARCHAR(20) NOT NULL CHECK (state IN ('Planned', 'Active', 'Closed')),
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (end_date > start_date)
);


--  TASKS / ISSUES & INCIDENTS (Operational Execution)
CREATE TABLE tasks_issues (
    task_id       SERIAL PRIMARY KEY,
    sprint_id     INT REFERENCES sprints(sprint_id) ON DELETE SET NULL, -- NULL if still in Backlog
    assignee_id   INT REFERENCES members(member_id) ON DELETE SET NULL,
    title         VARCHAR(200) NOT NULL,
    issue_type    VARCHAR(30) NOT NULL CHECK (issue_type IN ('Story', 'Task', 'Bug', 'Tech Debt')),
    story_points  INT CHECK (story_points IN (1, 2, 3, 5, 8, 13, 21)), -- Fibonacci scale
    priority      VARCHAR(20) NOT NULL CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),
    status        VARCHAR(30) NOT NULL CHECK (status IN ('Backlog', 'To Do', 'In Progress', 'Blocked', 'In Review', 'Done')),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at     TIMESTAMPTZ
);

CREATE TABLE incidents (
    incident_id      SERIAL PRIMARY KEY,
    project_id       INT NOT NULL REFERENCES projects(project_id) ON DELETE CASCADE,
    assignee_id      INT REFERENCES members(member_id) ON DELETE SET NULL,
    title            VARCHAR(200) NOT NULL,
    severity         VARCHAR(20) NOT NULL CHECK (severity IN ('SEV1', 'SEV2', 'SEV3', 'SEV4')),
    priority         VARCHAR(20) NOT NULL CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),
    sla_target_hours NUMERIC(6, 2) NOT NULL CHECK (sla_target_hours > 0),
    status           VARCHAR(30) NOT NULL CHECK (status IN ('Open', 'Investigating', 'Mitigated', 'Resolved', 'Closed')),
    reported_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at      TIMESTAMPTZ
);


--  STATUS HISTORY (Audit Trail for Cycle Time, Lead Time & ML Features)
CREATE TABLE status_history (
    history_id   SERIAL PRIMARY KEY,
    entity_type  VARCHAR(20) NOT NULL CHECK (entity_type IN ('task', 'incident')),
    entity_id    INT NOT NULL,
    old_status   VARCHAR(30),
    new_status   VARCHAR(30) NOT NULL,
    changed_by   INT REFERENCES members(member_id) ON DELETE SET NULL,
    changed_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


--  INDEXES (Performance for Foreign Keys & Time-Series Queries)
CREATE INDEX idx_members_team ON members(team_id);
CREATE INDEX idx_sprints_project ON sprints(project_id);
CREATE INDEX idx_tasks_sprint ON tasks_issues(sprint_id);
CREATE INDEX idx_tasks_assignee ON tasks_issues(assignee_id);
CREATE INDEX idx_tasks_status ON tasks_issues(status);
CREATE INDEX idx_incidents_project ON incidents(project_id);
CREATE INDEX idx_incidents_reported ON incidents(reported_at);
CREATE INDEX idx_history_entity ON status_history(entity_type, entity_id);