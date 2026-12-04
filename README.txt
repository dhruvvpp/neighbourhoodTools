TOOLX — Supabase hackathon integration

FILES
- index.html: loads active listings from Supabase, filters/searches them, and submits new listings.
- login.html / signup.html: Supabase email/password authentication.
- tool.html: loads a listing by UUID and lets a logged-in user send a rental request.
- supabase-client.js: shared Supabase client configuration.
- rental_requests_migration.sql: creates the lightweight rental-request table and RLS policies.

BEFORE RUNNING
1. Open supabase-client.js.
2. Replace PASTE_YOUR_PROJECT_URL_HERE with your Supabase Project URL.
3. Replace PASTE_YOUR_PUBLISHABLE_KEY_HERE with the Supabase publishable key.
   Never paste a service_role/secret key into frontend code.
4. In Supabase SQL Editor, run rental_requests_migration.sql.
5. Confirm Storage buckets named listing-images and profile-images exist. listing-images must be public for public listing photos.
6. Confirm the existing profiles, categories, subcategories, listings, listing_images and availability_windows tables and their RLS policies were created as in the earlier setup.

RUN LOCALLY
Do not open index.html directly as a file:// URL. ES modules need a local web server.
- If Python is installed: open a terminal in this folder and run: python -m http.server 5500
- Then visit: http://localhost:5500
- Or use VS Code Live Server.

CURRENT MVP SCOPE
- Real email/password signup and login.
- Public active listing catalogue, search/filter/sort.
- New listing creation with optional date range and image upload.
- Listing detail page.
- Rental request submission.
- No real payment gateway or real payment collection.

IMPORTANT NOTES
- The existing SQL trigger creates a profile from auth signup metadata. Email confirmation may mean the user must confirm their email and log in before publishing a listing.
- Listing image upload expects the Storage policy already discussed: first path segment is the listing UUID and the authenticated user must own that listing.
- The UI's owner contact field is not published to the database. Public listings should not expose personal phone numbers.
- Owner-side request approval/rejection UI is not included yet; the request records are stored in rental_requests and can be reviewed/updated through Supabase for the demo.
- The original upload did not include the assets/ folder. index.html references assets/toolx-hero.jpg; add your original assets folder beside these files if you want the hero background image to appear.
- The provided sample tools in the original frontend are replaced by live database results. The catalogue will be empty until you import your Excel listings.
