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
      round_format = Utils::split_line(db.read_first_line());

      if (round_format.empty()) {
            throw std::runtime_error {
            "Backend::Backend(): db header is empty."};
      }
}

std::optional<std::string_view> Backend::new_round() {

      if (all_fetched_indices.size() == db.get_db_size() - 1) {
            return std::nullopt;
      }

      while (true) {

            const auto random_line {db.read_random_line()};

            current_round            = Utils::split_line(random_line.first);
            current_round_line_index = random_line.second;

            if (current_round.size() < round_format.size()) {
                  throw std::length_error {
                  std::format("Backend::new_round(): line {} ({}) appears too "
                              "short relative to the db format ({}).",
                              current_round_line_index,
                              current_round
                              | std::views::join_with(' ')
                              | std::ranges::to<std::string>(),
                              round_format
                              | std::views::join_with(' ')
                              | std::ranges::to<std::string>())};
            }

            if (!std::ranges::contains(all_fetched_indices,
                                       current_round_line_index)) {
                  all_fetched_indices.push_back(current_round_line_index);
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
      if (last_asked_question + 1 >= round_format.size()) {
            return std::nullopt;
      }

      return round_format[++last_asked_question];
}

std::string_view Backend::get_round_word() const {
      return current_round[0];
}

Results Backend::test_answer(std::string_view ans) {
      const auto is_right {std::ranges::contains(
      Utils::split_line(current_round[last_asked_question], ","), ans)};

      if (!is_right) {
            add_mistake(current_round[0]);
      }

      return {current_round[last_asked_question], is_right};
}
