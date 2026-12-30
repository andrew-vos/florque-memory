# Florque Memory — 100% Blood-Native Build & Lifecycle Makefile (Zero Python)
BLOOD_VERSION := 0.0.26
BLOOD_SHA256_MACOS_ARM64  := d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028
BLOOD_SHA256_LINUX_X86_64 := 48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
BLOOD_SHA256_LINUX_ARM64  := 5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870

TOOLCHAIN_ROOT := $(CURDIR)/.toolchain
BLOOD_DIR      := $(TOOLCHAIN_ROOT)/blood-$(BLOOD_VERSION)
BLOOD_CACHE    ?= /tmp/florque-blood-cache-$(BLOOD_VERSION)
BLOOD          := $(BLOOD_DIR)/blood
DIST_DIR       := $(CURDIR)/dist
MEM_BIN        := $(DIST_DIR)/mem
UI_PORT        ?= 8420

.PHONY: all setup check lint test build build-linux-musl doctor ui serve install-local video video-check video-lint clean

all: build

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

# Cross-compile static zero-libc/musl Linux single binaries (for FROM scratch containers & Linux releases)
build-linux-musl: setup
	@mkdir -p "$(DIST_DIR)"
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" build --target x86_64-unknown-linux-musl --opt z --lto full -o "$(DIST_DIR)/mem-linux-x86_64-musl"
	@cd "$(CURDIR)/blood" && BLOOD_CACHE_DIR="$(BLOOD_CACHE)" "$(BLOOD)" build --target aarch64-unknown-linux-musl --opt z --lto full -o "$(DIST_DIR)/mem-linux-arm64-musl"
	@ls -lh "$(DIST_DIR)/mem-linux-"*

doctor: build
	@"$(MEM_BIN)" doctor

ui: build
	@"$(MEM_BIN)" ui --port "$(UI_PORT)"

serve: build
	@"$(MEM_BIN)" serve --port "$(UI_PORT)"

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
	"$(MEM_BIN)" install -y --dir "$(CURDIR)"

clean:
	@rm -rf "$(DIST_DIR)"

video-check:
	@"$(CURDIR)/video/build_video.sh" check

video-lint:
	@"$(CURDIR)/video/build_video.sh" lint

video:
	@"$(CURDIR)/video/build_video.sh" render "$(DIST_DIR)/florque-memory-demo.mp4"
