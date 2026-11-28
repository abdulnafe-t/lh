TEST_TARGET := $(TEST_DIR)/lh_tests

TEST_OBJ := dbio.test.o
DBIO_OBJ := dbio.o

.PHONY: test

test: $(TEST_TARGET)
	./$(TEST_TARGET)

$(TEST_TARGET): LDLIBS +=  -lCatch2Main -lCatch2
$(TEST_TARGET): $(TEST_OBJ) $(DBIO_OBJ)
	@$(LINK)

$(TEST_OBJ): BUILDFLAGS = $(DEB_FLAGS)
$(TEST_OBJ): CPPFLAGS += -Itests
$(TEST_OBJ): tests/dbio/dbio.test.cpp
	@$(COMPILE)
	@$(POSTCOMPILE)

$(DBIO_OBJ): BUILDFLAGS = $(DEB_FLAGS)
$(DBIO_OBJ): src/backend/dbio/dbio.cpp
	@$(COMPILE)
	@$(POSTCOMPILE)
