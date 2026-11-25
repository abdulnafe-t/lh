#include "frontend/frontend.hpp"

#include "prompt/prompt.hpp"

#include <iostream>
#include <optional>
#include <print>
#include <ranges>
#include <string>

using namespace std::string_literals;

void Frontend::print_result(const Results& res) {
      if (!res.is_good_answer()) {
            std::println(Frontend::wrong_answer_format, res.get_real_answer());
      } else {
            std::println(Frontend::good_answer_format);
      }
}

std::optional<std::string> Frontend::get_input(const Prompt& prompt,
                                               bool          is_last_question) {

      auto next_question {prompt.get_next_question()};

      if (!next_question && !is_last_question) {
            std::println(between_questions_message);
            return {};
      }

      if (!next_question && is_last_question) {
            std::println(final_message);
            return {};
      }

      std::println(Frontend::first_prompt_format, prompt.get_word());
      std::println(Frontend::successive_question_format, next_question.value());

      auto user_input {""s};
      std::cin >> user_input;
      return user_input;
}

void Frontend::print_mistakes(const std::vector<std::string_view>& mistakes) {
      std::println(mistake_format, mistakes
                                   | std::views::join_with(',')
                                   | std::ranges::to<std::string>());
}
