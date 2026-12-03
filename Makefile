# ==============================================================================
# === Variables
# ==============================================================================

TARGET_NAME := lh

# --- Compiler settings --------------------------------------------------------

CXX := clang++
LDFLAGS += -fuse-ld=lld

CPPFLAGS += -I$(SRC_DIR)

BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra	\
-Wconversion -Wsign-conversion -Wnrvo -Wtype-limits

ifneq ($(MAKE_TERMERR),)
BASE_CXXFLAGS += -fdiagnostics-color=always
endif

REL_CXXFLAGS  ?= -O3 -g0    -DNDEBUG
DEB_CXXFLAGS  ?= -O0 -ggdb3 -DDEBUG

DEP_FLAGS = -MT "$@" -MMD -MP -MF "$(@:.o=.Td)"
CDB_FLAGS = -MJ "$(@:.o=.Tjson)"

REL_FLAGS := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
DEB_FLAGS := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

WIN_LDFLAGS  += -static -pthread
WIN_CXXFLAGS += --target=x86_64-w64-mingw32

WIN_REL_FLAGS := $(REL_FLAGS) $(WIN_CXXFLAGS)
WIN_DEB_FLAGS := $(DEB_FLAGS) $(WIN_CXXFLAGS)

# --- Files & directories ------------------------------------------------------

SRC_DIR  := src
REL_DIR  := bin
DEB_DIR  := debug
TEST_DIR := tests

WIN_REL_DIR := win32
WIN_DEB_DIR := win32-debug

PREFIX     ?= $(HOME)/.local
INS_DIR    := $(PREFIX)/bin
INS_TARGET := $(INS_DIR)/$(TARGET_NAME)

SOURCES  := $(shell find $(SRC_DIR) -name "*.cpp")
SRC_DIRS := $(shell find $(SRC_DIR) -type d)

define PREPARE
$(1)_TARGET  := $($(1)_DIR)/$(TARGET_NAME)$(2)
$(1)_OBJECTS := $$(patsubst $(SRC_DIR)/%.cpp,$($(1)_DIR)/%.o,$(SOURCES))
$(1)_DEPS    := $$($(1)_OBJECTS:.o=.d)
$(1)_CDBS    := $$($(1)_OBJECTS:.o=.json)
endef

$(eval $(call PREPARE,REL))
$(eval $(call PREPARE,DEB))
$(eval $(call PREPARE,WIN_REL,.exe))
$(eval $(call PREPARE,WIN_DEB,.exe))

CDB := compile_commands.json

# --- Make flags ---------------------------------------------------------------

ifeq ($(filter -j% --jobs=%,$(MAKEFLAGS)),)
MAKEFLAGS += --jobs=$(shell nproc)
endif

ifeq ($(filter run run-release run-debug,$(MAKECMDGOALS)),)
MAKEFLAGS += --output-sync=target
endif

MAKEFLAGS += --no-builtin-rules

## Set this variable non-empty to get verbose output, e.g. ‘make V=1 all’
V :=

# ==============================================================================
# === Rules
# ==============================================================================

.DELETE_ON_ERROR:
.SECONDEXPANSION:

$(V).SILENT:

.DEFAULT_GOAL := release

.PHONY: all
## Compile lh and run its test suite
all: release test

$(CDB):

# --- Canned recipes -----------------------------------------------------------

define COMPILE
$(CXX) -o "$@" -c "$<" $(CPPFLAGS) $(BUILDFLAGS) $(DEP_FLAGS) $(CDB_FLAGS)
endef

define POSTCOMPILE
mv -f "$(@:.o=.Td)" "$(@:.o=.d)"       && \
mv -f "$(@:.o=.Tjson)" "$(@:.o=.json)" && \
touch "$@"                             && \
$(MESSAGE) Compiled "$@"
endef

define LINK
$(CXX) $(BUILDFLAGS) $(LDFLAGS) -o "$@" $(filter %.o %.a,$^) $(LDLIBS)
endef

