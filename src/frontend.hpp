#pragma once

#include "prompt.hpp"
#include "results.hpp"

#include <string>

class Frontend {
public:
      static std::string get_input(Prompt prompt);

      static void print_result(Results res);
};
