#pragma once

#include "results/results.hpp"

#include <string>
#include <string_view>
#include <vector>

namespace Frontend {
      std::string get_input(std::string_view word, std::string_view question);

      std::string format_result(const Results& res);
      void        print_result(const Results& res);

      std::string
           format_mistakes(const std::vector<std::string_view>& mistakes);
      void print_mistakes(const std::vector<std::string_view>& mistakes);

      void print_error(std::string_view error_message);
      void print_message(std::string_view message);
      void print_end_of_word(bool is_last_round);

      inline constexpr std::string_view between_questions_message {
      "\tMoving on to the next word..."};

      inline constexpr std::string_view final_message {"\tGood job!"};

      inline constexpr std::string_view mistake_format {
      "\tHere are the words you should review: {}"};

      inline constexpr std::string_view wrong_answer_format {
      "\tOops, you got that one wrong!\n\tThe correct answer was {}."};

      inline constexpr std::string_view good_answer_format {"\tRight!"};

      inline constexpr std::string_view first_prompt_format {
      "\tThe word is: {}"};

      inline constexpr std::string_view successive_question_format {
      "\tWhat is its {}?"};

      inline constexpr std::string_view error_format {"{}\nAborting."};

      inline constexpr std::string_view exhausted_db_message {
      "\tYou’ve gone through the entire db. Nice!"};

      inline constexpr std::string_view empty_input_prompt {
      "\tAnswer the question please."};
}
