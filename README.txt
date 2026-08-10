ADRIANO'S TL DASHBOARD - PREVIOUS WEEK EDITING UPDATE

FILES TO REPLACE
1. tl-dashboard.js
2. tl-dashboard.css

NEW FEATURE
- Team Leaders can select any previous date and load that week's Monday-Sunday inventory record.
- Existing saved counts for the selected week are loaded from daily_product_orders.
- The TL can add, correct, or remove quantities for that historical week.
- Autosave writes back to the selected historical report_date, not the current week.
- Refresh keeps the selected week active.
- Clear Week clears only the selected week after confirmation.
- Current Week button returns to the present Philippine week.
- Future weeks are blocked.
- The automatic PH week rollover does not interrupt a historical week being edited.
- Added "Develop by Jerow Amelo" at the top of the Team Leader dashboard.

IMPORTANT
- No Supabase migration is required.
- The existing product/menu sequence was not changed.
- Existing product keys and prices were not changed.
- The week selector is injected by tl-dashboard.js, so no tl-dashboard.html replacement is required.

INSTALL
1. Replace tl-dashboard.js and tl-dashboard.css.
2. Redeploy the site.
3. Hard refresh / clear site or PWA cache on the Team Leader device.
