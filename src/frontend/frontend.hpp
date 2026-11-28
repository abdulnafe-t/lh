#pragma once

#include "results/results.hpp"

#include <optional>
#include <string>
#include <vector>

class Frontend {
public:
      static std::optional<std::string>
      get_input(std::string_view word, std::optional<std::string_view> question,
                bool is_last_question);

      static void print_result(const Results& res);
      static void print_mistakes(const std::vector<std::string_view>& mistakes);

      static void print_error(std::string_view error_message);

      static void print_message(std::string_view message);

      static constexpr std::string_view between_questions_message {
      "\tMoving on to the next word..."};

      static constexpr std::string_view final_message {"\tGood job!"};

      static constexpr std::string_view mistake_format {
      "\tHere are the words you should review: {}"};

      static constexpr std::string_view wrong_answer_format {
      "\tOops, you got that one wrong!\n\tThe correct answer was {}."};

      static constexpr std::string_view good_answer_format {"\tRight!"};

      static constexpr std::string_view first_prompt_format {
      "\tThe word is: {}"};

      static constexpr std::string_view successive_question_format {
      "\tWhat is its {}?"};

      static constexpr std::string_view error_format {"{}\nAborting."};

      static constexpr std::string_view exhausted_db_message {"You’ve gone through the entire db. Nice!"};
};
