#!/usr/bin/env bash
#  Builds and runs the tests of every Ada library in libraries/, every Ada
#  module in modules/ and the JavaScript tests in hmi/. Exits with a non-zero
#  code if any of them fails.

set -u

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
passed=()
failed=()

#  Builds and runs the tests of one Ada library or module.
run_crate_tests() {
   local crate_dir="$1"
   local crate
   crate="$(basename "$crate_dir")"

   if [[ ! -f "$crate_dir/${crate}_tests.gpr" ]]; then
      echo "== $crate: no ${crate}_tests.gpr"
      return 1
   fi

   echo "== $crate: building tests"
   (cd "$crate_dir" \
      && alr -n exec -- gprbuild -q -P "${crate}_tests.gpr") || return 1

   echo "== $crate: running tests"
   (cd "$crate_dir" && "./bin/${crate}_tests")
}

#  Folders of Ada libraries and modules, and JavaScript test files of the air
#  situation display.
shopt -s nullglob
crate_dirs=("$root_dir"/libraries/*/ "$root_dir"/modules/*/)
display_test_files=("$root_dir"/hmi/*.test.js "$root_dir"/hmi/tests/*.test.js)
shopt -u nullglob

for crate_dir in "${crate_dirs[@]}"; do
   crate_dir="${crate_dir%/}"
   if run_crate_tests "$crate_dir"; then
      passed+=("$(basename "$crate_dir")")
   else
      failed+=("$(basename "$crate_dir")")
   fi
done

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
