KRISHNA RAM TRUST WEBSITE — SECURE ADMIN PACK

Open index.html for the public website. Upload the complete folder to an HTTPS host.
Open admin.html for the secure management portal after completing the instructions
in supabase/SETUP_GUIDE.txt.

The admin portal requires a Supabase project and a correctly configured
supabase/supabase-config.js file. The example config contains placeholders only.
No live account, project, database, domain deployment or credentials are included.

The portal uses Supabase Auth and database Row Level Security. The Owner and Admin
roles must be created in public.profiles by the Owner after creating Auth users.
Never put the Supabase service_role/secret key in browser code.

Public volunteer enquiry currently opens the visitor's email application; it does
not automatically save the form to the database. Donation/payment remains deferred.
See supabase/SETUP_GUIDE.txt for activation and testing instructions.
