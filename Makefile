# SPDX-License-Identifier: GPL-2.0-or-later

.PHONY: setup build clean reset

build:
	@bash scripts/build.sh build

setup:
	@bash scripts/build.sh setup

clean:
	@bash scripts/build.sh clean

reset:
	@bash scripts/build.sh reset

