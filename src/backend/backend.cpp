#include "backend/backend.hpp"

#include "prompt/prompt.hpp"
#include "utils/utils.hpp"

#include <algorithm>
#include <format>
#include <stdexcept>

Prompt Backend::new_question() {

      auto random_line {db.read_random_line()};

      last_fetched_line       = Utils::split_line(random_line.first);
      last_fetched_line_index = random_line.second;

      if (last_fetched_line.size() <= 1) {
            throw std::length_error {
            "Backend::new_question(): Database format appears incorrect."};
      }

      if (last_fetched_line.size() < question_format.size()) {
            throw std::length_error {
            std::format("Backend::new_question(): line {} ({}) appears too "
                        "short relative to the db format ({}).",
                        last_fetched_line_index,
                        last_fetched_line
                        | std::views::join_with(' ')
                        | std::ranges::to<std::string>(),
                        question_format
                        | std::views::join_with(' ')
                        | std::ranges::to<std::string>())};
      }

      auto answer_list {last_fetched_line};

      Prompt prompt {question_format, answer_list};

      return prompt;
}

void Backend::add_mistake(std::string_view word) {
      if (!std::ranges::contains(mistakes, word)) {
            mistakes.push_back(word);
      }
}

const std::vector<std::string_view>& Backend::get_mistakes() const {
      return mistakes;
}
