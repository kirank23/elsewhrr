# App alignment and mystery tests (0016, 0017)
Order: migrations 0001 to 0007, `../rls_tests/rls_test_data.sql`, `../flow_tests/flow_test_data.sql`, 0008 to 0017, the helper
functions at the top of `../flow_tests/flow_test.sql`, then `app_test.sql`. `../run.sh` does all of this. Expected: `failed = 0` (46 checks).
