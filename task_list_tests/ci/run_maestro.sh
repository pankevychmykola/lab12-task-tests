#!/usr/bin/env bash
# Тричі запускає E2E-сценарій на емуляторі та зберігає результат кожного запуску.
set -u -o pipefail

mkdir -p maestro-results
adb install -r build/app/outputs/flutter-apk/app-debug.apk || exit 1
maestro --version | tee maestro-results/version.txt

failed=0
for i in 1 2 3; do
  mkdir -p "maestro-results/run$i"
  # Кожен запуск починається із зупиненого застосунку.
  adb shell am force-stop com.example.task_list
  sleep 10
  adb logcat -c || true
  # takeScreenshot зберігає PNG у поточну папку, тому запуск іде з папки run.
  if (cd "maestro-results/run$i" &&
    maestro test --debug-output debug --flatten-debug-output ../../.maestro/add_task.yaml 2>&1 | tee output.txt); then
    result=PASSED
  else
    result=FAILED
    failed=1
  fi
  adb logcat -d > "maestro-results/run$i/logcat.txt" 2>&1 || true
  echo "Run $i: $result" | tee -a maestro-results/summary.txt
done

cat maestro-results/summary.txt >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
exit $failed
