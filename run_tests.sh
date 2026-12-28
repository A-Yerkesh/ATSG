#!/usr/bin/env bash
#  Builds and runs the tests of every Ada module in modules/ and the
#  JavaScript tests in hmi/. Exits with a non-zero code if any of them fails.

set -u

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
passed=()
failed=()

run_module_tests() {
   local module_dir="$1"
   local module
   module="$(basename "$module_dir")"

   if [[ ! -f "$module_dir/${module}_tests.gpr" ]]; then
      echo "== $module: no ${module}_tests.gpr"
      return 1
   fi

   echo "== $module: building tests"
   (cd "$module_dir" \
      && alr -n exec -- gprbuild -q -P "${module}_tests.gpr") || return 1

   echo "== $module: running tests"
   (cd "$module_dir" && "./bin/${module}_tests")
}

for module_dir in "$root_dir"/modules/*/; do
   module_dir="${module_dir%/}"
   if run_module_tests "$module_dir"; then
      passed+=("$(basename "$module_dir")")
   else
      failed+=("$(basename "$module_dir")")
   fi
done

#  JavaScript test files of the air situation display.
shopt -s nullglob
display_test_files=("$root_dir"/hmi/*.test.js "$root_dir"/hmi/tests/*.test.js)
shopt -u nullglob

if (( ${#display_test_files[@]} == 0 )); then
   echo "== hmi: no tests yet"
elif node --test "${display_test_files[@]}"; then
   passed+=("hmi")
else
   failed+=("hmi")
fi

echo
echo "Passed: ${passed[*]:-none}"
echo "Failed: ${failed[*]:-none}"

if (( ${#failed[@]} == 0 && ${#passed[@]} > 0 )); then
   exit 0
else
   exit 1
fi
