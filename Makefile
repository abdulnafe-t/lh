CXX := clang++

CXXFLAGS ?= -O0 -ggdb3
CXXFLAGS += -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Wextra -Wconversion	\
-Wsign-conversion -Wnrvo -Wno-braced-scalar-init -fdiagnostics-color=always

DEPFLAGS := -MMD -MP

SRC_DIR     := src
BIN_DIR     := bin
TEST_DIR    := tests

TARGET_NAME := lh

SOURCES := $(shell find $(SRC_DIR) -name "*.cpp" -not -path "./third/party/*")
OBJECTS := $(patsubst $(SRC_DIR)/%.cpp,$(BIN_DIR)/%.o,$(SOURCES))
DEPS    := $(OBJECTS:.o=.d)
TARGET  := $(BIN_DIR)/$(TARGET_NAME)

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CXX) -o $@ $^ $(LDFLAGS)

$(BIN_DIR)/%.o: $(SRC_DIR)/%.cpp
	mkdir -p $(dir $@)
	$(CXX) -o $@ -c $< $(CPPFLAGS) $(CXXFLAGS) $(DEPFLAGS)

run: $(TARGET)
	cd $(dir $^) && ./$(TARGET_NAME)

clean:
	rm -rf -- $(BIN_DIR)

-include $(DEPS)
-include $(TEST_DIR)/tests.mk
