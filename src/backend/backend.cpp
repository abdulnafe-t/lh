#include "backend/backend.hpp"

#include "results/results.hpp"
#include "utils/utils.hpp"

#include <algorithm>
#include <filesystem>
#include <format>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

Backend::Backend(const std::filesystem::path& path)
  : db {path}
  , round_format {Utils::split_line(db.read_first_line())} {
      throw_if_db_invalid();
}

std::optional<std::string_view> Backend::new_round() {

      if (all_fetched_indices.size() == db.get_db_size() - 1) {
            return std::nullopt;
      }

      while (true) {

            const auto random_line {db.read_random_line()};

            current_round            = Utils::split_line(random_line.first);
            current_round_line_index = random_line.second;

            if (!std::ranges::contains(all_fetched_indices,
                                       current_round_line_index)) {
                  all_fetched_indices.push_back(current_round_line_index);
                  last_asked_question = 0;

                  return get_round_word();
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

void Backend::throw_if_db_invalid() const {
      if (round_format.empty()) {
            throw std::runtime_error {
            "Backend::throw_if_db_invalid(): db header is empty."};
      }

      for (auto i {0UZ}; i < db.lines.size(); i++) {
            const auto field_count {Utils::split_line(db.lines[i]).size()};

            if (field_count == round_format.size()) {
                  continue;
            }

            throw std::length_error {std::format(
            "Backend::throw_if_db_invalid(): line {} ({}) "
            "appears {} than the "
            "header ({}).",
            i, db.lines[i],
            field_count < round_format.size() ? "shorter" : "longer",
            round_format)};
      }
}
