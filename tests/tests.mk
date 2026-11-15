CATCH_SRC_DIR  := third_party/Catch2/extras/
CATCH_BIN_DIR  := $(BIN_DIR)/third_party/Catch2/

CATCH_TARGET_NAME := catch

CATCH_SRC     := $(addprefix $(CATCH_SRC_DIR),catch_amalgamated.cpp)
CATCH_TARGET  := $(addprefix $(CATCH_BIN_DIR),$(CATCH_TARGET_NAME))
CATCH_OBJ     := $(addsuffix .o,$(CATCH_TARGET))
CATCH_DEPS    := $(CATCH_OBJ:.o=.d)

$(CATCH_TARGET_NAME): $(CATCH_TARGET)

$(CATCH_TARGET): $(CATCH_OBJ)
	$(CXX) -o $@ $^

$(CATCH_OBJ): $(CATCH_SRC)
	mkdir -p $(dir $@)
	$(CXX) -o $@ -c $<
