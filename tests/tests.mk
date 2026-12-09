# ==============================================================================
# === Variables
# ==============================================================================

# --- Test configurations ------------------------------------------------------

# Main-build configurations that get a test suite
TEST_CONFIGS := DEB ASAN

# --- Files & directories ------------------------------------------------------

TEST_BUILD_DIR := $(BUILD_DIR)/tests

TEST_SRC      := $(shell find "$(TEST_DIR)" -name "*.test.cpp")
TEST_SRC_DIRS := $(shell find "$(TEST_DIR)" -type d)

define PREPARE_TEST
$(1)_TEST_DIR     := $(TEST_BUILD_DIR)/$(notdir $($(1)_DIR))
$(1)_TEST_TARGET := $(TEST_BUILD_DIR)/$(notdir	\
$($(1)_DIR))/$(TARGET_NAME)_tests
$(1)_TEST_OBJECTS := $$(patsubst $(TEST_DIR)/%.cpp,$(TEST_BUILD_DIR)/$(notdir	\
$($(1)_DIR))/%.o,$(TEST_SRC))
$(1)_TEST_DEPS    := $$($(1)_TEST_OBJECTS:.o=.d)
$(1)_TEST_SUT     := $$(filter-out $($(1)_DIR)/main.o,$$($(1)_OBJECTS))
endef

define BUILD_TEST
$($(1)_TEST_TARGET): BUILDFLAGS = $($(1)_FLAGS)
$($(1)_TEST_TARGET): LDLIBS += -lCatch2Main -lCatch2
$($(1)_TEST_TARGET): $($(1)_TEST_OBJECTS) $($(1)_TEST_SUT) $(TEST_SRC_DIRS)	\
$(SRC_DIRS) | $$$$(dir $$$$@)
	$$(LINK)
	$$(MESSAGE) Linked "$$@"

$($(1)_TEST_DIR)/%.o: BUILDFLAGS = $($(1)_FLAGS)
$($(1)_TEST_DIR)/%.o: CDB_FLAGS =
$($(1)_TEST_DIR)/%.o: CPPFLAGS += -I$(TEST_DIR)
$($(1)_TEST_DIR)/%.o: $(TEST_DIR)/%.cpp $($(1)_TEST_DIR)/%.d Makefile	\
$(TEST_DIR)/tests.mk | $$$$(dir $$$$@)
	$$(COMPILE)
	$$(POSTCOMPILE)

$($(1)_TEST_DEPS):
endef

$(foreach c,$(TEST_CONFIGS),$(eval $(call PREPARE_TEST,$(c))))
$(foreach c,$(TEST_CONFIGS),$(eval $(call BUILD_TEST,$(c))))

# ==============================================================================
# === Rules
# ==============================================================================

# --- Test ---------------------------------------------------------------------

.PHONY: build-tests-debug
## Build test suite without sanitizers
build-tests-debug: $(DEB_TEST_TARGET)

.PHONY: run-tests-debug
## Run the test suite without sanitizers
run-tests-debug: $(DEB_TEST_TARGET)
	"./$(DEB_TEST_TARGET)"

.PHONY: build-tests-asan
## Build the test suite with AddressSanitizer
build-tests-asan: $(ASAN_TEST_TARGET)

.PHONY: run-tests-asan
## Run the test suite with AddressSanitizer
run-tests-asan: $(ASAN_TEST_TARGET)
	"./$(ASAN_TEST_TARGET)"

.PHONY: build-tests
## Equivalent to ‘make build-tests-asan’
build-tests: build-tests-asan

.PHONY: run-tests
## Equivalent to ‘make run-tests-asan’
run-tests: run-tests-asan

# --- Clean --------------------------------------------------------------------

clean: clean-tests

.PHONY: clean-tests
## Clean up the tests subdirectory. Part of ‘make clean’
clean-tests:
	$(call REMOVE,$(TEST_BUILD_DIR))

include $(wildcard $(foreach c,$(TEST_CONFIGS),$($(c)_TEST_DEPS)))
