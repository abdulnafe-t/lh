# ==============================================================================
# === Variables
# ==============================================================================

target_name := lh

# --- Build configurations -----------------------------------------------------

configs     := deb rel win_rel win_deb
win_configs := $(filter win_%,$(configs))

# --- Compiler settings --------------------------------------------------------

CXX := clang++
CC  := clang

compiler := $(CXX)

objext     := o
libext     := a
win_objext := obj
win_libext := lib
win_exeext := .exe

$(foreach c,$(configs),$(eval $(c)_objext := \
  $(if $(filter $(win_configs),$(c)),$(win_objext),$(objext))))

LDFLAGS += -fuse-ld=lld
LDLIBS  += -lisocline

CPPFLAGS += -I$(src_dir)

BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra	\
-Wconversion -Wsign-conversion -Wnrvo -Wtype-limits

ifneq ($(MAKE_TERMERR),)
BASE_CXXFLAGS += -fdiagnostics-color=always
endif

REL_CXXFLAGS  ?= -O3 -DNDEBUG
DEB_CXXFLAGS ?= -O0 -DDEBUG -ggdb3 -fsanitize=address,undefined	\
-fno-omit-frame-pointer -fno-sanitize-recover=all

dep_flags = -MT "$@" -MMD -MP -MF "$(basename $@).Td"
cdb_flags = -MJ "$(basename $@).Tjson"

rel_flags := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
deb_flags := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

WIN_CXXFLAGS += --target=x86_64-windows-msvc -D_CRT_SECURE_NO_WARNINGS	\
-fms-runtime-lib=dll

win_rel_flags := $(rel_flags) $(WIN_CXXFLAGS)
win_deb_flags := $(deb_flags) $(WIN_CXXFLAGS)

# --- Files & directories ------------------------------------------------------

src_dir   := src
build_dir := build
test_dir  := tests
lib_dir   := lib

rel_dir     := $(build_dir)/release
deb_dir     := $(build_dir)/debug
win_rel_dir := $(build_dir)/win
win_deb_dir := $(build_dir)/win-debug

build_lib_dir := $(build_dir)/$(lib_dir)

msvc_lib_dir  := $(lib_dir)/msvc
msvc_wine_dir := $(lib_dir)/msvc-wine

cdb := compile_commands.json

PREFIX     ?= $(HOME)/.local
ins_dir    := $(PREFIX)/bin
ins_target := $(ins_dir)/$(target_name)

sources  := $(shell find $(src_dir) -name "*.cpp")
src_dirs := $(shell find $(src_dir) -type d)

define prepare
$(1)_target  := $($(1)_dir)/$(target_name)$(2)
$(1)_objects := $$(patsubst					\
$(src_dir)/%.cpp,$($(1)_dir)/%.$($(1)_objext),$(sources))
$(1)_deps    := $$($(1)_objects:.$($(1)_objext)=.d)
$(1)_cdbs    := $$($(1)_objects:.$($(1)_objext)=.json)
endef

$(foreach c,$(configs),$(eval $(call prepare,$(c),$(if $(filter	\
  $(win_configs),$(c)),$(win_exeext)))))

# --- Make flags ---------------------------------------------------------------

ifeq ($(filter -j% --jobs=%,$(MAKEFLAGS)),)
MAKEFLAGS += --jobs=$(shell nproc)
endif

ifeq ($(filter run run-release run-debug run-tests check win msvc-wine,$(MAKECMDGOALS)),)
MAKEFLAGS += --output-sync=line
endif

MAKEFLAGS += --no-builtin-rules

## Set this variable to a non-empty value to get verbose output, e.g. ‘make V=1 all’
V :=

.SHELLFLAGS := -o pipefail -c

# ==============================================================================
# === Rules
# ==============================================================================

.DELETE_ON_ERROR:
.SECONDEXPANSION:

.DEFAULT_GOAL := all

.PHONY: all
## Build lh
all: debug

$(V).SILENT:

# --- Canned recipes -----------------------------------------------------------

define compile
$(comp_env) $(compiler) -o "$@" -c "$<" $(CPPFLAGS) $(build_flags) $(dep_flags) $(cdb_flags)
endef

define postcompile
mv -f "$(basename $@).Td" "$(basename $@).d"                         &&  \
$(if $(cdb_flags),mv -f "$(basename $@).Tjson" "$(basename $@).json" &&) \
touch "$@"                                                           &&  \
$(message) Compiled "$@"
endef

define link
$(comp_env) $(compiler) $(build_flags) $(LDFLAGS) -o "$@" $(filter %.o %.obj %.a %.lib,$^)	\
$(LDLIBS)
endef

define postlink
sed -e '1s/^/[\n/' -e '$$s/,$$/\n]/'                                          \
$(addsuffix .json,$(basename $(filter %.o %.obj,$^))) > "$(dir $@)"$(cdb)  && \
$(message) Generated "$(dir $@)$(cdb)"                                     && \
ln -fsr "$(dir $@)"$(cdb) .                                                && \
$(message) "`tput bold`:: Top-level $(cdb) now points to"                     \
"$(dir $@)$(cdb)`tput sgr0`"                                               && \
touch "$@"                                                                 && \
$(message) Linked "$@"
endef

define archive
	$(AR) rcs "$@" "$<"
	$(message) Archived "$@"
endef

define build
$($(1)_target): build_flags = $($(1)_flags)
$($(1)_target): $($(1)_objects) $(src_dirs) \
$($(1)_dir)/$(cdb) | $$$$(dir $$$$@) $(cdb)
	$$(link)
	$$(postlink)

