drop trigger if exists normalize_whole_day_branch_shift on public.schedules;
drop function if exists public.normalize_whole_day_branch_shift();

comment on column public.branches.whole_day_schedule is
    'Legacy setting used to enable the separate driver schedule. All branches support the full set of staff shift types.';

notify pgrst, 'reload schema';
