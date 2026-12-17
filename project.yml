
name: SigneX

options:
  bundleIdPrefix: com.yourname
  deploymentTarget:
    iOS: "16.0"

packages:
  ZIPFoundation:
    url: https://github.com/weichsel/ZIPFoundation.git
    from: 0.9.18
  ZSign:
    url: https://github.com/zwsn/zsign-ios.git
    branch: main

targets:
  SigneX:
    type: application
    platform: iOS
    sources:
      - path: Sources
        excludes:
          - zsign_bridge.mm
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.yourname.signex
        PRODUCT_NAME: SigneX
        CODE_SIGNING_ALLOWED: "NO"
        SWIFT_VERSION: "5.9"
        IPHONEOS_DEPLOYMENT_TARGET: "16.0"
        GENERATE_INFOPLIST_FILE: "YES"
        INFOPLIST_KEY_CFBundleDisplayName: "SigneX"
        ASSETCATALOG_COMPILER_APPICON_NAME: "AppIcon"
    dependencies:
      - package: ZIPFoundation
      - package: ZSign
        product: ZSign
