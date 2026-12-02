# ==============================================================================
# === Variables
# ==============================================================================

TARGET_NAME := lh

# --- Compiler settings --------------------------------------------------------

CXX := clang++
LDFLAGS += -fuse-ld=lld

BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra	\
-Wconversion -Wsign-conversion -Wnrvo -Wtype-limits

ifneq ($(MAKE_TERMERR),)
BASE_CXXFLAGS += -fdiagnostics-color=always
endif

REL_CXXFLAGS  ?= -O3 -g0    -DNDEBUG
DEB_CXXFLAGS  ?= -O0 -ggdb3 -DDEBUG

DEP_FLAGS = -MT "$@" -MMD -MP -MF "$(@:.o=.Td)"
CDB_FLAGS = -MJ "$(@:.o=.json)"

REL_FLAGS := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
DEB_FLAGS := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

CPPFLAGS += -I$(SRC_DIR)

# --- Files & directories ------------------------------------------------------

SRC_DIR  := src
REL_DIR  := bin
DEB_DIR  := debug
TEST_DIR := tests

CDB := compile_commands.json

SOURCES  := $(shell find $(SRC_DIR) -name "*.cpp")
SRC_DIRS := $(shell find $(SRC_DIR) -type d)

REL_TARGET  := $(REL_DIR)/$(TARGET_NAME)
REL_OBJECTS := $(patsubst $(SRC_DIR)/%.cpp,$(REL_DIR)/%.o,$(SOURCES))
REL_DEPS    := $(REL_OBJECTS:.o=.d)
REL_CDBS    := $(REL_OBJECTS:.o=.json)

DEB_TARGET  := $(DEB_DIR)/$(TARGET_NAME)
DEB_OBJECTS := $(patsubst $(SRC_DIR)/%.cpp,$(DEB_DIR)/%.o,$(SOURCES))
DEB_DEPS    := $(DEB_OBJECTS:.o=.d)
DEB_CDBS    := $(DEB_OBJECTS:.o=.json)

PREFIX     ?= $(HOME)/.local
INS_DIR    := $(PREFIX)/bin
INS_TARGET := $(INS_DIR)/$(TARGET_NAME)

# --- Make flags ---------------------------------------------------------------

ifeq ($(filter -j% --jobs=%,$(MAKEFLAGS)),)
MAKEFLAGS += --jobs=$(shell nproc)
endif

ifeq ($(filter run run-release run-debug,$(MAKECMDGOALS)),)
MAKEFLAGS += --output-sync=target
endif

MAKEFLAGS += --no-builtin-rules

# ==============================================================================
# === Rules
# ==============================================================================

.PHONY: all run clean debug release run-release run-debug install uninstall

.DELETE_ON_ERROR:
.SECONDEXPANSION:

.DEFAULT_GOAL := release

## Compile this program and run its test suite
all: release test

$(CDB):

# --- Canned recipes -----------------------------------------------------------

define COMPILE
$(CXX) -o "$@" -c "$<" $(CPPFLAGS) $(BUILDFLAGS) $(DEP_FLAGS) $(CDB_FLAGS)
$(MESSAGE) Compiled "$@"
endef

define POSTCOMPILE
mv -f "$(@:.o=.Td)" "$(@:.o=.d)" && touch "$@"
endef

define LINK
$(CXX) $(BUILDFLAGS) $(LDFLAGS) -o "$@" $(filter %.o %.a,$^) $(LDLIBS)
$(MESSAGE) Linked "$@"
$(shell sed -e '1s/^/[\n/' -e '$$s/,$$/\n]/' $(patsubst %.o,%.json,$(filter	\
%.o %.a,$^)) > "$(dir $@)"/$(CDB))
$(MESSAGE) Generated "$(dir $@)"$(CDB)
$(shell ln -fsr $(addprefix "$(dir $@)",$(CDB)) .)
$(MESSAGE) "Updated top-level" $(CDB)
endef

# --- Macros -------------------------------------------------------------------

MESSAGE := printf '  %s %s\n'

# --- Release build ------------------------------------------------------------

## Build in release mode
release: $(REL_TARGET)

$(REL_TARGET): BUILDFLAGS = $(REL_FLAGS)
$(REL_TARGET): $(REL_OBJECTS) $(SRC_DIRS) $(REL_DIR)/$(CDB) $(CDB) | $$(dir $$@)
	@$(LINK)

$(REL_DIR)/%.o: BUILDFLAGS = $(REL_FLAGS)
$(REL_DIR)/%.o: $(SRC_DIR)/%.cpp $(REL_DIR)/%.d $(REL_DIR)/%.json Makefile | $$(dir $$@)
	@$(COMPILE)
	@$(POSTCOMPILE)

$(REL_DEPS):

$(REL_CDBS):

$(REL_DIR)/$(CDB):

# --- Debug build --------------------------------------------------------------

## Build in debug mode
debug: $(DEB_TARGET)

$(DEB_TARGET): BUILDFLAGS = $(DEB_FLAGS)
$(DEB_TARGET): $(DEB_OBJECTS) $(SRC_DIRS) $(DEB_DIR)/$(CDB) $(CDB) | $$(dir $$@)
	@$(LINK)

$(DEB_DIR)/%.o: BUILDFLAGS = $(DEB_FLAGS)
$(DEB_DIR)/%.o: $(SRC_DIR)/%.cpp $(DEB_DIR)/%.d $(DEB_DIR)/%.json Makefile | $$(dir $$@)
	@$(COMPILE)
	@$(POSTCOMPILE)

$(DEB_DEPS):

$(DEB_CDBS):

$(DEB_DIR)/$(CDB):

# --- Directories --------------------------------------------------------------

%/:
	@mkdir -p "$@" && $(MESSAGE) Created "$@"

# --- Run ----------------------------------------------------------------------

## Equivalent to ‘make run-release’
run: run-release

## Run the release build; build it first if necessary
run-release: $(REL_TARGET)
	"./$(REL_TARGET)"

## Run the debug build; build it first if necessary
run-debug: $(DEB_TARGET)
	"./$(DEB_TARGET)"

# --- Install ------------------------------------------------------------------

## Install the release build on the system; build it first if necessary
install: $(INS_TARGET)

$(INS_TARGET): $(REL_TARGET) | $$(dir $$@)
	@install -m 755 -- "$(REL_TARGET)" "$(INS_TARGET)" && \
		$(MESSAGE) "Installed" "$(INS_TARGET)"

## Uninstall this program
uninstall:
	@if [ -e "$(INS_TARGET)" ]; then \
		$(RM) -- "$(INS_TARGET)" && $(MESSAGE) Removed "$(INS_TARGET)"; \
	else \
		$(MESSAGE) "$(INS_TARGET)" "Not installed" ; \
	fi

# --- Clean --------------------------------------------------------------------

## Remove build artifacts for release, debug, and tests
clean:
	@$(RM) -r -- $(REL_DIR)
	@$(MESSAGE) Removed "$(REL_DIR)"
	@$(RM) -r -- $(DEB_DIR)
	@$(MESSAGE) Removed "$(DEB_DIR)"
	@$(RM) -r -- $(CDB)
	@$(MESSAGE) Removed "$(CDB)"

# --- Help ---------------------------------------------------------------------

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
		printf "make %s%*s%s ", col_on, -indent, $$1, col_off; \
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

include $(wildcard $(REL_DEPS) $(DEB_DEPS))

include $(TEST_DIR)/tests.mk
