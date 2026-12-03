# ==============================================================================
# === Variables
# ==============================================================================

# --- Test settings ------------------------------------------------------------

ifneq ($(MAKE_TERMOUT),)
TEST_FLAGS := --colour-mode=ansi
endif

# --- Files & directories ------------------------------------------------------

TEST_BUILD_DIR := test-build

TEST_TARGET := $(TEST_BUILD_DIR)/$(TARGET_NAME)_tests

TEST_SRC := $(shell find "$(TEST_DIR)" -name "*.test.cpp")
TEST_OBJECTS := $(patsubst $(TEST_DIR)/%.cpp,$(TEST_BUILD_DIR)/%.o,$(TEST_SRC))
TEST_SRC_DIRS := $(shell find "$(TEST_DIR)" -type d)

SUT_OBJ  := $(filter-out $(DEB_DIR)/main.o,$(DEB_OBJECTS))

TEST_DEPS := $(TEST_OBJECTS:.o=.d)
TEST_CDBS := $(TEST_OBJECTS:.o=.json)

# ==============================================================================
# === Rules
# ==============================================================================

# --- Test ---------------------------------------------------------------------

.PHONY: test
## Run the test suite. Requires Catch2 on the system
test: $(TEST_TARGET)
	"./$(TEST_TARGET)" $(TEST_FLAGS)

$(TEST_TARGET): LDLIBS += -lCatch2Main -lCatch2
$(TEST_TARGET): BUILDFLAGS = $(DEB_FLAGS)
$(TEST_TARGET): $(TEST_OBJECTS) $(SUT_OBJ) $(TEST_SRC_DIRS) $(SRC_DIRS)
$(TEST_TARGET): $(TEST_BUILD_DIR)/$(CDB) | $(CDB)
	$(LINK)
	$(POSTLINK)

$(TEST_BUILD_DIR)/%.o: CPPFLAGS   += -Itests
$(TEST_BUILD_DIR)/%.o: BUILDFLAGS = $(DEB_FLAGS)
$(TEST_BUILD_DIR)/%.o: $(TEST_DIR)/%.cpp $(TEST_BUILD_DIR)/%.d Makefile	\
$(TEST_BUILD_DIR)/%.json $(TEST_DIR)/tests.mk | $$(dir $$@)
	$(COMPILE)
	$(POSTCOMPILE)

$(TEST_DEPS):
$(TEST_CDBS):
$(TEST_BUILD_DIR)/$(CDB):

# --- Clean --------------------------------------------------------------------

clean: clean-tests

.PHONY: clean-tests
## Clean up the tests subdirectory. Part of "make clean"
clean-tests:
	$(call REMOVE,$(TEST_BUILD_DIR))

include $(wildcard $(TEST_DEPS))
