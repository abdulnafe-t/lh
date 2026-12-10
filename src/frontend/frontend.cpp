#include "frontend/frontend.hpp"

#include "frontend/readline.hpp"
#include "linenoise/linenoise.h"
#include "results/results.hpp"
#include "utils/utils.hpp"

#include <format>
#include <optional>
#include <print>
#include <ranges>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace Frontend {
      using namespace std::string_literals;

      std::string format_result(const Results& res) {
            if (!res.is_good_answer()) {
                  return std::format(wrong_answer_format,
                                     res.get_real_answer());
            }
            return std::string {good_answer_format};
      }

      void print_result(const Results& res) {
            std::println("{}", format_result(res));
      }

      std::optional<std::string> get_input(std::string_view word,
                                           std::string_view question) {

            auto is_first {true};
            auto user_input {""s};

            while (user_input.empty()) {
                  if (is_first) {
                        std::println(first_prompt_format, word);
                        std::println(successive_question_format, question);
                        is_first = false;
                  } else {
                        std::println(empty_input_prompt);
                  }

                  auto line = RL::read_line();
                  if (!line) {
                        return std::nullopt;
                  }

                  user_input = std::move(*line);
                  Utils::trim_in_place(user_input);
            }

            linenoiseHistoryAdd(user_input.c_str());
            return user_input;
      }

      std::string
      format_mistakes(const std::vector<std::string_view>& mistakes) {
            return std::format(mistake_format,
                               mistakes
                               | std::views::join_with(',')
                               | std::ranges::to<std::string>());
      }

      void print_mistakes(const std::vector<std::string_view>& mistakes) {
            std::println("{}", format_mistakes(mistakes));
      }

      void print_error(std::string_view error_message) {
            std::println(stderr, error_format, error_message);
      }

      void print_message(std::string_view message) {
            std::println("{}", message);
      }

      void print_end_of_word(bool is_last_round) {
            print_message(is_last_round ? final_message
                                        : between_questions_message);
      }
}
