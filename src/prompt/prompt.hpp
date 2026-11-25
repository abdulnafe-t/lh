#pragma once

#include "results/results.hpp"

#include <optional>
#include <string_view>
#include <vector>

class Prompt {
private:
      std::vector<std::string_view> question_list;
      std::vector<std::string_view> answer_list;

      size_t last_asked_question {0};

public:
      Prompt(const std::vector<std::string_view>& question_list,
             const std::vector<std::string_view>& answer_list);

      std::optional<std::string_view> get_next_question();
      [[nodiscard]] std::string_view  get_word() const;
      Results                         test_answer(std::string_view ans);
};
