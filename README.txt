KRISHNA RAM TRUST CHARITY — UPDATED WEBSITE + LOCAL MANAGEMENT WORKSPACE

CONTENTS
- index.html: public-facing Trust website.
- admin.html: upgraded local management workspace (volunteer test register, city list, gallery/consent review, team planning list, launch checklist, JSON/CSV export/import).
- images/: supplied Trust logo and image assets.

IMPORTANT LIMITATIONS — READ BEFORE USE
This ZIP is a static website. The management workspace stores information only in the browser's local storage on the current device. It is NOT a secure production admin portal. It has no backend, server-side authentication, password reset, multi-user roles, shared database, encrypted storage, automatic form delivery or cross-device synchronization. Anyone who can open the public admin.html URL may view that browser workspace. Use dummy/test data only; do not store real applicant contact details, identity documents, passwords, financial details or sensitive beneficiary data.

For production deployment, a developer must configure a trusted backend (for example Firebase or Supabase), secure authentication, server-enforced Owner/Admin permissions, database security rules, HTTPS, backups, privacy/retention controls and tested form submission. Do not publish credentials or API secrets in HTML/JavaScript.

VOLUNTEER FORM
The public website currently prepares an email using the visitor's own mail application. It does not automatically send or save the enquiry. Confirm the official email spelling before launch: the current address in the site is KrishnaRamturst0099j@gamil.com (as supplied in the previous project; spelling is unusual and must be confirmed).

TRUST DETAILS TO VERIFY
- Registration number 10301 must be checked against the original registration certificate and issuing authority.
- Confirm all social links belong to the Trust.
- Confirm all gallery events are genuine Trust activities and secure written/verifiable consent for identifiable adults and children (parent/legal guardian for children).
- City names indicate geographic references only; they do not prove a branch, office or completed programme in every city.
- Online donation/payment module intentionally remains disabled (requested: later).
- The website has no confirmed public phone number or registered office address in the supplied project.

DEPLOY
Upload the contents of the krtrust_work folder to your static hosting provider. Keep index.html and admin.html in the same folder and retain the images folder. Use HTTPS. Test public pages on Android and desktop. Do not represent the local workspace as secure live admin access.

OWNER MASTER + ADMIN WORKSPACE UPDATE (2026-12-14)
- admin.html now opens with separate Owner Master and Admin demo workspace choices.
- Owner demo shows the full menu including Team Directory, Launch Checklist and Backup/Export.
- Admin demo is limited in the interface to Overview, Volunteer Register, Working Areas and Gallery/Consent.
- Role choice is held in sessionStorage for the current browser session; logout returns to the role chooser.
- This is FRONT-END DEMONSTRATION ONLY. It is not secure authentication: role checks and hidden menus can be bypassed by anyone with browser access. No real user accounts/passwords are provisioned. Do not use real or sensitive data and do not publish as a production admin portal.
- To activate genuine Owner/Admin access, configure Firebase Authentication or Supabase Auth, create verified accounts, store role claims/roles in the backend, and enforce permissions with database/server security rules. Owner account creation and admin invitations require the Trust's verified email/phone and backend project credentials.
