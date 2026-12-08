MODE := $(if $(RELEASE),release,debug)
JOBS ?= $(shell nproc 2>/dev/null || echo 4)

LINUX_DIR := build/$(MODE)/linux
WIN_DIR   := build/$(MODE)/windows

.PHONY: all linux windows release dev run clean

all: windows linux

$(LINUX_DIR)/.configured:
	cmake --preset linux-$(MODE)
	@touch $@

$(WIN_DIR)/.configured:
	cmake --preset windows-$(MODE)
	@touch $@

linux: $(LINUX_DIR)/.configured
	cmake --build --preset linux-$(MODE) --parallel $(JOBS)

windows: $(WIN_DIR)/.configured
	cmake --build --preset windows-$(MODE) --parallel $(JOBS)

release:
	$(MAKE) RELEASE=1 all

run: windows
	./$(WIN_DIR)/Ceraph.exe

dev: linux
	./$(LINUX_DIR)/ceraph

clean:
	rm -rf build