define POSTLINK
sed -e '1s/^/[\n/' -e '$$s/,$$/\n]/'                               \
$(patsubst %.o,%.json,$(filter %.o,$^)) > "$(dir $@)"$(CDB)     && \
$(MESSAGE) Generated "$(dir $@)$(CDB)"                          && \
ln -fsr "$(dir $@)"$(CDB) .                                     && \
$(MESSAGE) "Top-level $(CDB) now points to" "$(dir $@)$(CDB)"   && \
touch "$@"                                                      && \
$(MESSAGE) Linked "$@"
endef

define BUILD
$($(1)_TARGET): BUILDFLAGS = $($(1)_FLAGS)
$($(1)_TARGET): $($(1)_OBJECTS) $(SRC_DIRS) \
$($(1)_DIR)/$(CDB) | $$$$(dir $$$$@) $(CDB)
	$$(LINK)
	$$(POSTLINK)

$($(1)_DIR)/%.o: BUILDFLAGS = $($(1)_FLAGS)
$($(1)_DIR)/%.o: $(SRC_DIR)/%.cpp           \
$($(1)_DIR)/%.d Makefile                    \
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
printf '%s %s\n'
endef

# --- Build --------------------------------------------------------------------

.PHONY: release
## Build in release mode
release: $(REL_TARGET)
$(eval $(call BUILD,REL))

.PHONY: debug
## Build in debug mode
debug: $(DEB_TARGET)
$(eval $(call BUILD,DEB))

.PHONY: win32
## Cross-compile for 64-bit Windows (needs MinGW-w64)
win32: $(WIN_REL_TARGET)
$(WIN_REL_TARGET): LDFLAGS += $(WIN_LDFLAGS)
$(WIN_REL_TARGET): LDLIBS += -lstdc++exp
$(eval $(call BUILD,WIN_REL))

.PHONY: win32-debug
## Cross-compile for 64-bit Windows with debug symbols
win32-debug: $(WIN_DEB_TARGET)
$(WIN_DEB_TARGET): LDFLAGS += $(WIN_LDFLAGS)
$(WIN_DEB_TARGET): LDLIBS += -lstdc++exp
$(eval $(call BUILD,WIN_DEB))

# --- Directories --------------------------------------------------------------

%/:
	mkdir -p "$@" && $(MESSAGE) Created "$@"

# --- Run ----------------------------------------------------------------------

## Equivalent to ‘make run-release’
run: run-release
.PHONY: run

.PHONY: run-release
## Run the release build; build it first if necessary
run-release: $(REL_TARGET)
	"./$(REL_TARGET)"

.PHONY: run-debug
## Run the debug build; build it first if necessary
run-debug: $(DEB_TARGET)
	"./$(DEB_TARGET)"

# --- Install ------------------------------------------------------------------

## Install the release build on the system; build it first if necessary
.PHONY: install
install: $(INS_TARGET)

$(INS_TARGET): $(REL_TARGET) | $$(dir $$@)
	install -m 755 -- "$(REL_TARGET)" "$(INS_TARGET)" && \
	$(MESSAGE) Installed "$(INS_TARGET)"

## Uninstall this program
.PHONY: uninstall
uninstall:
	$(if $(wildcard $(INS_TARGET)), \
	$(call REMOVE,$(INS_TARGET)))

# --- Clean --------------------------------------------------------------------

.PHONY: clean
## Remove build artifacts for release, debug, and tests
clean:
	$(call REMOVE,$(REL_DIR))
	$(call REMOVE,$(DEB_DIR))
	$(call REMOVE,$(WIN_REL_DIR))
	$(call REMOVE,$(WIN_DEB_DIR))
	$(call REMOVE,$(CDB))

# --- Help ---------------------------------------------------------------------

.PHONY: help
## Show this help message
help:
	@echo "$$(tput bold)Available rules:$$(tput sgr0)"
	@echo
	@sed -n -e "/^## / { \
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
		-v indent=13 \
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

include $(wildcard $(REL_DEPS) $(DEB_DEPS) $(WIN_REL_DEPS) $(WIN_DEB_DEPS))

include $(TEST_DIR)/tests.mk
