#include "prompt/prompt.hpp"

#include "backend/backend.hpp"
#include "utils/utils.hpp"

#include <algorithm>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

Prompt::Prompt(const std::vector<std::string_view>& question_list,
               const std::vector<std::string_view>& answer_list,
               Backend&                             source)
  : question_list {question_list}
  , answer_list {answer_list}
  , word {answer_list[0]}
  , source {&source} {}

std::optional<std::string_view> Prompt::get_next_question() const {
      if (last_asked_question + 1 >= question_list.size()) {
            return std::nullopt;
      }

      return question_list[++last_asked_question];
}

std::string_view Prompt::get_word() const {
      return word;
}

Results Prompt::test_answer(const std::string& ans) {
      auto is_right {
      std::ranges::contains(
      Utils::split_line(answer_list[last_asked_question], ","), ans),
      };

      if (!is_right) {
            source->add_mistake(word);
      }

      return {answer_list[last_asked_question], is_right};
}
