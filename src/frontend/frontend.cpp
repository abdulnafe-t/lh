#include "frontend/frontend.hpp"

#include <iostream>
#include <print>
#include <ranges>
#include <string>
#include <vector>

using namespace std::string_literals;

void Frontend::print_result(const Results& res) {
      if (!res.is_good_answer()) {
            std::println(wrong_answer_format, res.get_real_answer());
      } else {
            std::println(good_answer_format);
      }
}

std::string Frontend::get_input(std::string_view word,
                                std::string_view question) {

      std::println(Frontend::first_prompt_format, word);
      std::println(Frontend::successive_question_format, question);

      auto user_input {""s};
      std::cin >> user_input;
      return user_input;
}

void Frontend::print_mistakes(const std::vector<std::string_view>& mistakes) {
      std::println(mistake_format, mistakes
                                   | std::views::join_with(',')
                                   | std::ranges::to<std::string>());
}

void Frontend::print_error(std::string_view error_message) {
      std::println(stderr, error_format, error_message);
}

void Frontend::print_message(std::string_view message) {
      std::println("{}", message);
}

void Frontend::print_end_of_word(bool is_last_round) {
      print_message(is_last_round ? final_message : between_questions_message);
}
