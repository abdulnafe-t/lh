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
};
