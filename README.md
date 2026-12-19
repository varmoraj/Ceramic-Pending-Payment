# Morbi Ceramic Trade Watch

Private exporter buyer-risk and payment-default reporting prototype for the Morbi ceramic export community.

## Current prototype
- Responsive dashboard and buyer watchlist
- Buyer master profile with multiple exporter-linked payment cases
- Search/filter buyer records and payment cases
- Demo report form (buyer business profile + payment case; intentionally no invoice number/date fields)
- Exporter registration UI and pending-verification concept
- Admin review centre concept
- Fictional sample data only
- New demo records are stored in browser localStorage only

## Important
This is a **front-end prototype**, not a secure production website. GitHub Pages serves static files only. Registration, passwords, member access, admin approval, shared database, private documents, audit logs and complaint/dispute workflows are not connected. Do not submit real GST/IEC information, passwords, or confidential evidence. Do not publish real allegations or buyer data in this public repository.

## GitHub Pages
Repository Settings → Pages → Build and deployment → Deploy from a branch → `main` → `/ (root)` → Save.
Then open the Pages URL shown in Settings → Pages.

## Production architecture (next phase)
- Frontend: GitHub Pages or another static host
- Authentication: Supabase Auth (passwords managed by Auth; never stored in app tables)
- Database: Supabase Postgres
- File evidence: private storage bucket with signed access
- Roles: exporter member / admin, enforced by database Row Level Security and server-side checks
- Admin review, buyer response/dispute, status history, corrections and audit trail
- Verify GST/IEC and company details securely; collect only necessary business data
- Publish only properly reviewed records with clear status and dispute/appeal process

See `schema.sql` for a starting relational model. It is not production-ready until RLS policies, security review, validation, access tests and legal/privacy review are completed.


## Supabase-connected MVP (live.html)
A first connected exporter portal is available at `live.html`:
- Supabase email/password sign-up and sign-in
- Exporter profile registration (default status pending)
- Approved exporters can submit a buyer profile + payment case
- Exporter can see their own cases; reviewed buyer directory access is policy-controlled
- No invoice number/date fields
- Database schema and baseline RLS were applied to the test Supabase project

**Open:** GitHub Pages URL + `/live.html` after Pages deployment.

### First admin setup
After creating your own account and confirming email, use Supabase SQL Editor to grant that exact account admin access (replace the email):
```sql
insert into public.admin_users(user_id)
select id from auth.users where email = 'YOUR-ADMIN-EMAIL'
on conflict (user_id) do nothing;
```
Then admin approval of an exporter is currently done in the Supabase dashboard/SQL by setting `member_status = 'approved'` for the verified profile. A proper admin UI, secure private evidence uploads, email workflows, review audit trail, duplicate buyer matching and production security/legal review are still required before public launch.
