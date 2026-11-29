# ==============================================================================
# === Variables
# ==============================================================================

TEST_TARGET := $(TEST_DIR)/$(TARGET_NAME)_tests

# --- Test settings ------------------------------------------------------------

ifneq ($(MAKE_TERMOUT),)
TEST_FLAGS := --colour-mode=ansi
endif

# --- Files & directories ------------------------------------------------------

TEST_SRC := $(shell find $(TEST_DIR) -name "*.test.cpp")
TEST_OBJ := $(TEST_SRC:.cpp=.o)
SUT_OBJ  := $(filter-out $(DEB_DIR)/main.o,$(DEB_OBJECTS))

TEST_DEPS      := $(TEST_OBJ:.o=.d)
TEMP_TEST_DEPS := $(TEST_OBJ:.o=.Td)

# ==============================================================================
# === Rules
# ==============================================================================

.PHONY: test clean-tests

# --- Test ---------------------------------------------------------------------

## Run the test suite. Requires Catch2 on the system
test: $(TEST_TARGET)
	./$(TEST_TARGET) $(TEST_FLAGS)

$(TEST_TARGET): LDLIBS += -lCatch2Main -lCatch2
$(TEST_TARGET): $(TEST_OBJ) $(SUT_OBJ)
	@$(LINK)

$(TEST_OBJ): CPPFLAGS   += -Itests
$(TEST_OBJ): BUILDFLAGS = $(DEB_FLAGS)
$(TEST_OBJ): %.test.o: %.test.cpp %.test.d Makefile $(TEST_DIR)/tests.mk
	@$(COMPILE)
	@$(POSTCOMPILE)

$(TEST_DEPS):

# --- Clean --------------------------------------------------------------------
clean: clean-tests

## Clean up the tests subdirectory. Part of "make clean"
clean-tests:
	@$(RM) -- "$(TEST_TARGET)" $(TEST_OBJ) $(TEST_DEPS) $(TEMP_TEST_DEPS)
	@$(MESSAGE) "Removed test artifacts in" "$(TEST_DIR)"

include $(wildcard TEST_DEPS)
