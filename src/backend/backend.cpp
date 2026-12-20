#include "backend/backend.hpp"

#include "results/results.hpp"
#include "utils/utils.hpp"

#include <algorithm>
#include <filesystem>
#include <format>
#include <optional>
#include <ranges>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

Backend::Backend(const std::filesystem::path& path)
  : db {path} {
      question_format = Utils::split_line(db.read_first_line());

      if (question_format.empty()) {
            throw std::runtime_error {
            "Backend::Backend(): db header is empty."};
      }
}

std::optional<std::string_view> Backend::new_question() {

      if (all_fetched_indices.size() == db.get_db_size() - 1) {
            return std::nullopt;
      }

      while (true) {

            const auto random_line {db.read_random_line()};

            last_fetched_line       = Utils::split_line(random_line.first);
            last_fetched_line_index = random_line.second;

            if (last_fetched_line.size() < question_format.size()) {
                  throw std::length_error {std::format(
                  "Backend::new_question(): line {} ({}) appears too "
                  "short relative to the db format ({}).",
                  last_fetched_line_index,
                  last_fetched_line
                  | std::views::join_with(' ')
                  | std::ranges::to<std::string>(),
                  question_format
                  | std::views::join_with(' ')
                  | std::ranges::to<std::string>())};
            }

            if (!std::ranges::contains(all_fetched_indices,
                                       last_fetched_line_index)) {
                  all_fetched_indices.push_back(last_fetched_line_index);
                  last_asked_question = 0;

                  return get_word();
            }
      }
}

void Backend::add_mistake(std::string_view word) {
      if (!std::ranges::contains(mistakes, word)) {
            mistakes.push_back(word);
      }
}

const std::vector<std::string_view>& Backend::get_mistakes() const {
      return mistakes;
}

std::optional<std::string_view> Backend::get_next_question() {
      if (last_asked_question + 1 >= question_format.size()) {
            return std::nullopt;
      }

      return question_format[++last_asked_question];
}

std::string_view Backend::get_word() const {
      return last_fetched_line[0];
}

Results Backend::test_answer(std::string_view ans) {
      const auto is_right {std::ranges::contains(
      Utils::split_line(last_fetched_line[last_asked_question], ","), ans)};

      if (!is_right) {
            add_mistake(last_fetched_line[0]);
      }

      return {last_fetched_line[last_asked_question], is_right};
}
