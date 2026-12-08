alter table public.profiles
    add column if not exists multiple_branch boolean not null default false
    constraint profiles_multiple_branch_employee_only
    check (not multiple_branch or role is not distinct from 'employee');

comment on column public.profiles.multiple_branch is
    'Employees with this setting can be scheduled across branches. The branch for each weekday is stored in schedules.branch_id.';

notify pgrst, 'reload schema';
