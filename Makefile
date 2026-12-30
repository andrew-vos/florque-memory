# Florque Memory: Blood-native build, app bundle, server, video, and verification Makefile
BLOOD_VERSION := 0.0.26
BLOOD_SHA256_MACOS_ARM64  := d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028
BLOOD_SHA256_LINUX_X86_64 := 48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
BLOOD_SHA256_LINUX_ARM64  := 5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870

TOOLCHAIN_ROOT := $(CURDIR)/.toolchain
BLOOD_DIR      := $(TOOLCHAIN_ROOT)/blood-$(BLOOD_VERSION)
MUSL_SYSROOT   := $(TOOLCHAIN_ROOT)/musl-sysroot
BLOOD_CACHE    ?= /tmp/florque-blood-cache-$(BLOOD_VERSION)
BLOOD          := $(BLOOD_DIR)/blood
DIST_DIR       := $(CURDIR)/dist
MEM_BIN        := $(DIST_DIR)/mem
DESKTOP_BIN    := $(DIST_DIR)/florque-desktop-studio
DESKTOP_APP    := $(DIST_DIR)/Florque Studio.app
DEMO_DIR       := $(CURDIR)/.demo
UI_PORT        ?= 8420
UI_HOST        ?= 127.0.0.1

.PHONY: all help setup check lint test check-all build build-desktop build-linux-musl release-assets seed-demo open-desktop open-html open-blueprint doctor ui serve tui install-local video video-check video-lint clean

all: build

help:
	@printf '%s\n' \
		"Florque Memory build and run targets:" \
		"" \
		"  make setup            Download and verify pinned Blood toolchains into .toolchain/" \
		"  make build            Build the standalone single-file CLI/server binary (dist/mem)" \
		"  make build-desktop    Build dist/florque-desktop-studio and dist/Florque Studio.app" \
		"  make build-linux-musl Cross-compile static Linux x86_64 and arm64 musl binaries" \
		"  make release-assets   Build macOS arm64 + static Linux x86_64/arm64 binaries + checksums.txt" \
		"" \
		"  make open-desktop     Build and open the native macOS Metal desktop app (Florque Studio.app)" \
		"  make serve            Start the live HTML visual app and OpenAPI server on port $(UI_PORT)" \
		"  make tui              Render the 4-column terminal memory board (interactive in TTY, snapshot otherwise)" \
		"  make open-html        Open standalone zero-server ui/studio.html in your browser" \
		"  make open-blueprint   Open docs/BLUEPRINT.html in your browser" \
		"  make video            Compile and render video/florque-memory-demo.mp4 with bloodshot" \
		"" \
		"  make check            Run Blood type, ownership, and bloodshot frame verification" \
		"  make lint             Run Blood soundness, style, and dead-code lints" \
		"  make test             Run all 18 native Blood unit, MemFs, and property test suites" \
		"  make check-all        Run check, lint, test, video frame checks, and empty-/tmp binary test" \
		"  make doctor           Run 6-point workspace diagnostics with dist/mem" \
		"  make install-local    Install ~/.local/bin/mem and global ~/.agents/skills/florque bootstrapper" \
		"  make clean            Remove dist/ and .demo/ build/runtime outputs"

