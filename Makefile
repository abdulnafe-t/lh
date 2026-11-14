CXX = g++

CXXFLAGS = -std=c++23 -pedantic-errors -Werror -Wshadow -Wall -Weffc++ -Wextra -Wconversion -Wsign-conversion -Wnrvo -O2 -Wno-braced-scalar-init -g
DEPFLAGS = -MMD -MP

SRC_DIR = ./src
SOURCES = $(wildcard $(SRC_DIR)/*.cpp)

BIN_DIR = ./bin
OBJECTS = $(patsubst $(SRC_DIR)/%.cpp,$(BIN_DIR)/%.o,$(SOURCES))
DEPS    := $(OBJECTS:.o=.d)
TARGET = $(BIN_DIR)/lh

.PHONY: run clean

$(TARGET): $(OBJECTS)
	$(CXX) $(CXXFLAGS) -o $@ $^

$(BIN_DIR)/%.o: $(SRC_DIR)/%.cpp | $(BIN_DIR)
	$(CXX) $(CXXFLAGS) $(DEPFLAGS) -o $@ -c $<

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

run: $(TARGET)
	cd $(BIN_DIR) && ./lh

clean:
	rm -rf $(BIN_DIR)

-include $(DEPS)
