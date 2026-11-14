CXX ?= g++

CXXFLAGS ?= -O0 -g
CXXFLAGS += -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Weffc++ -Wextra -Wconversion -Wsign-conversion -Wnrvo -Wno-braced-scalar-init

DEPFLAGS := -MMD -MP

SRC_DIR     := src
BIN_DIR     := bin
TARGET_NAME := lh

SOURCES := $(wildcard $(SRC_DIR)/*.cpp)
OBJECTS := $(patsubst $(SRC_DIR)/%.cpp,$(BIN_DIR)/%.o,$(SOURCES))
DEPS    := $(OBJECTS:.o=.d)
TARGET  := $(BIN_DIR)/$(TARGET_NAME)

.PHONY: run clean

$(TARGET): $(OBJECTS)
	$(CXX) $(CXXFLAGS) -o $@ $^

$(BIN_DIR)/%.o: $(SRC_DIR)/%.cpp | $(BIN_DIR)
	$(CXX) $(CXXFLAGS) $(DEPFLAGS) -o $@ -c $<

$(BIN_DIR):
	mkdir -p $@

run: $(TARGET)
	cd $(BIN_DIR) && ./lh

clean:
	rm -rf -- $(BIN_DIR)

-include $(DEPS)