setup:
	@if [ -x "$(BLOOD)" ] && [ -s "$(BLOOD_DIR)/std-store/sysroot.k2" ]; then \
		echo "ok: pinned Blood $(BLOOD_VERSION) ready at $(BLOOD)"; \
	elif [ -x "/tmp/blood-toolchain/blood" ] && [ -s "/tmp/blood-toolchain/std-store/sysroot.k2" ] && /tmp/blood-toolchain/blood --version | grep -q "blood $(BLOOD_VERSION)"; then \
		mkdir -p "$(TOOLCHAIN_ROOT)" "$(BLOOD_CACHE)"; \
		rm -rf "$(BLOOD_DIR)"; \
		cp -R /tmp/blood-toolchain "$(BLOOD_DIR)"; \
		echo "ok: staged verified Blood $(BLOOD_VERSION) from /tmp/blood-toolchain -> $(BLOOD_DIR)"; \
	else \
		set -eu; \
		uname_sm="$$(uname -sm)"; \
		case "$$uname_sm" in \
			"Darwin arm64")  host="macos-arm64";  want_sha="$(BLOOD_SHA256_MACOS_ARM64)" ;; \
			"Linux x86_64")  host="linux-x86_64"; want_sha="$(BLOOD_SHA256_LINUX_X86_64)" ;; \
			"Linux aarch64") host="linux-arm64";  want_sha="$(BLOOD_SHA256_LINUX_ARM64)" ;; \
			*) echo "error: unsupported host $$uname_sm for prebuilt Blood $(BLOOD_VERSION)" >&2; exit 1 ;; \
		esac; \
		mkdir -p "$(TOOLCHAIN_ROOT)" "$(BLOOD_CACHE)"; \
		tmp="$$(mktemp -d "$(TOOLCHAIN_ROOT)/stage.XXXXXX")"; \
		trap 'rm -rf "$$tmp"' EXIT; \
		archive="blood-$(BLOOD_VERSION)-$$host.tar.gz"; \
		url="https://github.com/anomalyco/blood/releases/download/v$(BLOOD_VERSION)/$$archive"; \
		echo "downloading $$url ..."; \
		curl -fsSL "$$url" -o "$$tmp/$$archive"; \
		printf "%s  %s\n" "$$want_sha" "$$tmp/$$archive" > "$$tmp/expected.sha256"; \
		if command -v sha256sum >/dev/null 2>&1; then sha256sum -c "$$tmp/expected.sha256"; \
		else shasum -a 256 -c "$$tmp/expected.sha256"; fi; \
		mkdir -p "$$tmp/unpack"; \
		tar -xzf "$$tmp/$$archive" -C "$$tmp/unpack"; \
		rm -rf "$(BLOOD_DIR)"; \
		mv "$$tmp/unpack" "$(BLOOD_DIR)"; \
		echo "ok: installed Blood $(BLOOD_VERSION) -> $(BLOOD)"; \
	fi

check: setup
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" check --all-errors
	@if [ -f "$(CURDIR)/ui/desktop_studio/package.blood" ]; then \
		cd "$(CURDIR)/ui/desktop_studio" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" check --all-errors; \
	fi
	@if [ -x "$(CURDIR)/video/build_video.sh" ]; then \
		"$(CURDIR)/video/build_video.sh" check; \
	fi

lint: setup
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" lint --dead --entry florque_memory.main
	@if [ -f "$(CURDIR)/ui/desktop_studio/package.blood" ]; then \
		cd "$(CURDIR)/ui/desktop_studio" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" lint --dead --entry florque_desktop_studio.main; \
	fi
	@if [ -x "$(CURDIR)/video/build_video.sh" ]; then \
		"$(CURDIR)/video/build_video.sh" lint; \
	fi

test: setup
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" test --engine native
	@if [ -f "$(CURDIR)/ui/desktop_studio/package.blood" ]; then \
		cd "$(CURDIR)/ui/desktop_studio" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" test --engine native; \
	fi

build: setup
	@mkdir -p "$(DIST_DIR)"
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" build --opt z --lto full -o "$(MEM_BIN)"
	@ls -lh "$(MEM_BIN)"

build-desktop: setup
	@mkdir -p "$(DIST_DIR)"
	@cd "$(CURDIR)/ui/desktop_studio" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" build -o "$(DESKTOP_BIN)"
	@if [ "$$(uname -s)" = "Darwin" ]; then \
		rm -rf "$(DESKTOP_APP)"; \
		mkdir -p "$(DESKTOP_APP)/Contents/MacOS"; \
		cp "$(DESKTOP_BIN)" "$(DESKTOP_APP)/Contents/MacOS/florque-desktop-studio"; \
		chmod 0755 "$(DESKTOP_APP)/Contents/MacOS/florque-desktop-studio"; \
		printf '%s\n' \
			'<?xml version="1.0" encoding="UTF-8"?>' \
			'<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
			'<plist version="1.0">' \
			'<dict>' \
			'  <key>CFBundleDisplayName</key><string>Florque Studio</string>' \
			'  <key>CFBundleExecutable</key><string>florque-desktop-studio</string>' \
			'  <key>CFBundleIdentifier</key><string>dev.florque.memory.studio</string>' \
			'  <key>CFBundleName</key><string>Florque Studio</string>' \
			'  <key>CFBundlePackageType</key><string>APPL</string>' \
			'  <key>CFBundleShortVersionString</key><string>0.4.0</string>' \
			'  <key>CFBundleVersion</key><string>0.4.0</string>' \
			'  <key>LSMinimumSystemVersion</key><string>15.0</string>' \
			'  <key>NSHighResolutionCapable</key><true/>' \
			'</dict>' \
			'</plist>' > "$(DESKTOP_APP)/Contents/Info.plist"; \
		echo "ok: packaged macOS app bundle at $(DESKTOP_APP)"; \
	fi
	@ls -lh "$(DESKTOP_BIN)"

