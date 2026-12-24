# Discovery and ranking tests (0006)
Order on a throwaway database: all migrations 0001 to 0006 (on plain Postgres, run `../rls_tests/rls_test_setup.sql` before 0004),
then `disc_test_data.sql` (10,000 listings, 1,000 hosts, 24,000 bookings), then `disc_test.sql`.
Expected: `failed = 0` (90 checks). Timings print at the end; they depend on the machine.
Do not run the RLS seed (`rls_test_data.sql`) in the same database.
