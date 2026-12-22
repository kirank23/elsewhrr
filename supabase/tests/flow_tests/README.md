# App flow tests (0007)
Order on a throwaway database: migrations 0001 to 0007, then 0013 (on plain Postgres, run `../rls_tests/rls_test_setup.sql` before 0004),
then `../rls_tests/rls_test_data.sql`, then `flow_test_data.sql`, then `flow_test.sql`. Expected: `failed = 0` (81 checks).