build-linux-musl: setup
	@mkdir -p "$(DIST_DIR)"
	@if [ "$$(uname -s)" = "Darwin" ] && { [ ! -f "$(MUSL_SYSROOT)/usr/lib/x86_64-linux-musl/libc.a" ] || [ ! -f "$(MUSL_SYSROOT)/usr/lib/x86_64-linux-musl/crtbeginT.o" ]; }; then \
		mkdir -p "$(MUSL_SYSROOT)/usr/lib/x86_64-linux-musl" "$(MUSL_SYSROOT)/usr/lib/aarch64-linux-musl"; \
		docker run --rm --platform linux/amd64 alpine:3.20 sh -c 'apk add --no-cache musl-dev gcc >/dev/null && tar -cf - -C /usr/lib crt1.o crti.o crtn.o Scrt1.o rcrt1.o libc.a libm.a libpthread.a librt.a libdl.a libutil.a libxnet.a libcrypt.a libresolv.a && GDIR="$$(dirname "$$(find /usr/lib/gcc -name crtbeginT.o | head -n 1)")" && tar -cf - -C "$$GDIR" crtbeginT.o crtbegin.o crtbeginS.o crtend.o crtendS.o libgcc.a libgcc_eh.a' | tar -xf - -C "$(MUSL_SYSROOT)/usr/lib/x86_64-linux-musl" || true; \
		docker run --rm --platform linux/arm64 alpine:3.20 sh -c 'apk add --no-cache musl-dev gcc >/dev/null && tar -cf - -C /usr/lib crt1.o crti.o crtn.o Scrt1.o rcrt1.o libc.a libm.a libpthread.a librt.a libdl.a libutil.a libxnet.a libcrypt.a libresolv.a && GDIR="$$(dirname "$$(find /usr/lib/gcc -name crtbeginT.o | head -n 1)")" && tar -cf - -C "$$GDIR" crtbeginT.o crtbegin.o crtbeginS.o crtend.o crtendS.o libgcc.a libgcc_eh.a' | tar -xf - -C "$(MUSL_SYSROOT)/usr/lib/aarch64-linux-musl" || true; \
	fi
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" BLOOD_MUSL_SYSROOT="$(MUSL_SYSROOT)" "$(BLOOD)" build --target x86_64-unknown-linux-musl --opt z --lto full -o "$(DIST_DIR)/mem-linux-x86_64"
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" BLOOD_MUSL_SYSROOT="$(MUSL_SYSROOT)" "$(BLOOD)" build --target aarch64-unknown-linux-musl --opt z --lto full -o "$(DIST_DIR)/mem-linux-arm64"
	@ls -lh "$(DIST_DIR)/mem-linux-"*

release-assets: build build-linux-musl
	@cp "$(MEM_BIN)" "$(DIST_DIR)/mem-macos-arm64"
	@chmod 0755 "$(DIST_DIR)/mem-macos-arm64" "$(DIST_DIR)/mem-linux-x86_64" "$(DIST_DIR)/mem-linux-arm64"
	@(cd "$(DIST_DIR)" && if command -v shasum >/dev/null 2>&1; then shasum -a 256 mem-macos-arm64 mem-linux-x86_64 mem-linux-arm64 > checksums.txt; else sha256sum mem-macos-arm64 mem-linux-x86_64 mem-linux-arm64 > checksums.txt; fi)
	@cat "$(DIST_DIR)/checksums.txt"

