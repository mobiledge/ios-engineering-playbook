# Uses the first available iPhone simulator. Override with: make test SIMULATOR=<udid>
SIMULATOR ?= $(shell xcrun simctl list devices available | grep -E '^ +iPhone ' | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}' | head -1)

.PHONY: open test

open:
	xcodegen generate
	open KeychainStorage.xcodeproj

test:
	xcodegen generate
	xcodebuild test -project KeychainStorage.xcodeproj -scheme KeychainStorage -destination 'platform=iOS Simulator,id=$(SIMULATOR)'
