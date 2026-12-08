alter table public.branches
    add column whole_day_schedule boolean not null default false;

-- People's Park is the branch known as Boulevard.
update public.branches
set whole_day_schedule = true
where lower(btrim(name)) in ('pontevedra', 'people''s park', 'boulevard');

create table public.branch_schedule_drivers (
    branch_id uuid not null references public.branches(id) on delete cascade,
    day_of_week text not null check (day_of_week in ('Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun')),
    driver_name text not null check (char_length(btrim(driver_name)) between 1 and 120),
    primary key (branch_id, day_of_week)
);

alter table public.branch_schedule_drivers enable row level security;
revoke all on public.branch_schedule_drivers from anon, authenticated;
grant select, insert, update, delete on public.branch_schedule_drivers to anon, authenticated;

-- The current dashboard uses the anonymous API role for schedule edits.
create policy driver_assignments_for_whole_day_branches on public.branch_schedule_drivers
    for all to anon, authenticated
    using (exists (
        select 1 from public.branches
        where id = branch_schedule_drivers.branch_id and whole_day_schedule
    ))
    with check (exists (
        select 1 from public.branches
        where id = branch_schedule_drivers.branch_id and whole_day_schedule
    ));

create function public.normalize_whole_day_branch_shift()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    if exists (select 1 from public.branches where id = new.branch_id and whole_day_schedule) then
        if new.shift_type in ('opening', 'mid', 'closing', 'opening_to_closing') then
            new.shift_type := 'whole_day';
        end if;
        new.work_area := null;
    end if;
    return new;
end;
$$;

create trigger normalize_whole_day_branch_shift
    before insert or update of branch_id, shift_type, work_area on public.schedules
    for each row execute function public.normalize_whole_day_branch_shift();

-- Normalize any existing shifts through the same trigger.
update public.schedules as schedule
set shift_type = schedule.shift_type
from public.branches as branch
where schedule.branch_id = branch.id
  and branch.whole_day_schedule
  and (schedule.shift_type in ('opening', 'mid', 'closing', 'opening_to_closing')
       or schedule.work_area is not null);

notify pgrst, 'reload schema';
