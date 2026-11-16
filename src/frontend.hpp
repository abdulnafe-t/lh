#pragma once

#include "results.hpp"

#include <string_view>

class Frontend {
public:
      static std::string get_input(std::string_view prompt);

      static void print_result(Results res);
};