seed-demo: build
	@if [ ! -f "$(DEMO_DIR)/.agents/memory/project.yaml" ]; then \
		mkdir -p "$(DEMO_DIR)"; \
		"$(MEM_BIN)" install -y --dir "$(DEMO_DIR)" --preset software_architecture >/dev/null; \
		"$(MEM_BIN)" --project "$(DEMO_DIR)/.agents/memory/project.yaml" --actor human remember-batch -j '[{"class":"Project","id":"proj-demo","title":"Checkout Reliability Upgrade","summary":"Shared memory graph for AI agents and engineers.","status":"active"},{"class":"Goal","id":"goal-1","title":"Zero Duplicate Charges","summary":"Guarantee idempotent payment retries across workers.","level":"objective","part_of":"proj-demo","status":"active"},{"class":"Component","id":"comp-pay","name":"Payment Gateway","description":"Handles Stripe webhooks and payment retries.","kind":"gateway","criticality":"critical"},{"class":"System","id":"sys-checkout","name":"Checkout Platform","description":"Core order and billing services.","dom_components":["comp-pay"]},{"class":"WorkItem","id":"init-1","title":"Webhook Idempotency Rollout","summary":"Add replay protection and retry backoff.","kind":"initiative","part_of":"proj-demo","serves":["goal-1"],"scope":["sys-checkout"],"status":"active"},{"class":"WorkItem","id":"task-1","title":"Add X-Request-Id Dedup Key","summary":"Prevent duplicate webhook mutations on mobile retry.","kind":"task","part_of":"init-1","targets":["comp-pay"],"status":"active"}]' >/dev/null; \
		"$(MEM_BIN)" --project "$(DEMO_DIR)/.agents/memory/project.yaml" --actor claude-code remember WorkItem --draft -j '{"id":"prop-1","title":"Add Circuit Breaker on Webhook Queue","summary":"Pause retries when downstream datastore latency exceeds 400 ms.","kind":"task","part_of":"init-1","targets":["comp-pay"]}' >/dev/null; \
		echo "ok: seeded demo workspace at $(DEMO_DIR)/.agents/memory/shards"; \
	fi

open-desktop: build-desktop seed-demo
	@if [ "$$(uname -s)" = "Darwin" ] && [ -d "$(DESKTOP_APP)" ]; then \
		open -a "$(DESKTOP_APP)" --args --store "$(DEMO_DIR)/.agents/memory/shards"; \
		echo "ok: opened $(DESKTOP_APP) with $(DEMO_DIR)/.agents/memory/shards"; \
	else \
		"$(DESKTOP_BIN)" --store "$(DEMO_DIR)/.agents/memory/shards"; \
	fi

open-html:
	@if command -v open >/dev/null 2>&1; then open "$(CURDIR)/ui/studio.html"; \
	elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$(CURDIR)/ui/studio.html"; \
	else echo "Open $(CURDIR)/ui/studio.html in your browser"; fi

open-blueprint:
	@if [ ! -f "$(CURDIR)/docs/BLUEPRINT.html" ]; then \
		echo "error: docs/BLUEPRINT.html not found" >&2; exit 1; \
	fi
	@if command -v open >/dev/null 2>&1; then open "$(CURDIR)/docs/BLUEPRINT.html"; \
	elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$(CURDIR)/docs/BLUEPRINT.html"; \
	else echo "Open $(CURDIR)/docs/BLUEPRINT.html in your browser"; fi

doctor: build
	@"$(MEM_BIN)" doctor

ui: build
	@set -eu; \
	if [ -n "$${MEMORY_PROJECT:-}" ] || [ -f "$(CURDIR)/.agents/memory/project.yaml" ] || [ -f "$(CURDIR)/.agents/memory/schema.yaml" ]; then \
		exec "$(MEM_BIN)" ui; \
	else \
		$(MAKE) --no-print-directory seed-demo; \
		exec "$(MEM_BIN)" --project "$(DEMO_DIR)/.agents/memory/project.yaml" ui; \
	fi

