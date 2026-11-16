#pragma once

#include <optional>
#include <string_view>

struct Results {
      bool                            good_answer;
      std::optional<std::string_view> correction;

      static constexpr std::string_view wrong_answer_format {
      "\tOops, you got that one wrong!\n\tThe correct answer was {}.\n"};

      static constexpr std::string_view good_answer_format {"\tRight!\n"};
};
