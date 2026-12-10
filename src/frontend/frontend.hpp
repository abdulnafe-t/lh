#pragma once

#include "results/results.hpp"

#include <optional>
#include <string>
#include <string_view>
#include <vector>

namespace Frontend {
      std::optional<std::string> get_input(std::string_view word,
                                           std::string_view question);

      std::string format_result(const Results& res);
      void        print_result(const Results& res);

      std::string
           format_mistakes(const std::vector<std::string_view>& mistakes);
      void print_mistakes(const std::vector<std::string_view>& mistakes);

      void print_error(std::string_view error_message);
      void print_message(std::string_view message);
      void print_end_of_word(bool is_last_round);

      inline constexpr std::string_view between_questions_message {
      "------\nMoving on to the next word..."};

      inline constexpr std::string_view final_message {"Good job!"};

      inline constexpr std::string_view mistake_format {
      "Here are the words you should review: \x1b[1m{}\x1b[22m"};

      inline constexpr std::string_view wrong_answer_format {
      "\x1b[91mOops\x1b[39m, you got that one wrong!\nThe correct answer was "
      "{}."};

      inline constexpr std::string_view good_answer_format {
      "\x1b[92mRight!\x1b[39m"};

      inline constexpr std::string_view first_prompt_format {
      "The word is: \x1b[1m{}\x1b[22m"};

      inline constexpr std::string_view successive_question_format {
      "What is its \x1b[1m{}\x1b[22m?"};

      inline constexpr std::string_view error_format {"{}\nAborting."};

      inline constexpr std::string_view exhausted_db_message {
      "You’ve gone through the entire db. Nice!"};

      inline constexpr std::string_view empty_input_prompt {
      "Answer the question please."};

      inline constexpr std::string_view goodbye_message {"Ok, bye now!"};

      inline constexpr std::string_view zero_rounds_message {
      "Always an honor to be of service."};
}
