# RLS and storage tests
Plain Postgres harness: `rls_test_setup.sql` creates stand-ins for the Supabase roles, `auth.uid()` and `storage`.
On a real Supabase project skip that file. Order: schema (0001/0002), 0003, 0004, 0005, `rls_test_data.sql`, `rls_test.sql`.
Expected: `failed = 0` (226 checks). Run only on a throwaway database; the test data uses fixed ids.
