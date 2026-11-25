#pragma once

#include "prompt/prompt.hpp"
#include "results/results.hpp"

#include <optional>
#include <string>

class Frontend {
public:
      static std::optional<std::string> get_input(const Prompt& prompt,
                                                  bool is_last_question);

      static void print_result(const Results& res);
      static void print_mistakes(const std::vector<std::string>& mistakes);

      static constexpr std::string_view between_questions_mssage {
      "\tMoving on to the next word..."};

      static constexpr std::string_view final_message {"\tGood job!"};

      static constexpr std::string_view mistake_format {
      "\tHere are the words you should review: {}"};
};
