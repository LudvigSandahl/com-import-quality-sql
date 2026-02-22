-- 03_reports.sql
-- Purpose: Generate reports on data quality and cleaned contacts
-- Dialect: SQLite

-- Report 1: Summary of all quality issues found
select
  issue_type,
  severity,
  count(*) as issue_count
from quality_issues
group by issue_type, severity
order by
  case severity when 'error' then 1 when 'warning' then 2 else 9 end,
  issue_count desc;

-- Report 2: Contacts with errors (must fix before use)
select
  c.id,
  c.first_name,
  c.last_name,
  c.email,
  c.company,
  group_concat(qi.issue_type || ': ' || qi.issue_description, ' | ') as issues
from contacts c
join quality_issues qi
  on qi.contact_id = c.id
where qi.severity = 'error'
group by
  c.id, c.first_name, c.last_name, c.email, c.company
order by c.id;

-- Report 3: Contacts with warnings (review before use)
select
  c.id,
  c.first_name,
  c.last_name,
  c.email,
  group_concat(qi.issue_type || ': ' || qi.issue_description, ' | ') as warnings
from contacts c
join quality_issues qi
  on qi.contact_id = c.id
where qi.severity = 'warning'
group by
  c.id, c.first_name, c.last_name, c.email
order by c.id;

-- Report 4: Clean contacts (no issues)
select
  c.id,
  c.first_name,
  c.last_name,
  c.email,
  c.company,
  c.title,
  c.source
from contacts c
where not exists (
  select 1
  from quality_issues qi
  where qi.contact_id = c.id
)
order by c.id;

-- Report 5: Data quality scorecard
select
  (select count(*) from contacts) as total_contacts,
  (select count(distinct contact_id) from quality_issues where severity = 'error') as contacts_with_errors,
  (select count(distinct contact_id) from quality_issues where severity = 'warning') as contacts_with_warnings,
  (select count(*) from contacts c where not exists (select 1 from quality_issues qi where qi.contact_id = c.id)) as clean_contacts,
  case
    when (select count(*) from contacts) = 0 then 0.0
    else round(
      100.0
      * (select count(*) from contacts c where not exists (select 1 from quality_issues qi where qi.contact_id = c.id))
      / (select count(*) from contacts),
      1
    )
  end as percent_clean;