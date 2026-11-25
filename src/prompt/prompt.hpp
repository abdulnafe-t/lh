#pragma once

#include "results/results.hpp"

#include <optional>
#include <string>
#include <string_view>
#include <vector>

class Backend;

class Prompt {
private:
      std::vector<std::string_view> question_list;
      std::vector<std::string_view> answer_list;

      std::string word;

      mutable size_t last_asked_question {0};

      Backend* source;

public:
      Prompt(const std::vector<std::string_view>& question_list,
             const std::vector<std::string_view>& answer_list, Backend& source);

      static constexpr std::string_view first_prompt_format {
      "\tThe word is: {}"};
      static constexpr std::string_view successive_question_format {
      "\tWhat is its {}?"};

      std::optional<std::string_view> get_next_question() const;
      std::string_view                get_word() const;
      Results                         test_answer(const std::string& ans);
};
