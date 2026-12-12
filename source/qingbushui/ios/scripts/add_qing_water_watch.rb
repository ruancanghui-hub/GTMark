#!/usr/bin/env ruby
# frozen_string_literal: true

require 'xcodeproj'

project_path = File.expand_path('../Runner.xcodeproj', __dir__)
project = Xcodeproj::Project.open(project_path)

watch_name = 'QingWaterWatch'
widgets_name = 'QingWaterWatchWidgets'
runner = project.targets.find { |t| t.name == 'Runner' }
raise 'Runner target not found' unless runner

# --- Phone-side WatchConnectivity bridge ------------------------------------
runner_group = project.main_group.find_subpath('Runner', false)
raise 'Runner group not found' unless runner_group

bridge_ref = runner_group.files.find { |f| f.path == 'WatchConnectivityBridge.swift' }
unless bridge_ref
  bridge_ref = runner_group.new_reference('WatchConnectivityBridge.swift')
  bridge_ref.last_known_file_type = 'sourcecode.swift'
end
unless runner.source_build_phase.files_references.include?(bridge_ref)
  runner.add_file_references([bridge_ref])
end

watch_target = project.targets.find { |t| t.name == watch_name }

unless watch_target
  watch_group = project.main_group.find_subpath(watch_name, true)
  watch_group.set_source_tree('<group>')
  watch_group.set_path(watch_name)

  app_ref = watch_group.new_reference('QingWaterWatchApp.swift')
  app_ref.last_known_file_type = 'sourcecode.swift'
  content_ref = watch_group.new_reference('ContentView.swift')
  content_ref.last_known_file_type = 'sourcecode.swift'
  session_ref = watch_group.new_reference('WatchSessionModel.swift')
  session_ref.last_known_file_type = 'sourcecode.swift'
  info_ref = watch_group.new_reference('Info.plist')
  info_ref.last_known_file_type = 'text.plist.xml'
  entitlements_ref = watch_group.new_reference('QingWaterWatch.entitlements')
  entitlements_ref.last_known_file_type = 'text.plist.entitlements'
  assets_ref = watch_group.new_reference('Assets.xcassets')
  assets_ref.last_known_file_type = 'folder.assetcatalog'

  watch_target = project.new_target(:application, watch_name, :watchos, '10.0')
  watch_target.product_type = 'com.apple.product-type.application'
  watch_target.add_file_references([app_ref, content_ref, session_ref])
  watch_target.add_resources([assets_ref])

  %w[SwiftUI WatchConnectivity WidgetKit].each do |framework|
    path = "System/Library/Frameworks/#{framework}.framework"
    ref = project.frameworks_group.find_file_by_path(path) ||
          project.frameworks_group.new_file(path)
    ref.source_tree = 'SDKROOT'
    ref.last_known_file_type = 'wrapper.framework'
    watch_target.frameworks_build_phase.add_file_reference(ref, true)
  end

  embed = runner.copy_files_build_phases.find { |p| p.dst_subfolder_spec == '16' }
  embed ||= runner.new_copy_files_build_phase('Embed Watch Content')
  embed.name = 'Embed Watch Content'
  embed.dst_subfolder_spec = '16'
  build_file = embed.add_file_reference(watch_target.product_reference)
  build_file.settings = { 'ATTRIBUTES' => %w[RemoveHeadersOnCopy] }

  runner.add_dependency(watch_target)

  watch_target.build_configurations.each do |config|
    config.build_settings.merge!(
      {
        'PRODUCT_BUNDLE_IDENTIFIER' => 'com.nightelf.qingbushui.watch',
        'PRODUCT_NAME' => '$(TARGET_NAME)',
        'INFOPLIST_FILE' => 'QingWaterWatch/Info.plist',
        'CODE_SIGN_ENTITLEMENTS' => 'QingWaterWatch/QingWaterWatch.entitlements',
        'CODE_SIGN_STYLE' => 'Automatic',
        'DEVELOPMENT_TEAM' => 'JH8478GAY6',
        'WATCHOS_DEPLOYMENT_TARGET' => '10.0',
        'SDKROOT' => 'watchos',
        'TARGETED_DEVICE_FAMILY' => '4',
        'LD_RUNPATH_SEARCH_PATHS' => '$(inherited) @executable_path/Frameworks',
        'SKIP_INSTALL' => 'YES',
        'GENERATE_INFOPLIST_FILE' => 'NO',
        'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
        'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)',
        'SWIFT_VERSION' => '5.0',
        'CLANG_ENABLE_MODULES' => 'YES',
        'ASSETCATALOG_COMPILER_APPICON_NAME' => 'AppIcon',
        'SUPPORTS_MACCATALYST' => 'NO'
      }
    )
  end
