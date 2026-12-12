#!/usr/bin/env ruby
# frozen_string_literal: true

require 'xcodeproj'

project_path = File.expand_path('../Runner.xcodeproj', __dir__)
project = Xcodeproj::Project.open(project_path)

widget_name = 'QingWaterWidget'
if project.targets.any? { |t| t.name == widget_name }
  puts "#{widget_name} target already exists"
  exit 0
end

runner = project.targets.find { |t| t.name == 'Runner' }
raise 'Runner target not found' unless runner

widget_group = project.main_group.find_subpath(widget_name, true)
widget_group.set_source_tree('<group>')
widget_group.set_path(widget_name)

swift_ref = widget_group.new_reference('QingWaterWidget.swift')
swift_ref.last_known_file_type = 'sourcecode.swift'
info_ref = widget_group.new_reference('Info.plist')
info_ref.last_known_file_type = 'text.plist.xml'
entitlements_ref = widget_group.new_reference('QingWaterWidget.entitlements')
entitlements_ref.last_known_file_type = 'text.plist.entitlements'
assets_ref = widget_group.new_reference('Assets.xcassets')
assets_ref.last_known_file_type = 'folder.assetcatalog'

target = project.new_target(:app_extension, widget_name, :ios, '17.0')
target.product_type = 'com.apple.product-type.app-extension'

target.add_file_references([swift_ref])
target.add_resources([assets_ref])

# Ensure Frameworks phase includes WidgetKit / SwiftUI (system)
%w[WidgetKit SwiftUI].each do |framework|
  path = "System/Library/Frameworks/#{framework}.framework"
  ref = project.frameworks_group.find_file_by_path(path) ||
        project.frameworks_group.new_file(path)
  ref.source_tree = 'SDKROOT'
  ref.last_known_file_type = 'wrapper.framework'
  target.frameworks_build_phase.add_file_reference(ref, true)
end

embed = runner.copy_files_build_phases.find { |p| p.dst_subfolder_spec == '13' }
embed ||= runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.name = 'Embed Foundation Extensions'
embed.dst_subfolder_spec = '13'
build_file = embed.add_file_reference(target.product_reference)
build_file.settings = { 'ATTRIBUTES' => %w[RemoveHeadersOnCopy] }

runner.add_dependency(target)

target.build_configurations.each do |config|
  config.build_settings.merge!(
    {
      'PRODUCT_BUNDLE_IDENTIFIER' => 'com.nightelf.qingbushui.QingWaterWidget',
      'PRODUCT_NAME' => '$(TARGET_NAME)',
      'INFOPLIST_FILE' => 'QingWaterWidget/Info.plist',
      'CODE_SIGN_ENTITLEMENTS' => 'QingWaterWidget/QingWaterWidget.entitlements',
      'CODE_SIGN_STYLE' => 'Automatic',
      'DEVELOPMENT_TEAM' => 'JH8478GAY6',
      'IPHONEOS_DEPLOYMENT_TARGET' => '17.0',
      'TARGETED_DEVICE_FAMILY' => '1,2',
      'LD_RUNPATH_SEARCH_PATHS' =>
        '$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks',
      'SKIP_INSTALL' => 'YES',
      'GENERATE_INFOPLIST_FILE' => 'NO',
      'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
      'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)',
      'SWIFT_VERSION' => '5.0',
      'CLANG_ENABLE_MODULES' => 'YES'
    }
  )
end

runner.build_configurations.each do |config|
  config.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
end

project.save
puts "Added #{widget_name} app extension target and Runner App Group entitlements"
