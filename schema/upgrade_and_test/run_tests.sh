#!/usr/bin/env bash

# To execute the baseline tests run ./run_tests.sh -UnderAWhiteSky1 test_life_helper do_not_run_new_tests
# To execute any new tests on the schema changes run ./run_tests.sh -UnderAWhiteSky1 test_life_helper run_new_tests
# The ./ is important

# Exit immediately if any command fails
set -e
set -o pipefail

# 1st Argument: password
# 2nd Argument: schema to create
# 3rd Argument: Pass a flag that indicates whether to load the changes or not before running the tests

# ./upgrade_development.sh $1
./upgrade_or_create_environment.sh $1 $2 || { echo "Error during environment setup"; exit 1; }

if [ "$2" = "life_helper" ]; then
    echo "Cannot run tests on the life_helper schema"
    exit 1
fi

./load_existing_test_objects.sh $1 $2 || { echo "Error loading existing test objects"; exit 1; }

./run_existing_tests.sh $1 $2 || { echo "Error running existing tests"; exit 1; }

if [ "$3" = "run_new_tests" ]; then
    echo "Running new tests"
    ./load_new_test_objects.sh $1 $2 || { echo "Error loading new test objects"; exit 1; }
    ./run_new_tests.sh $1 $2 || { echo "Error running new tests"; exit 1; }
fi

mysqlsh --mysqlx -u tlangan -p$1 -h localhost -P 33060 --result-format=table --schema $2 --file tests/test_results.sql > test_results.txt

echo " "
echo "Test Results"

# awk {print} test_results.txt
# awk -f ~/scripts/colors -e '/SUCCESS/ {$0 = BG_GREEN($0)} /FAILURE/ {$0 = BG_RED($0)} {print}' test_results.txt
awk '
BEGIN {
  esc = sprintf("%c", 27)
  reset = esc "[0m"
  bg_green = esc "[30;42m"
  bg_red = esc "[30;41m"
}
function BG_GREEN(s) { return bg_green s reset }
function BG_RED(s)   { return bg_red s reset }
/SUCCESS/ { $0 = BG_GREEN($0) }
/FAILURE/ { $0 = BG_RED($0) }
{ print }
' test_results.txt
