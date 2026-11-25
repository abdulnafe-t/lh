#include "prompt/prompt.hpp"

#include <algorithm>
#include <optional>
#include <ranges>
#include <string>
#include <string_view>
#include <vector>

Prompt::Prompt(const std::vector<std::string_view>& question_list,
               const std::vector<std::string_view>& answer_list)
  : question_list {question_list}
  , answer_list {answer_list} {}

std::optional<std::string_view> Prompt::get_next_question() const {
      if (last_asked_question + 1 >= question_list.size()) {
            return std::nullopt;
      }

      return question_list[++last_asked_question];
}

std::string_view Prompt::get_word() const {
      return answer_list[0];
}

Results Prompt::test_answer(const std::string& ans) {
      auto is_right {
      std::ranges::contains(answer_list[last_asked_question]
                            | std::ranges::views::split(',')
                            | std::views::transform([](auto field) {
                                    return std::string_view(field);
                              }),
                            ans),
      };

      return {answer_list[last_asked_question], is_right};
}
