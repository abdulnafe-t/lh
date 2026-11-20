# ==============================================================================
# === Variables
# ==============================================================================

TARGET_NAME := lh

# --- Compiler settings --------------------------------------------------------

CXX := clang++

BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra	\
-Wconversion -Wsign-conversion -Wnrvo -Wno-braced-scalar-init

ifneq ($(MAKE_TERMERR),)
BASE_CXXFLAGS += -fdiagnostics-color=always
endif

REL_CXXFLAGS  ?= -O3 -g0    -DNDEBUG
DEB_CXXFLAGS  ?= -O0 -ggdb3 -DDEBUG

DEP_FLAGS = -MT $@ -MMD -MP -MF $(@:.o=.Td)

REL_FLAGS := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
DEB_FLAGS := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

# --- Files & directories ------------------------------------------------------

SRC_DIR  := src/
REL_DIR  := bin/
DEB_DIR  := debug/
TEST_DIR := tests/

SOURCES  := $(shell find $(SRC_DIR) -name "*.cpp")
SRC_DIRS := $(shell find $(SRC_DIR) -type d)

REL_TARGET  := $(addprefix $(REL_DIR),$(TARGET_NAME))
REL_OBJECTS := $(patsubst $(SRC_DIR)%.cpp,$(REL_DIR)%.o,$(SOURCES))
REL_DEPS    := $(REL_OBJECTS:.o=.d)

DEB_TARGET  := $(addprefix $(DEB_DIR),$(TARGET_NAME))
DEB_OBJECTS := $(patsubst $(SRC_DIR)%.cpp,$(DEB_DIR)%.o,$(SOURCES))
DEB_DEPS    := $(DEB_OBJECTS:.o=.d)

# --- Macros -------------------------------------------------------------------

MESSAGE := printf '%*s%-*s %s\n' 5 '' 10

# --- Make settings ------------------------------------------------------------

ifeq ($(filter -j% --jobs=%,$(MAKEFLAGS)),)
MAKEFLAGS += --jobs=$(shell nproc)
endif

ifeq ($(filter run run-release run-debug,$(MAKECMDGOALS)),)
MAKEFLAGS += --output-sync=target
endif

# ==============================================================================
# === Rules
# ==============================================================================

.PHONY: all run clean debug release run-release run-debug

.DELETE_ON_ERROR:
.SECONDEXPANSION:

all: release

# --- Canned recipes -----------------------------------------------------------

define COMPILE
$(CXX) -o $@ -c $< $(CPPFLAGS) $(BUILDFLAGS) $(DEP_FLAGS)
$(MESSAGE) CXX "$@"
endef

define POSTCOMPILE
mv -f $(@:.o=.Td) $(@:.o=.d) && touch $@
endef

define LINK
$(CXX) $(BUILDFLAGS) $(LDFLAGS) -o $@ $(filter %.o %.a,$^)  $(LDLIBS)
$(MESSAGE) LD "$@"
endef

# --- Release build ------------------------------------------------------------

release: $(REL_TARGET)

$(REL_TARGET): BUILDFLAGS = $(REL_FLAGS)
$(REL_TARGET): $(REL_OBJECTS) $(SRC_DIRS)
	@$(LINK)

$(REL_DIR)%.o: BUILDFLAGS = $(REL_FLAGS)
$(REL_DIR)%.o: $(SRC_DIR)%.cpp $(REL_DIR)%.d Makefile | $$(dir $$@)
	@$(COMPILE)
	@$(POSTCOMPILE)

$(REL_DEPS):

# --- Debug build --------------------------------------------------------------

debug: $(DEB_TARGET)

$(DEB_TARGET): BUILDFLAGS = $(DEB_FLAGS)
$(DEB_TARGET): $(DEB_OBJECTS) $(SRC_DIRS)
	@$(LINK)

$(DEB_DIR)%.o: BUILDFLAGS = $(DEB_FLAGS)
$(DEB_DIR)%.o: $(SRC_DIR)%.cpp $(DEB_DIR)%.d Makefile | $$(dir $$@)
	@$(COMPILE)
	@$(POSTCOMPILE)

$(DEB_DEPS):

# --- Directories --------------------------------------------------------------

%/:
	@mkdir -p "$@" && $(MESSAGE) MKDIR "$@"

# --- Run ----------------------------------------------------------------------

run: run-release

run-release: $(REL_TARGET)
	cd $(dir $^) && ./$(TARGET_NAME)

run-debug: $(DEB_TARGET)
	cd $(dir $^) && ./$(TARGET_NAME)

# --- Clean --------------------------------------------------------------------

clean:
	@$(RM) -r -- $(REL_DIR)
	@$(MESSAGE) RM "$(REL_DIR)"
	@$(RM) -r -- $(DEB_DIR)
	@$(MESSAGE) RM "$(DEB_DIR)"

include $(REL_DEPS) $(DEB_DEPS)
