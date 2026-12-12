# ==============================================================================
# === Variables
# ==============================================================================

TARGET_NAME := lh

# --- Build configurations -----------------------------------------------------

CONFIGS := DEB REL ASAN WIN_REL WIN_DEB
WIN_CONFIGS := $(filter WIN_%,$(CONFIGS))

# --- Compiler settings --------------------------------------------------------

CXX := clang++
CC  := clang

COMPILER := $(CXX)

OBJEXT      := o
LIBEXT      := a
WIN_OBJEXT := obj
WIN_LIBEXT := lib
WIN_EXEEXT := .exe

$(foreach c,$(CONFIGS),$(eval $(c)_OBJEXT := \
  $(if $(filter $(WIN_CONFIGS),$(c)),$(WIN_OBJEXT),$(OBJEXT))))

LDFLAGS += -fuse-ld=lld
LDLIBS  += -lisocline

CPPFLAGS += -I$(SRC_DIR)

BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra	\
-Wconversion -Wsign-conversion -Wnrvo -Wtype-limits

ifneq ($(MAKE_TERMERR),)
BASE_CXXFLAGS += -fdiagnostics-color=always
endif

REL_CXXFLAGS  ?= -O3 -DNDEBUG
DEB_CXXFLAGS  ?= -O0 -DDEBUG -ggdb3

DEP_FLAGS = -MT "$@" -MMD -MP -MF "$(basename $@).Td"
CDB_FLAGS = -MJ "$(basename $@).Tjson"

REL_FLAGS := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
DEB_FLAGS := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

ASAN_FLAGS := $(DEB_FLAGS) -fsanitize=address,undefined -fno-omit-frame-pointer	\
-fno-sanitize-recover=all

WIN_CXXFLAGS += --target=x86_64-windows-msvc -D_CRT_SECURE_NO_WARNINGS	\
-fms-runtime-lib=dll

WIN_REL_FLAGS := $(REL_FLAGS) $(WIN_CXXFLAGS)
WIN_DEB_FLAGS := $(DEB_FLAGS) $(WIN_CXXFLAGS)

WIN_ENV = BIN=~/msvc-sysroot/bin/x64 . ~/msvc-wine/msvcenv-native.sh &&

# --- Files & directories ------------------------------------------------------

SRC_DIR   := src
BUILD_DIR := build
TEST_DIR  := tests
REL_DIR   := $(BUILD_DIR)/release
DEB_DIR   := $(BUILD_DIR)/debug
ASAN_DIR  := $(BUILD_DIR)/asan
WIN_REL_DIR := $(BUILD_DIR)/win32
WIN_DEB_DIR := $(BUILD_DIR)/win32-debug

lib_dir := lib
build_lib_dir := $(BUILD_DIR)/$(lib_dir)

CDB := compile_commands.json

PREFIX     ?= $(HOME)/.local
INS_DIR    := $(PREFIX)/bin
INS_TARGET := $(INS_DIR)/$(TARGET_NAME)

SOURCES  := $(shell find $(SRC_DIR) -name "*.cpp")
SRC_DIRS := $(shell find $(SRC_DIR) -type d)

define PREPARE
$(1)_TARGET  := $($(1)_DIR)/$(TARGET_NAME)$(2)
$(1)_OBJECTS := $$(patsubst					\
$(SRC_DIR)/%.cpp,$($(1)_DIR)/%.$($(1)_OBJEXT),$(SOURCES))
$(1)_DEPS    := $$($(1)_OBJECTS:.$($(1)_OBJEXT)=.d)
$(1)_CDBS    := $$($(1)_OBJECTS:.$($(1)_OBJEXT)=.json)
endef

$(foreach c,$(CONFIGS),$(eval $(call PREPARE,$(c),$(if $(filter	\
  $(WIN_CONFIGS),$(c)),$(WIN_EXEEXT)))))

# --- Make flags ---------------------------------------------------------------

ifeq ($(filter -j% --jobs=%,$(MAKEFLAGS)),)
MAKEFLAGS += --jobs=$(shell nproc)
endif

ifeq ($(filter run run-release run-debug run-asan run-tests check,$(MAKECMDGOALS)),)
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
all: asan

$(V).SILENT:

# --- Canned recipes -----------------------------------------------------------

define COMPILE
$(COMP_ENV) $(COMPILER) -o "$@" -c "$<" $(CPPFLAGS) $(BUILDFLAGS) $(DEP_FLAGS) $(CDB_FLAGS)
endef

define POSTCOMPILE
mv -f "$(basename $@).Td" "$(basename $@).d"                         &&  \
$(if $(CDB_FLAGS),mv -f "$(basename $@).Tjson" "$(basename $@).json" &&) \
touch "$@"                                                           &&  \
$(MESSAGE) Compiled "$@"
endef

define LINK
$(COMP_ENV) $(COMPILER) $(BUILDFLAGS) $(LDFLAGS) -o "$@" $(filter %.o %.obj %.a %.lib,$^)	\
$(LDLIBS)
endef

define POSTLINK
sed -e '1s/^/[\n/' -e '$$s/,$$/\n]/'                                          \
$(addsuffix .json,$(basename $(filter %.o %.obj,$^))) > "$(dir $@)"$(CDB)  && \
$(MESSAGE) Generated "$(dir $@)$(CDB)"                                     && \
ln -fsr "$(dir $@)"$(CDB) .                                                && \
$(MESSAGE) "`tput bold`:: Top-level $(CDB) now points to"                     \
"$(dir $@)$(CDB)`tput sgr0`"                                               && \
touch "$@"                                                                 && \
$(MESSAGE) Linked "$@"
endef

