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
      static void print_mistakes(const std::vector<std::string_view>& mistakes);

      static constexpr std::string_view between_questions_mssage {
      "\tMoving on to the next word..."};

      static constexpr std::string_view final_message {"\tGood job!"};

      static constexpr std::string_view mistake_format {
      "\tHere are the words you should review: {}"};

      static constexpr std::string_view wrong_answer_format {
      "\tOops, you got that one wrong!\n\tThe correct answer was {}.\n"};

      static constexpr std::string_view good_answer_format {"\tRight!\n"};

      static constexpr std::string_view first_prompt_format {
      "\tThe word is: {}"};
      static constexpr std::string_view successive_question_format {
      "\tWhat is its {}?"};
};
