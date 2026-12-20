# Ceramic Trade Watch (CTW) — Private Beta

Private exporter reporting and reviewed international buyer payment-risk information for Morbi's ceramic export community.

## Beta URLs
- Public homepage: https://varmoraj.github.io/Ceramic-Pending-Payment/
- Exporter portal (real Supabase Auth + database): https://varmoraj.github.io/Ceramic-Pending-Payment/live.html
- Admin login and review: https://varmoraj.github.io/Ceramic-Pending-Payment/admin/

## Beta workflow
1. Exporter signs up at `live.html` with business email, password, company, GST, IEC, contact, mobile and username.
2. If Supabase email confirmation is enabled, exporter confirms the email and signs in again.
3. Profile is created as `pending`; user can update profile but cannot enter the approved workspace until admin approves.
4. Admin signs in, reviews company identity and GST/IEC, then Approve / Reject / Suspend.
5. Approved exporter creates buyer profiles and submits payment cases. Reports start as `pending_review`.
6. Admin reviews case facts and updates status to Verified / Disputed / Resolved / Rejected. Only appropriately reviewed cases feed buyer directory visibility.
7. Exporter sees their own case history; Admin can review all exporter registrations and submitted cases.

## Important beta safeguards
- Passwords are managed by Supabase Auth; never store passwords in app tables or GitHub.
- Database Row Level Security (RLS) restricts exporter data access; approval status cannot be changed by an exporter account itself.
- Admin role is database-backed and checked during Admin sign-in.
- Admin case status changes are recorded in case status history.
- Do not upload invoices, personal data, or confidential evidence in this beta; evidence upload is not yet implemented.
- Use factual, documented payment reports only. A pending/unverified case is not a public fraud finding. Buyers must have a correction/dispute path before broad public reliance.
- This is a small private beta, not yet a fully audited production credit bureau. Test permissions, email confirmation, password recovery, mobile layouts and each workflow with 1–2 trusted users before inviting all 10–12.

## GitHub Pages
Pages serves static HTML/JS. Shared records and authentication are handled by Supabase. Use Settings → Pages → Deploy from branch → `main` → `/(root)`.

## Production readiness still needed
- Private evidence storage with uploader/admin-only access and retention policy
- Email notifications and formal buyer dispute/correction interface
- GST/IEC verification procedure and evidence handling
- Legal/privacy review and user terms/consent
- Enable leaked-password protection in Supabase Auth
- Thorough role-based security and data integrity tests
- Decide if signups should be invite-only / manually admitted during beta


## CTW Live Portal rollout (Dec 2026)
- Run `live-portal-migration.sql` in the linked Supabase project's SQL Editor after taking a database backup.
- Create and Admin-approve one exporter account, then run `live-demo-seed.sql` to add 15 clearly fictional buyer names ending in `Test` and sample payment cases.
- Authenticated exporters, including pending registrations, can view the shared buyer/payment dataset. Only Admin-approved exporters can submit reports.
- A new payment report requires accepting the reporting terms, is timestamped by the database, and is visible to signed-in exporters immediately as UNVERIFIED. Admin case verification is optional; an unverified submission must never be presented as a confirmed fraud finding.
- Do not expose reporter email/contact data in the shared report list. Add buyer correction/dispute handling, moderation/takedown, privacy and legal review before broad public launch.
- Terms acceptance does not guarantee immunity from liability. Get Indian legal counsel to review CTW's public reporting model and consent/terms before inviting the wider exporter community.
- Demo records are clearly tagged TEST and removable using the cleanup SQL comments in `live-demo-seed.sql`.