end

# Ensure Watch entitlements path even if target already existed
watch_target.build_configurations.each do |config|
  config.build_settings['CODE_SIGN_ENTITLEMENTS'] ||=
    'QingWaterWatch/QingWaterWatch.entitlements'
end

# --- Watch complications WidgetKit extension --------------------------------
unless project.targets.any? { |t| t.name == widgets_name }
  widgets_group = project.main_group.find_subpath(widgets_name, true)
  widgets_group.set_source_tree('<group>')
  widgets_group.set_path(widgets_name)

  swift_ref = widgets_group.new_reference('QingWaterWatchWidgets.swift')
  swift_ref.last_known_file_type = 'sourcecode.swift'
  info_ref = widgets_group.new_reference('Info.plist')
  info_ref.last_known_file_type = 'text.plist.xml'
  entitlements_ref = widgets_group.new_reference('QingWaterWatchWidgets.entitlements')
  entitlements_ref.last_known_file_type = 'text.plist.entitlements'

  widgets_target = project.new_target(:app_extension, widgets_name, :watchos, '10.0')
  widgets_target.product_type = 'com.apple.product-type.app-extension'
  widgets_target.add_file_references([swift_ref])

  %w[SwiftUI WidgetKit].each do |framework|
    path = "System/Library/Frameworks/#{framework}.framework"
    ref = project.frameworks_group.find_file_by_path(path) ||
          project.frameworks_group.new_file(path)
    ref.source_tree = 'SDKROOT'
    ref.last_known_file_type = 'wrapper.framework'
    widgets_target.frameworks_build_phase.add_file_reference(ref, true)
  end

  # Embed into Watch app (Plugins folder = 13)
  embed_plugins = watch_target.copy_files_build_phases.find { |p| p.dst_subfolder_spec == '13' }
  embed_plugins ||= watch_target.new_copy_files_build_phase('Embed Foundation Extensions')
  embed_plugins.name = 'Embed Foundation Extensions'
  embed_plugins.dst_subfolder_spec = '13'
  build_file = embed_plugins.add_file_reference(widgets_target.product_reference)
  build_file.settings = { 'ATTRIBUTES' => %w[RemoveHeadersOnCopy] }

  watch_target.add_dependency(widgets_target)

  widgets_target.build_configurations.each do |config|
    config.build_settings.merge!(
      {
        'PRODUCT_BUNDLE_IDENTIFIER' => 'com.nightelf.qingbushui.watch.widgets',
        'PRODUCT_NAME' => '$(TARGET_NAME)',
        'INFOPLIST_FILE' => 'QingWaterWatchWidgets/Info.plist',
        'CODE_SIGN_ENTITLEMENTS' =>
          'QingWaterWatchWidgets/QingWaterWatchWidgets.entitlements',
        'CODE_SIGN_STYLE' => 'Automatic',
        'DEVELOPMENT_TEAM' => 'JH8478GAY6',
        'WATCHOS_DEPLOYMENT_TARGET' => '10.0',
        'SDKROOT' => 'watchos',
        'TARGETED_DEVICE_FAMILY' => '4',
        'LD_RUNPATH_SEARCH_PATHS' =>
          '$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks',
        'SKIP_INSTALL' => 'YES',
        'GENERATE_INFOPLIST_FILE' => 'NO',
        'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
        'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)',
        'SWIFT_VERSION' => '5.0',
        'CLANG_ENABLE_MODULES' => 'YES',
        'SUPPORTS_MACCATALYST' => 'NO'
      }
    )
  end
end

project.save
puts "Ensured #{watch_name}, #{widgets_name}, Embed Watch Content, and WatchConnectivityBridge"
