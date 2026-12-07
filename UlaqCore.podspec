version_file = File.expand_path('VERSION', __dir__)
sdk_version = File.exist?(version_file) ? File.read(version_file).strip : '1.0.0'

Pod::Spec.new do |s|
  s.name             = 'UlaqCore'
  s.version          = sdk_version
  s.summary          = 'Official Ulaq native iOS SDK (host app + Notification Service Extension).'
  s.description      = <<-DESC
Official Ulaq iOS SDK for device registration, userId fan-out binding, and
HMAC-SHA256 delivery/open receipts. Zero third-party dependencies and safe for
both the main app target and Notification Service Extensions (NSE).
                       DESC
  s.homepage         = 'https://ulaq.io'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Ulaq' => 'dev@ulaq.io' }
  s.source           = { :git => 'https://github.com/ulaqio/ulaq.ios.git', :tag => s.version.to_s }
  s.ios.deployment_target = '15.0'
  s.swift_version    = '5.9'
  s.module_name      = 'UlaqCore'

  s.source_files = 'Sources/UlaqCore/**/*.{swift,h,m}'
  s.resource_bundles = {
    'UlaqCore_Privacy' => ['Sources/UlaqCore/PrivacyInfo.xcprivacy']
  }
end
