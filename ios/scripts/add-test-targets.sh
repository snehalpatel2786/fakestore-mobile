#!/bin/bash
set -euo pipefail

# This script adds unit test and UI test targets to the FakeStore Xcode project.
# It uses Ruby to manipulate the Xcode project file via the xcodeproj gem.
#
# Prerequisites:
#   gem install xcodeproj
#
# Usage:
#   cd ios && bash scripts/add-test-targets.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IOS_DIR="$(dirname "$SCRIPT_DIR")"

if ! gem list xcodeproj -i &>/dev/null; then
    echo "Installing xcodeproj gem..."
    gem install xcodeproj --user-install
    GEM_USER_DIR="$(ruby -e 'puts Gem.user_dir')/bin"
    export PATH="$GEM_USER_DIR:$PATH"
fi

ruby - "$IOS_DIR" <<'RUBY'
require 'xcodeproj'

ios_dir = ARGV[0]
project_path = File.join(ios_dir, 'FakeStore.xcodeproj')
project = Xcodeproj::Project.open(project_path)

app_target = project.targets.find { |t| t.name == 'FakeStore' }

# ---- Unit Test Target ----
unless project.targets.any? { |t| t.name == 'FakeStoreTests' }
  puts "Adding FakeStoreTests target..."
  test_target = project.new_target(:unit_test_bundle, 'FakeStoreTests', :ios, '17.0')
  test_target.add_dependency(app_target)

  test_target.build_configurations.each do |config|
    config.build_settings['BUNDLE_LOADER'] = '$(TEST_HOST)'
    config.build_settings['TEST_HOST'] = '$(BUILT_PRODUCTS_DIR)/FakeStore.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/FakeStore'
    config.build_settings['SWIFT_VERSION'] = '5.0'
    config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.fakestore.app.tests'
    config.build_settings['CODE_SIGN_STYLE'] = 'Automatic'
    config.build_settings['GENERATE_INFOPLIST_FILE'] = 'YES'
  end

  # Add test source files
  tests_dir = File.join(ios_dir, 'FakeStoreTests')
  if Dir.exist?(tests_dir)
    group = project.main_group.new_group('FakeStoreTests', 'FakeStoreTests')

    Dir.glob(File.join(tests_dir, '**', '*.swift')).sort.each do |swift_file|
      rel_path = swift_file.sub("#{ios_dir}/", '')
      # Create intermediate groups
      parts = rel_path.split('/')
      current_group = group
      parts[1...-1].each do |dir_name|
        existing = current_group.children.find { |c| c.display_name == dir_name && c.is_a?(Xcodeproj::Project::Object::PBXGroup) }
        current_group = existing || current_group.new_group(dir_name, dir_name)
      end

      file_ref = current_group.new_file(File.basename(swift_file))
      test_target.source_build_phase.add_file_reference(file_ref)
    end
  end

  puts "  ✓ FakeStoreTests target added with #{test_target.source_build_phase.files.count} source files"
end

# ---- UI Test Target ----
unless project.targets.any? { |t| t.name == 'FakeStoreUITests' }
  puts "Adding FakeStoreUITests target..."
  ui_test_target = project.new_target(:ui_test_bundle, 'FakeStoreUITests', :ios, '17.0')
  ui_test_target.add_dependency(app_target)

  ui_test_target.build_configurations.each do |config|
    config.build_settings['TEST_TARGET_NAME'] = 'FakeStore'
    config.build_settings['SWIFT_VERSION'] = '5.0'
    config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.fakestore.app.uitests'
    config.build_settings['CODE_SIGN_STYLE'] = 'Automatic'
    config.build_settings['GENERATE_INFOPLIST_FILE'] = 'YES'
  end

  # Add UI test source files if they exist
  uitests_dir = File.join(ios_dir, 'FakeStoreUITests')
  if Dir.exist?(uitests_dir)
    group = project.main_group.new_group('FakeStoreUITests', 'FakeStoreUITests')

    Dir.glob(File.join(uitests_dir, '**', '*.swift')).sort.each do |swift_file|
      rel_path = swift_file.sub("#{ios_dir}/", '')
      parts = rel_path.split('/')
      current_group = group
      parts[1...-1].each do |dir_name|
        existing = current_group.children.find { |c| c.display_name == dir_name && c.is_a?(Xcodeproj::Project::Object::PBXGroup) }
        current_group = existing || current_group.new_group(dir_name, dir_name)
      end

      file_ref = current_group.new_file(File.basename(swift_file))
      ui_test_target.source_build_phase.add_file_reference(file_ref)
    end
  end

  puts "  ✓ FakeStoreUITests target added"
end

project.save
puts "Project saved successfully."
RUBY

echo ""
echo "Done! Test targets have been added to FakeStore.xcodeproj."
echo "You can now run tests with:"
echo "  xcodebuild test -scheme FakeStore -destination 'platform=iOS Simulator,name=iPhone 16'"
