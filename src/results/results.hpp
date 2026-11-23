#pragma once

#include <optional>
#include <string_view>

class Results {

private:
      std::optional<std::string_view> real_answer;
      bool                            is_good_ans;

public:
      Results(std::string_view real_answer, bool is_good_ans);

      [[nodiscard]] bool             is_good_answer() const;
      [[nodiscard]] std::string_view get_real_answer() const;

      static constexpr std::string_view wrong_answer_format {
      "\tOops, you got that one wrong!\n\tThe correct answer was {}.\n"};

      static constexpr std::string_view good_answer_format {"\tRight!\n"};
};
