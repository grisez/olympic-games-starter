#!/usr/bin/env bash
# Runs the tests of an Angular or a Spring Boot (Gradle) project
# and gathers their JUnit XML reports in test-results/.
# Exit code: the one of the tests, 2 if the project type is unknown or no report was produced.
set -euo pipefail

readonly RESULTS_DIR="test-results"

detect_project_type() {
  if [[ -f angular.json ]]; then
    echo "angular"
  elif [[ -f build.gradle || -f build.gradle.kts ]]; then
    echo "spring"
  else
    return 1
  fi
}

# Where each test runner writes its JUnit reports: karma.conf.js for Angular, Gradle's default for Spring Boot
reports_dir_of() {
  case "$1" in
    angular) echo "reports" ;;
    spring) echo "build/test-results/test" ;;
  esac
}

run_angular_tests() {
  [[ -d node_modules ]] || npm ci --no-audit --no-fund
  npm test
}

run_spring_tests() {
  ./gradlew test --no-daemon
}

clean_previous_results() {
  rm -rf "$RESULTS_DIR" "$1"
  mkdir -p "$RESULTS_DIR"
}

collect_reports() {
  [[ -d "$1" ]] && find "$1" -name '*.xml' -exec cp {} "$RESULTS_DIR"/ \;
  compgen -G "$RESULTS_DIR/*.xml" > /dev/null
}

main() {
  cd "$(dirname "$0")/.."

  local type
  if ! type=$(detect_project_type); then
    echo "No angular.json or build.gradle found: unknown project type" >&2
    exit 2
  fi
  echo "Project type: $type"

  local reports_dir
  reports_dir=$(reports_dir_of "$type")
  clean_previous_results "$reports_dir"

  # The reports are collected even when tests fail, so that the failures can be read
  local status=0
  "run_${type}_tests" || status=$?

  if ! collect_reports "$reports_dir"; then
    echo "No JUnit report found in $reports_dir" >&2
    exit 2
  fi
  echo "JUnit reports written to $RESULTS_DIR/"

  exit "$status"
}

main "$@"
