#pragma once

#include "prompt/prompt.hpp"
#include "results/results.hpp"

#include <optional>
#include <string>

class Frontend {
public:
      static std::optional<std::string> get_input(const Prompt& prompt);

      static void print_result(const Results& res);

      static constexpr std::string_view between_questions_mssage {
      "\tMoving on to the next word..."};
};
