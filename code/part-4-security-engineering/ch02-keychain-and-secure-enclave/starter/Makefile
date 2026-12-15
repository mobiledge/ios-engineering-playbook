XCODEGEN := $(shell PATH="/opt/homebrew/bin:/usr/local/bin:$$PATH" command -v xcodegen)
SIMULATOR ?= $(shell xcrun simctl list devices available | grep -E '^ +iPhone ' | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}' | head -1)

.PHONY: bootstrap build test clean

bootstrap:
	@test -n "$(XCODEGEN)" || { echo "install XcodeGen: brew install xcodegen"; exit 1; }
	"$(XCODEGEN)" generate

build: bootstrap
	xcodebuild -project KeychainLab.xcodeproj -scheme KeychainLab -destination 'generic/platform=iOS Simulator' build

test: bootstrap
	xcodebuild -project KeychainLab.xcodeproj -scheme KeychainLab -destination 'platform=iOS Simulator,id=$(SIMULATOR)' test

clean:
	rm -rf KeychainLab.xcodeproj DerivedData