$($(1)_dir)/%.$($(1)_objext): build_flags = $($(1)_flags)
$($(1)_dir)/%.$($(1)_objext): $(src_dir)/%.cpp $($(1)_dir)/%.d Makefile	\
$($(1)_dir)/%.json | $$$$(dir $$$$@)
	$$(compile)
	$$(postcompile)

$($(1)_deps):
$($(1)_cdbs):
$($(1)_dir)/$(cdb):
endef

define remove
$(if $(wildcard $(1)),
$(RM) -r -- "$(1)" && $(message) Removed "$(1)")
endef

define message
printf '%-15s %s\n'
endef

define win_env
BIN=$(msvc_lib_dir)/bin/x64 . "$(msvc_wine_dir)"/msvcenv-native.sh &&
endef

# --- Directories --------------------------------------------------------------

%/:
	mkdir -p "$@" && $(message) Created "$@"

# --- Build --------------------------------------------------------------------

.PHONY: release
## Build in release mode
release: $(rel_target)

$(rel_target): LDFLAGS += -s

.PHONY: debug
## Build in debug mode
debug: $(deb_target)

.PHONY: win
## Cross-compile for 64-bit Windows
win: $(win_rel_target)
$(win_rel_target): comp_env = $(win_env)

.PHONY: win-debug
## Cross-compile for 64-bit Windows with debug symbols
win-debug: $(win_deb_target)
$(win_deb_target): comp_env = $(win_env)

$(foreach c,$(configs),$(eval $(call build,$(c))))

$(cdb):

# --- Run ----------------------------------------------------------------------

.PHONY: run
## Equivalent to ‘make run-debug’
run: run-debug

.PHONY: run-release
## Run the release build; build it first if necessary
run-release: $(rel_target)
	"./$(rel_target)"

.PHONY: run-debug
## Run the debug build; build it first if necessary
run-debug: $(deb_target)
	"./$(deb_target)"

# --- Install ------------------------------------------------------------------

.PHONY: install
## Install the release build on the system; build it first if necessary
install: $(ins_target)

$(ins_target): $(rel_target) | $$(dir $$@)
	install -m 755 -- "$(rel_target)" "$(ins_target)" && \
	$(message) Installed "$(ins_target)"

.PHONY: uninstall
## Uninstall lh
uninstall:
	$(if $(wildcard $(ins_target)), \
	$(call remove,$(ins_target)))

# --- Static analysis ----------------------------------------------------------

.PHONY: check
## Run static analysis, unit-tests and linting tools
check: debug tidy cppcheck run-tests

.PHONY: tidy
## Run clang-tidy
tidy: debug
	$(message) "Analyzing with" "clang-tidy..."
	run-clang-tidy -quiet -hide-progress -warnings-as-errors="*" $(sources)
	$(message) "Analyzing with" "clang-tidy... done"

.PHONY: tidy-diff
## Run clang-tidy only on staged changes
tidy-diff: debug
	$(message) "Analyzing with" "clang-tidy-diff..."
	git diff --cached -U0 --diff-filter=ACMR |			\
/usr/share/clang/clang-tidy-diff.py -p1 -quiet -warnings-as-errors="*"
	$(message) "Analyzing with" "clang-tidy-diff... done"

.PHONY: cppcheck
## Run cppcheck
cppcheck: debug | .cppcheck/
	$(message) "Analyzing with" "cppcheck..."
	cppcheck --project=$(cdb) --quiet --cppcheck-build-dir=.cppcheck	\
--check-level=exhaustive --enable=all --suppress=missingIncludeSystem		\
--suppress=checkersReport -I$(src_dir) -I$(test_dir) -I$(lib_dir)		\
--error-exitcode=1
	$(message) "Analyzing with" "cppcheck... done"

# --- Clean --------------------------------------------------------------------

.PHONY: clean
## Remove all build artifacts except external libraries
clean:
	$(call remove,$(rel_dir))
	$(call remove,$(deb_dir))
	$(call remove,$(win_rel_dir))
	$(call remove,$(win_deb_dir))
	$(call remove,$(cdb))

.PHONY: distclean
## Remove all build artifacts
distclean:
	$(call remove,$(build_dir))
	$(call remove,$(cdb))

# --- Init ---------------------------------------------------------------------

.PHONY: init
## Initialize the package for building
init: init-lib

# --- Help ---------------------------------------------------------------------

.PHONY: help
## Show this help message
help:
	echo "$$(tput bold)Available rules:$$(tput sgr0)"
	echo
	sed -n -e "/^## / { \
		h; \
		s/.*//; \
		:doc" \
		-e "H; \
		n; \
		s/^## //; \
		t doc" \
		-e "s/:.*//; \
		G; \
		s/\\n## /---/; \
		s/\\n/ /g; \
		p; \
	}" ${MAKEFILE_LIST} \
	| awk -F '---' \
		-v ncol=$$(tput cols </dev/tty || echo 80) \
		-v indent=18 \
		-v col_on="$$(tput bold)" \
		-v col_off="$$(tput sgr0)" \
	'{ \
		printf "%s%*s%s ", col_on, -indent, $$1, col_off; \
		n = split($$2, words, " "); \
		line_length = ncol - indent; \
		for (i = 1; i <= n; i++) { \
			line_length -= length(words[i]) + 1; \
			if (line_length <= 0) { \
				line_length = ncol - indent - length(words[i]) - 1; \
				printf "\n%*s ", -indent, " "; \
			} \
			printf "%s ", words[i]; \
		} \
		printf "\n"; \
	}'

include $(foreach c,$(configs),$(wildcard $($(c)_deps)))
include $(test_dir)/tests.mk
include $(lib_dir)/lib.mk
