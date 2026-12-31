require 'json'

package = JSON.parse(File.read(File.join(__dir__, '..', 'package.json')))

frameworks = ['BoxoSDK.xcframework', 'Lottie.xcframework']
unless frameworks.all? { |name| File.exist?(File.join(__dir__, 'Frameworks', name)) }
  raise 'BoxoSDK for iOS is missing. Run `npm run fetch:ios` in the expo-boxo-sdk folder.'
end

Pod::Spec.new do |s|
  s.name           = 'ExpoBoxoSdk'
  s.version        = package['version']
  s.summary        = package['description']
  s.description    = package['description']
  s.license        = package['license']
  s.author         = package['author']
  s.homepage       = package['homepage']
  s.platforms      = { :ios => '15.0', :tvos => '13.4' }
  s.swift_version  = '5.4'
  s.source         = { git: 'https://github.com/Appboxo/expo-boxo-sdk' }
  s.static_framework = true

  s.dependency 'ExpoModulesCore'

  # BoxoSDK is bundled because its new versions are not published to CocoaPods
  s.vendored_frameworks = frameworks.map { |name| "Frameworks/#{name}" }

  # Swift/Objective-C compatibility
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_COMPILATION_MODE' => 'wholemodule'
  }

  s.source_files = "*.{h,m,swift}"
end