define ARCHIVE
	$(AR) rcs "$@" "$<"
	$(MESSAGE) Archived "$@"
endef

define BUILD
$($(1)_TARGET): BUILDFLAGS = $($(1)_FLAGS)
$($(1)_TARGET): $($(1)_OBJECTS) $(SRC_DIRS) \
$($(1)_DIR)/$(CDB) | $$$$(dir $$$$@) $(CDB)
	$$(LINK)
	$$(POSTLINK)

$($(1)_DIR)/%.$($(1)_OBJEXT): BUILDFLAGS = $($(1)_FLAGS)
$($(1)_DIR)/%.$($(1)_OBJEXT): $(SRC_DIR)/%.cpp $($(1)_DIR)/%.d Makefile	\
$($(1)_DIR)/%.json | $$$$(dir $$$$@)
	$$(COMPILE)
	$$(POSTCOMPILE)

$($(1)_DEPS):
$($(1)_CDBS):
$($(1)_DIR)/$(CDB):
endef

define REMOVE
$(if $(wildcard $(1)),
$(RM) -r -- "$(1)" && $(MESSAGE) Removed "$(1)")
endef

define MESSAGE
printf '%-15s %s\n'
endef

# --- Directories --------------------------------------------------------------

%/:
	mkdir -p "$@" && $(MESSAGE) Created "$@"

# --- Build --------------------------------------------------------------------

.PHONY: release
## Build in release mode
release: $(REL_TARGET)

$(REL_TARGET): LDFLAGS += -s

.PHONY: debug
## Build in debug mode
debug: $(DEB_TARGET)

.PHONY: asan
## Build in debug mode with AddressSanitizer
asan: $(ASAN_TARGET)

.PHONY: win32
## Cross-compile for 64-bit Windows
win32: $(WIN_REL_TARGET)
$(WIN_REL_TARGET): COMP_ENV = $(WIN_ENV)

.PHONY: win32-debug
## Cross-compile for 64-bit Windows with debug symbols
win32-debug: $(WIN_DEB_TARGET)
$(WIN_DEB_TARGET): COMP_ENV = $(WIN_ENV)

$(foreach c,$(CONFIGS),$(eval $(call BUILD,$(c))))

$(CDB):

# --- Run ----------------------------------------------------------------------

.PHONY: run
## Equivalent to ‘make run-asan’
run: run-asan

.PHONY: run-release
## Run the release build; build it first if necessary
run-release: $(REL_TARGET)
	"./$(REL_TARGET)"

.PHONY: run-debug
## Run the debug build; build it first if necessary
run-debug: $(DEB_TARGET)
	"./$(DEB_TARGET)"

.PHONY: run-asan
## Run the AddressSanitizer build; build it first if necessary
run-asan: $(ASAN_TARGET)
	"./$(ASAN_TARGET)"

# --- Install ------------------------------------------------------------------

.PHONY: install
## Install the release build on the system; build it first if necessary
install: $(INS_TARGET)

$(INS_TARGET): $(REL_TARGET) | $$(dir $$@)
	install -m 755 -- "$(REL_TARGET)" "$(INS_TARGET)" && \
	$(MESSAGE) Installed "$(INS_TARGET)"

.PHONY: uninstall
## Uninstall lh
uninstall:
	$(if $(wildcard $(INS_TARGET)), \
	$(call REMOVE,$(INS_TARGET)))

# --- Static analysis ----------------------------------------------------------

.PHONY: check
## Run static analysis, unit-tests and linting tools
check: asan tidy cppcheck run-tests

.PHONY: tidy
## Run clang-tidy
tidy: asan
	$(MESSAGE) "Analyzing with" "clang-tidy..."
	run-clang-tidy -quiet -hide-progress -warnings-as-errors="*" $(SOURCES)
	$(MESSAGE) "Analyzing with" "clang-tidy... done"

.PHONY: tidy-diff
## Run clang-tidy only on staged changes
tidy-diff: asan
	$(MESSAGE) "Analyzing with" "clang-tidy-diff..."
	git diff --cached -U0 --diff-filter=ACMR |			\
/usr/share/clang/clang-tidy-diff.py -p1 -quiet -warnings-as-errors="*"
	$(MESSAGE) "Analyzing with" "clang-tidy-diff... done"

.PHONY: cppcheck
## Run cppcheck
cppcheck: asan | .cppcheck/
	$(MESSAGE) "Analyzing with" "cppcheck..."
	cppcheck --project=$(CDB) --quiet --cppcheck-build-dir=.cppcheck	\
--check-level=exhaustive --enable=all --suppress=missingIncludeSystem		\
--suppress=checkersReport -I$(SRC_DIR) -I$(TEST_DIR) -I$(lib_dir)		\
--error-exitcode=1
	$(MESSAGE) "Analyzing with" "cppcheck... done"

# --- Clean --------------------------------------------------------------------

.PHONY: clean
## Remove all build artifacts except external libraries
clean:
	$(call REMOVE,$(REL_DIR))
	$(call REMOVE,$(DEB_DIR))
	$(call REMOVE,$(ASAN_DIR))
	$(call REMOVE,$(WIN_REL_DIR))
	$(call REMOVE,$(WIN_DEB_DIR))
	$(call REMOVE,$(CDB))

.PHONY: distclean
## Remove all build artifacts
distclean:
	$(call REMOVE,$(BUILD_DIR))
	$(call REMOVE,$(CDB))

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

include $(foreach c,$(CONFIGS),$(wildcard $($(c)_DEPS)))
include $(TEST_DIR)/tests.mk
include $(lib_dir)/lib.mk
