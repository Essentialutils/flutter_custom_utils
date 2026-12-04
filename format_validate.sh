#!/bin/bash
# Fix formatting, then validate (simulates CI)

set -e

echo "Step 1: Auto-fixing formatting..."
dart format --output=none \
  lib test \
  packages/flutter_custom_utils_pickers/lib packages/flutter_custom_utils_pickers/test \
  packages/flutter_custom_utils_device_info/lib packages/flutter_custom_utils_device_info/test \
  example/lib example/test

echo "Step 2: Validating (CI check)..."
dart format --output=none --set-exit-if-changed \
  lib test \
  packages/flutter_custom_utils_pickers/lib packages/flutter_custom_utils_pickers/test \
  packages/flutter_custom_utils_device_info/lib packages/flutter_custom_utils_device_info/test \
  example/lib example/test

echo "✅ All formatting checks passed!"