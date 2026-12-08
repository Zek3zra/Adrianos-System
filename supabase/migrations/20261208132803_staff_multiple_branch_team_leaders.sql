alter table public.profiles
    drop constraint if exists profiles_multiple_branch_employee_only,
    add constraint profiles_multiple_branch_staff_only
    check (not multiple_branch or (role in ('employee', 'team_leader')) is true);

comment on column public.profiles.multiple_branch is
    'Employees and team leaders with this setting can be scheduled across branches. The branch for each weekday is stored in schedules.branch_id.';
