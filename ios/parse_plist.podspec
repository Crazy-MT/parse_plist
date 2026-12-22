#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint parse_plist.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'parse_plist'
  s.version          = '0.1.0'
  s.summary          = 'Read Apple property lists with Flutter.'
  s.description      = <<-DESC
Read Apple property lists with Flutter.
                       DESC
  s.homepage         = 'https://github.com/Crazy-MT/parse_plist'
  s.license          = { :file => '../LICENSE' }
  s.author           = 'Crazy-MT'
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
