-- 02_transform.sql
-- Goal:
-- 1) Load normalized contacts from raw table
-- 2) Generate data quality issues



-- Step 1: Insert cleaned contacts from raw data
-- Normalize:
-- - trim whitespace
-- - lower(email)
-- - convert empty strings to NULL via nullif(..., '')
insert into contacts (first_name, last_name, email, company, title, source)
select
  nullif(trim(first_name), '') as first_name,
  nullif(trim(last_name), '')  as last_name,
  nullif(lower(trim(email)), '') as email,
  nullif(trim(company), '')    as company,
  nullif(trim(title), '')      as title,
  nullif(trim(source), '')     as source
from contacts_raw;

-- -----------------------
-- Data Quality Checks
-- -----------------------

-- Step 2: Missing email (error)
insert into quality_issues (contact_id, issue_type, issue_description, severity)
select
  id,
  'missing_email',
  'Email is missing',
  'error'
from contacts
where email is null;

-- Step 3: Missing first name (warning)
insert into quality_issues (contact_id, issue_type, issue_description, severity)
select
  id,
  'missing_first_name',
  'First name is missing',
  'warning'
from contacts
where first_name is null;

-- Step 4: Invalid email (error)
-- Basic SQLite-friendly checks:
-- - must contain exactly one "@"
-- - must have a dot after "@": like %@%.%
-- - must not contain spaces
-- - must be at least 5 chars
insert into quality_issues (contact_id, issue_type, issue_description, severity)
select
  id,
  'invalid_email',
  case
    when email like '% %' then 'Email contains spaces'
    when (length(email) - length(replace(email, '@', ''))) != 1 then 'Email must contain exactly one @'
    when email not like '%@%.%' then 'Email must look like name@domain.tld'
    when length(email) < 5 then 'Email too short to be valid'
    when email like 'not-%' then 'Email looks like placeholder (not-*)'
    else 'Email format looks suspicious'
  end as issue_description,
  'error'
from contacts
where email is not null
  and (
    email like '% %'
    or (length(email) - length(replace(email, '@', ''))) != 1
    or email not like '%@%.%'
    or length(email) < 5
    or email like 'not-%'
  );

-- Step 5: Duplicate email (warning)
with dupes as (
  select email
  from contacts
  where email is not null
  group by email
  having count(*) > 1
)
insert into quality_issues (contact_id, issue_type, issue_description, severity)
select
  c.id,
  'duplicate_email',
  'Email appears multiple times: ' || c.email,
  'warning'
from contacts c
join dupes d on d.email = c.email;

-- Step 6: Missing both first and last name (warning)
insert into quality_issues (contact_id, issue_type, issue_description, severity)
select
  id,
  'missing_name',
  'Both first_name and last_name are missing',
  'warning'
from contacts
where first_name is null
  and last_name is null;