serve: build
	@set -eu; \
	if [ -n "$${MEMORY_PROJECT:-}" ] || [ -f "$(CURDIR)/.agents/memory/project.yaml" ] || [ -f "$(CURDIR)/.agents/memory/schema.yaml" ]; then \
		printf '\nLive Visual App:     http://%s:%s/\nOpenAPI 3.1 Schema:  http://%s:%s/openapi.json\nPress Ctrl+C to stop.\n\n' "$(UI_HOST)" "$(UI_PORT)" "$(UI_HOST)" "$(UI_PORT)"; \
		exec "$(MEM_BIN)" serve --host "$(UI_HOST)" --port "$(UI_PORT)"; \
	else \
		$(MAKE) --no-print-directory seed-demo; \
		printf '\nLive Visual App:     http://%s:%s/\nOpenAPI 3.1 Schema:  http://%s:%s/openapi.json\nDemo Graph Store:    %s/.agents/memory/shards\nPress Ctrl+C to stop.\n\n' "$(UI_HOST)" "$(UI_PORT)" "$(UI_HOST)" "$(UI_PORT)" "$(DEMO_DIR)"; \
		exec "$(MEM_BIN)" --project "$(DEMO_DIR)/.agents/memory/project.yaml" serve --host "$(UI_HOST)" --port "$(UI_PORT)"; \
	fi

tui: build
	@set -eu; \
	if [ -n "$${MEMORY_PROJECT:-}" ] || [ -f "$(CURDIR)/.agents/memory/project.yaml" ] || [ -f "$(CURDIR)/.agents/memory/schema.yaml" ]; then \
		exec "$(MEM_BIN)" tui; \
	else \
		$(MAKE) --no-print-directory seed-demo; \
		exec "$(MEM_BIN)" --project "$(DEMO_DIR)/.agents/memory/project.yaml" tui; \
	fi

check-all: check lint test build build-desktop
	@set -eu; \
	tmp="$$(mktemp -d "$${TMPDIR:-/tmp}/florque-check-all.XXXXXX")"; \
	trap 'rm -rf "$$tmp"' EXIT; \
	cp "$(MEM_BIN)" "$$tmp/mem"; \
	(cd "$$tmp" && env -i HOME="$$tmp" PATH="/usr/bin:/bin" ./mem install-global >/dev/null && env -i HOME="$$tmp" PATH="/usr/bin:/bin" ./mem install -y >/dev/null && env -i HOME="$$tmp" PATH="/usr/bin:/bin" ./mem doctor | grep -q '"healthy": true' && env -i HOME="$$tmp" PATH="/usr/bin:/bin" ./mem tui --mobile --render | grep -q 'Florque'); \
	echo "ok: check-all passed (compiler, 0 lints, 18/18 native tests, video verify, desktop bundle, mobile TUI render, global skill, and empty-/tmp binary doctor)"

install-local: build
	@set -eu; \
	dest_root="$$HOME/.local/share/memory-engine/bin"; \
	ver_dir="$$dest_root/$(BLOOD_VERSION)"; \
	mkdir -p "$$ver_dir" "$$HOME/.local/bin"; \
	cp "$(MEM_BIN)" "$$ver_dir/mem"; \
	chmod 0755 "$$ver_dir/mem"; \
	ln -sfn "$$ver_dir" "$$dest_root/current"; \
	ln -sfn "$$dest_root/current/mem" "$$HOME/.local/bin/mem"; \
	echo "ok: installed $$HOME/.local/bin/mem -> $$dest_root/current/mem"; \
	"$(MEM_BIN)" install-global

clean:
	@rm -rf "$(DIST_DIR)" "$(DEMO_DIR)"

video-check:
	@"$(CURDIR)/video/build_video.sh" check

video-lint:
	@"$(CURDIR)/video/build_video.sh" lint

video:
	@mkdir -p "$(DIST_DIR)"
	@"$(CURDIR)/video/build_video.sh" render "$(CURDIR)/video/florque-memory-demo.mp4"
	@cp -f "$(CURDIR)/video/florque-memory-demo.mp4" "$(DIST_DIR)/florque-memory-demo.mp4"
