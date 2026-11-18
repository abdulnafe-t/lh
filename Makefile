###########################################################################################################################################
################################################################ Variables ################################################################
###########################################################################################################################################

TARGET_NAME := lh

#####################################################
################# Compiler settings #################
#####################################################

CXX := clang++

REL_CXXFLAGS  ?= -O3 -g0    -DNDEBUG
DEB_CXXFLAGS  ?= -O0 -ggdb3 -DDEBUG
BASE_CXXFLAGS ?= -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra -Wconversion	\
-Wsign-conversion -Wnrvo -Wno-braced-scalar-init -fdiagnostics-color=auto

DEP_FLAGS := -MMD -MP

REL_FLAGS := $(BASE_CXXFLAGS) $(REL_CXXFLAGS) $(CXXFLAGS)
DEB_FLAGS := $(BASE_CXXFLAGS) $(DEB_CXXFLAGS) $(CXXFLAGS)

#####################################################
################ Files & directories ################
#####################################################

SRC_DIR  := src/
BIN_DIR  := bin/
DEB_DIR  := debug/
TEST_DIR := tests/

SOURCES := $(shell find $(SRC_DIR) -name "*.cpp")

REL_TARGET  := $(addprefix $(BIN_DIR),$(TARGET_NAME))
REL_OBJECTS := $(patsubst $(SRC_DIR)%.cpp,$(BIN_DIR)%.o,$(SOURCES))
REL_DEPS    := $(REL_OBJECTS:.o=.d)

DEB_TARGET  := $(addprefix $(DEB_DIR),$(TARGET_NAME))
DEB_OBJECTS := $(patsubst $(SRC_DIR)%.cpp,$(DEB_DIR)%.o,$(SOURCES))
DEB_DEPS    := $(DEB_OBJECTS:.o=.d)

CLEAN_FILES := $(REL_TARGET) $(DEB_TARGET)   \
               $(REL_OBJECTS) $(DEB_OBJECTS) \
               $(REL_DEPS) $(DEB_DEPS)

#####################################################
################### Make settings ###################
#####################################################

MAKEFLAGS := --jobs=$(shell nproc)

ifeq (,$(filter run,$(MAKECMDGOALS)))
MAKEFLAGS += --output-sync=target
else
MAKEFLAGS += --output-sync=none
endif

###########################################################################################################################################
################################################################# Recipes #################################################################
###########################################################################################################################################

.PHONY: all run clean distclean debug release
.DELETE_ON_ERROR:
.SECONDEXPANSION:

all: release

###############################################
################ Release build ################
###############################################

release: $(REL_TARGET)

$(REL_TARGET): $(REL_OBJECTS)
	@$(CXX) $(REL_FLAGS) $(LDFLAGS) -o $@ $^ $(LDLIBS)
	@printf '  %-10s %s\n' CXX "$@"

$(BIN_DIR)%.o: $(SRC_DIR)%.cpp Makefile | $$(dir $$@)
	@$(CXX) -o $@ -c $< $(CPPFLAGS) $(REL_FLAGS) $(DEP_FLAGS)
	@printf '  %-10s %s\n' CXX "$@"

###############################################
################# Debug build #################
###############################################

debug: $(DEB_TARGET)

$(DEB_TARGET): $(DEB_OBJECTS)
	@$(CXX) $(DEB_FLAGS) $(LDFLAGS) -o $@ $^ $(LDLIBS)
	@printf '  %-10s %s\n' CXX "$@"

$(DEB_DIR)%.o: $(SRC_DIR)%.cpp Makefile | $$(dir $$@)
	@$(CXX) -o $@ -c $< $(CPPFLAGS) $(DEB_FLAGS) $(DEP_FLAGS)
	@printf '  %-10s %s\n' CXX "$@"

###############################################
################# Directories #################
###############################################

%/:
	@mkdir -p "$@" && printf '  %-10s %s\n' MKDIR "$@"

###############################################
#################### Other ####################
###############################################

run: $(REL_TARGET)
	cd $(dir $^) && ./$(TARGET_NAME)

clean:
	@set -eu; for f in $(CLEAN_FILES); do           \
		if [ -e "$$f" ]; then                   \
			$(RM) -- "$$f";                 \
			printf '  %-10s %s\n' RM "$$f"; \
		fi;                                     \
	done

distclean:
	@$(RM) -r -- $(BIN_DIR)
	@printf '  %-10s %s\n' RM "$(BIN_DIR)"
	@$(RM) -r -- $(DEB_DIR)
	@printf '  %-10s %s\n' RM "$(DEB_DIR)"

-include $(REL_DEPS) $(DEB_DEPS)
