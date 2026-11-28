TEST_TARGET := $(TEST_DIR)/$(TARGET_NAME)_tests

TEST_SRC  := $(shell find $(TEST_DIR) -name "*.test.cpp")
TEST_OBJ  := $(TEST_SRC:.cpp=.o)
SUT_OBJ   := $(patsubst $(TEST_DIR)/%.test.cpp,$(DEB_DIR)/%.o,$(TEST_SRC))

.PHONY: test clean-tests

## Run the lh test suite. Requires Catch2 as a shared library
test: $(TEST_TARGET)
	./$(TEST_TARGET)

$(TEST_TARGET): LDLIBS += -lCatch2Main -lCatch2
$(TEST_TARGET): $(TEST_OBJ) $(SUT_OBJ)
	@$(LINK)

$(TEST_OBJ): BUILDFLAGS = $(DEB_FLAGS)
$(TEST_OBJ): CPPFLAGS += -Itests
$(TEST_OBJ): %.test.o: %.test.cpp
	@$(COMPILE)
	@$(POSTCOMPILE)

clean: clean-tests

## Clean up the tests subdirectory. Part of "make clean"
clean-tests:
	@$(RM) -- "$(TEST_TARGET)" $(TEST_OBJ) $(TEST_OBJ:.o=.d) $(TEST_OBJ:.o=.Td)
	@$(MESSAGE) Removed "$(TEST_DIR) artifacts"
