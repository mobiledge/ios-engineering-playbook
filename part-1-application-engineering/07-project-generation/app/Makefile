# The one entry point a laptop and a CI runner both use.
SIMULATOR ?= $(shell xcrun simctl list devices available | grep -E '^ +iPhone ' | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}' | head -1)

.PHONY: bootstrap build test clean

bootstrap:
	@command -v xcodegen >/dev/null || { echo "install XcodeGen: brew install xcodegen"; exit 1; }
	xcodegen generate

build: bootstrap
	xcodebuild -project Medley.xcodeproj -scheme Medley -destination 'generic/platform=iOS Simulator' build

test: bootstrap
	xcodebuild -project Medley.xcodeproj -scheme Medley -destination 'platform=iOS Simulator,id=$(SIMULATOR)' test

clean:
	rm -rf Medley.xcodeproj DerivedData
