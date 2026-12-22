# Passport area map tests (0008)
Both run on a throwaway database. On plain Postgres, run `../rls_tests/rls_test_setup.sql` before 0004. Expected: `failed = 0`.

- **passport_test.sql** (52 checks): migrations 0001 to 0007, `../rls_tests/rls_test_data.sql`, `../flow_tests/flow_test_data.sql`, 0008, then `passport_test.sql`.
- **discover_test.sql** (8 checks, the quest row of `discover()`): migrations 0001 to 0007, `../disc_tests/disc_test_data.sql`, 0008,
  `../disc_tests/disc_test.sql` without its checks on the old `quests` tables, then `discover_test.sql`.

`../disc_tests/disc_test.sql` as it stands covers 0001 to 0006: 0008 removes the old quest tables it also checks.
