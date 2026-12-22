# Boss Management Employee Control Center

Development branch: `employee-control-center`

## What this branch adds
- Employee operating manual inside the application
- Date-specific daily checklist
- 1:00 PM balance confirmation for Betty, Ashenafi, Hulu, Gech and Marta
- Supplier loading notice register for Freestyle, Orient, Hibo and Hanlin
- Daily reports are PDF-only (browser Print -> Save as PDF); weekly agent statements can also be saved as PDFs
- Migration of the legacy agent labels Hulager -> Hulu, Gecho -> Gech, Ashay -> Ashenafi
- Correct supplier option Orient in the payment company list

## Important current limitation
The employee checklist, confirmations and supplier loading notices are currently stored in the browser on the device using local storage. They are not yet visible on the owner's other phone. The report generator creates local PDFs. The employee saves the daily report as a PDF and sends it to the owner; no in-app daily-report delivery channel is being added.

Cross-device live owner access is NOT enabled until the owner creates a Supabase project, creates owner and employee Auth accounts, runs `SUPABASE_SETUP.sql`, and supplies the project URL and public anon/publishable key. Never put a Supabase service-role key in browser code.

## Supabase setup outline
1. Create a Supabase project.
2. Sign up the owner and employee in Supabase Authentication.
3. Copy each Auth user's UUID from the Supabase dashboard.
4. Run `SUPABASE_SETUP.sql` in SQL Editor.
5. Add the owner and employee rows to `public.boss_profiles`, assigning roles `owner` and `employee`.
6. Only after testing Row Level Security should the application be connected to the project.

Example profile setup (replace both UUIDs and names):
```sql
insert into public.boss_profiles (user_id, role, display_name)
values
  ('OWNER_AUTH_USER_UUID', 'owner', 'Owner'),
  ('EMPLOYEE_AUTH_USER_UUID', 'employee', 'Employee');
```

The report table stores a JSON snapshot per employee, date and report type. It is intended for the daily and weekly report submission workflow. Do not expose the service-role key to the client.
