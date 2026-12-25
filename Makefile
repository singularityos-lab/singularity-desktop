APPS ?= all
COMPONENTS ?= $(APPS)
CONTAINER ?= $(shell command -v podman 2>/dev/null || command -v docker 2>/dev/null)
IMAGE ?= singularity-build
BUILD_DIR ?= $(CURDIR)/build
DESTDIR ?=
BUILDER = subprojects/packaging/build
STAGE = $(BUILD_DIR)/root
FPRINT_DRIVERS_DIR = /var/lib/singularity/fprint
GUSB_DIR = subprojects/libgusb
GUSB_BUILD = $(GUSB_DIR)/build
GUSB_STAGE = $(abspath $(GUSB_DIR))/stage
GUSB_REPO = https://github.com/hughsie/libgusb.git
GUSB_TAG = 0.4.9
GUSB_COMMIT = ed31c8134d80d006bd45450e84180be2a7c0742e
GUSB_OPTIONS = --prefix=$(GUSB_STAGE) --libdir=lib --buildtype=release -Dtests=false -Dvapi=false -Ddocs=false -Dintrospection=false -Dumockdev=disabled
LIBFPRINT_DIR = subprojects/libfprint
LIBFPRINT_BUILD = $(LIBFPRINT_DIR)/build
LIBFPRINT_REPO = https://gitlab.freedesktop.org/3v1n0/libfprint.git
LIBFPRINT_TAG = v1.94.9+tod1
LIBFPRINT_COMMIT = d25fa50748d6edf5be0f472f157a3b3020cb4113
LIBFPRINT_OPTIONS = --prefix=/usr --libdir=lib/x86_64-linux-gnu --buildtype=release --pkg-config-path=$(GUSB_STAGE)/lib/pkgconfig -Ddrivers=default -Dtod=true -Dintrospection=false -Ddoc=false -Dgtk-examples=false -Dinstalled-tests=false -Dudev_rules=disabled -Dudev_hwdb=disabled -Dtod_extra_drivers_dir=$(FPRINT_DRIVERS_DIR)/tod-1

.DEFAULT_GOAL := all

all: image
	mkdir -p $(BUILD_DIR)/work $(BUILD_DIR)/out $(STAGE)
	$(CONTAINER) run --rm --security-opt label=disable \
		-v $(CURDIR):/source:ro -v $(BUILD_DIR):/build \
		-e HOME=/build/work/home -e FOUNDATION_HOME=/build/work/packages \
		$(IMAGE) python3 /source/$(BUILDER)/build.py \
		--sources /source/subprojects --source singularity-desktop=/source \
		--work /build/work --out /build/out --root /build/root $(COMPONENTS)

image: $(BUILDER)/Containerfile
	@test -n "$(CONTAINER)" || { echo "Install podman or docker first." >&2; exit 1; }
	$(CONTAINER) build -t $(IMAGE) -f $(BUILDER)/Containerfile $(BUILDER)

$(BUILDER)/Containerfile:
	git submodule update --init --depth 1

native:
	mkdir -p $(BUILD_DIR)/work $(BUILD_DIR)/out $(STAGE)
	python3 $(BUILDER)/build.py --sources subprojects --source singularity-desktop=. \
		--work $(BUILD_DIR)/work --out $(BUILD_DIR)/out --root $(STAGE) $(COMPONENTS)

install:
	@test -d $(STAGE)/usr || { echo "Run make first." >&2; exit 1; }
	mkdir -p $(DESTDIR)/
	cp -a --no-preserve=ownership $(STAGE)/. $(DESTDIR)/
	@if [ -z "$(DESTDIR)" ]; then \
		glib-compile-schemas /usr/share/glib-2.0/schemas; \
		gtk-update-icon-cache -q -f -t /usr/share/icons/hicolor || true; \
		update-desktop-database -q /usr/share/applications || true; \
		systemctl daemon-reload || true; \
	fi

install-fprint:
	bash scripts/install-fprint.sh

install-greeter:
	systemd-sysusers
	systemd-tmpfiles --create
	systemctl enable --force singularity-greeter.service

schemas:
	glib-compile-schemas --strict --dry-run data/

clean:
	rm -rf $(BUILD_DIR) $(LIBFPRINT_BUILD) $(GUSB_BUILD) $(GUSB_STAGE)

$(GUSB_DIR)/meson.build:
	git -c advice.detachedHead=false clone --depth 1 --branch $(GUSB_TAG) $(GUSB_REPO) $(GUSB_DIR)
	test "$$(git -C $(GUSB_DIR) rev-parse HEAD)" = "$(GUSB_COMMIT)"

$(GUSB_BUILD)/build.ninja: | $(GUSB_DIR)/meson.build
	meson setup $(GUSB_BUILD) $(GUSB_DIR) $(GUSB_OPTIONS) || { rm -rf $(GUSB_BUILD); meson setup $(GUSB_BUILD) $(GUSB_DIR) $(GUSB_OPTIONS); }

gusb: $(GUSB_BUILD)/build.ninja
	meson compile -C $(GUSB_BUILD)
	meson install -C $(GUSB_BUILD) --quiet

$(LIBFPRINT_DIR)/meson.build:
	git -c advice.detachedHead=false clone --depth 1 --branch $(LIBFPRINT_TAG) $(LIBFPRINT_REPO) $(LIBFPRINT_DIR)
	test "$$(git -C $(LIBFPRINT_DIR) rev-parse HEAD)" = "$(LIBFPRINT_COMMIT)"
	git -C $(LIBFPRINT_DIR) apply $(CURDIR)/data/fprint/libfprint-tod-extra-dir.patch

$(LIBFPRINT_BUILD)/build.ninja: | gusb $(LIBFPRINT_DIR)/meson.build
	meson setup $(LIBFPRINT_BUILD) $(LIBFPRINT_DIR) $(LIBFPRINT_OPTIONS) || { rm -rf $(LIBFPRINT_BUILD); meson setup $(LIBFPRINT_BUILD) $(LIBFPRINT_DIR) $(LIBFPRINT_OPTIONS); }

libfprint: gusb $(LIBFPRINT_BUILD)/build.ninja
	meson compile -C $(LIBFPRINT_BUILD)
	meson install -C $(LIBFPRINT_BUILD) --destdir $(abspath $(LIBFPRINT_BUILD))/stage --quiet

libfprint-test: libfprint
	LD_LIBRARY_PATH=$(GUSB_STAGE)/lib meson test -C $(LIBFPRINT_BUILD) --print-errorlogs --no-suite data

.PHONY: all image native install install-fprint install-greeter schemas gusb libfprint libfprint-test clean
