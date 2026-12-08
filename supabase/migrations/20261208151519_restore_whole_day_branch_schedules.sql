create or replace function public.normalize_whole_day_branch_shift()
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

-- Normalize shifts saved before the branch rule was restored.
update public.schedules as schedule
set shift_type = schedule.shift_type
from public.branches as branch
where schedule.branch_id = branch.id
  and branch.whole_day_schedule
  and (schedule.shift_type in ('opening', 'mid', 'closing', 'opening_to_closing')
       or schedule.work_area is not null);

comment on column public.branches.whole_day_schedule is
    'Branches with Whole Day and Day Off staff shifts and a separate driver schedule.';

notify pgrst, 'reload schema';
