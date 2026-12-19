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
