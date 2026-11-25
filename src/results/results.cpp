#include "results/results.hpp"

#include <string_view>

Results::Results(std::string_view real_answer, bool is_good_ans)
  : real_answer {real_answer}
  , is_good_ans {is_good_ans} {}

bool Results::is_good_answer() const {
      return is_good_ans;
}

std::string_view Results::get_real_answer() const {
      return real_answer;
}
