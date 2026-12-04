#!/bin/bash
# Run on a Mac after creating the Xcode project (see README). Needs: xcodebuild, ldid (brew install ldid)
set -e
xcodebuild -project PressMacro.xcodeproj -scheme PressMacro -configuration Release -sdk iphoneos \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
APP=build/Build/Products/Release-iphoneos/PressMacro.app
ldid -Sentitlements.plist "$APP/PressMacro"
rm -rf Payload && mkdir Payload && cp -r "$APP" Payload/
zip -qr PressMacro.tipa Payload && rm -rf Payload
echo "Built PressMacro.tipa -> open it in TrollStore"
