-- 01_schema.sql

-- Raw import table
create table if not exists contacts_raw (
  first_name text,
  last_name  text,
  email      text,
  company    text,
  title      text,
  source     text
);

-- clean contacts table
create table if not exists contacts (
  id integer primary key autoincrement,
  first_name text,
  last_name  text,
  email      text,
  company    text,
  title      text,
  source     text,
  created_at timestamp default current_timestamp
);

-- Quality issues
create table if not exists quality_issues (
  id integer primary key autoincrement,
  contact_id integer not null,
  issue_type text not null,
  issue_description text,
  severity text not null check (severity in ('error', 'warning')),
  created_at timestamp default current_timestamp,
  foreign key (contact_id) references contacts(id) on delete cascade
);

-- Audit log
create table if not exists audit_log (
  id integer primary key autoincrement,
  table_name text not null,
  action text not null, -- 'insert', 'update', 'delete'
  row_count integer not null,
  executed_at timestamp default current_timestamp,
  notes text
);

-- Helpful indexes for reports / joins
create index if not exists idx_quality_issues_contact_id on quality_issues(contact_id);
create index if not exists idx_quality_issues_severity on quality_issues(severity);
create index if not exists idx_quality_issues_type_severity on quality_issues(issue_type, severity);

-- Helpful index for duplicate checks / lookups
create index if not exists idx_contacts_email on contacts(email);