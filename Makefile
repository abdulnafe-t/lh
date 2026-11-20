# ==============================================================================
# === Variables
# ==============================================================================

TARGET_NAME := lh

# --- Compiler settings --------------------------------------------------------

CXX := clang++

REL_CXXFLAGS  ?= -O3 -g0    -DNDEBUG
DEB_CXXFLAGS  ?= -O0 -ggdb3 -DDEBUG
BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra	\
-Wconversion -Wsign-conversion -Wnrvo -Wno-braced-scalar-init

ifneq ($(MAKE_TERMERR),)
COLOR_FLAGS := -fdiagnostics-color=always
else
COLOR_FLAGS := -fdiagnostics-color=never
endif

BASE_CXXFLAGS += $(COLOR_FLAGS)

DEP_FLAGS = -MT $@ -MMD -MP -MF $(@:.o=.Td)

REL_FLAGS := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
DEB_FLAGS := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

# --- Files & directories ------------------------------------------------------

SRC_DIR  := src/
BIN_DIR  := bin/
DEB_DIR  := debug/
TEST_DIR := tests/

SOURCES := $(shell find $(SRC_DIR) -name "*.cpp")
SRC_DIRS := $(shell find $(SRC_DIR) -type d)

REL_TARGET  := $(addprefix $(BIN_DIR),$(TARGET_NAME))
REL_OBJECTS := $(patsubst $(SRC_DIR)%.cpp,$(BIN_DIR)%.o,$(SOURCES))
REL_DEPS    := $(REL_OBJECTS:.o=.d)

DEB_TARGET  := $(addprefix $(DEB_DIR),$(TARGET_NAME))
DEB_OBJECTS := $(patsubst $(SRC_DIR)%.cpp,$(DEB_DIR)%.o,$(SOURCES))
DEB_DEPS    := $(DEB_OBJECTS:.o=.d)

# --- Make settings ------------------------------------------------------------

MAKEFLAGS := --jobs=$(shell nproc)

ifeq ($(filter run run-release run-debug,$(MAKECMDGOALS)),)
MAKEFLAGS += --output-sync=target
else
MAKEFLAGS += --output-sync=none
endif

# ==============================================================================
# === Rules
# ==============================================================================

.PHONY: all run clean debug release run-release run-debug

.DELETE_ON_ERROR:
.SECONDEXPANSION:

all: release

# --- Canned recipes -----------------------------------------------------------

define POSTCOMPILE =
mv -f $(@:.o=.Td) $(@:.o=.d) && touch $@
endef

define COMPILE =
$(CXX) -o $@ -c $< $(CPPFLAGS) $(COMPXXFLAGS) $(DEP_FLAGS)
printf '  %-10s %s\n' CXX "$@"
endef

define LINK =
$(CXX) $(COMPXXFLAGS) $(LDFLAGS) -o $@ $(filter %.o %.a,$^)  $(LDLIBS)
printf '  %-10s %s\n' CXX "$@"
endef

# --- Release build ------------------------------------------------------------

release: $(REL_TARGET)

$(REL_TARGET): COMPXXFLAGS = $(REL_FLAGS)
$(REL_TARGET): $(REL_OBJECTS) $(SRC_DIRS)
	@$(LINK)

$(BIN_DIR)%.o: COMPXXFLAGS = $(REL_FLAGS)
$(BIN_DIR)%.o: $(SRC_DIR)%.cpp $(BIN_DIR)%.d Makefile | $$(dir $$@)
	@$(COMPILE)
	@$(POSTCOMPILE)

$(REL_DEPS):

# --- Debug build --------------------------------------------------------------

debug: $(DEB_TARGET)

$(DEB_TARGET): COMPXXFLAGS = $(DEB_FLAGS)
$(DEB_TARGET): $(DEB_OBJECTS) $(SRC_DIRS)
	@$(LINK)

$(DEB_DIR)%.o: COMPXXFLAGS = $(DEB_FLAGS)
$(DEB_DIR)%.o: $(SRC_DIR)%.cpp $(DEB_DIR)%.d Makefile | $$(dir $$@)
	@$(COMPILE)
	@$(POSTCOMPILE)

$(DEB_DEPS):

# --- Directories --------------------------------------------------------------

%/:
	@mkdir -p "$@" && printf '  %-10s %s\n' MKDIR "$@"

# --- Run ----------------------------------------------------------------------

run: run-release

run-release: $(REL_TARGET)
	cd $(dir $^) && ./$(TARGET_NAME)

run-debug: $(DEB_TARGET)
	cd $(dir $^) && ./$(TARGET_NAME)

# --- Clean --------------------------------------------------------------------

clean:
	@$(RM) -r -- $(BIN_DIR)
	@printf '  %-10s %s\n' RM "$(BIN_DIR)"
	@$(RM) -r -- $(DEB_DIR)
	@printf '  %-10s %s\n' RM "$(DEB_DIR)"

include $(REL_DEPS) $(DEB_DEPS)
