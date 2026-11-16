#include "frontend.hpp"

#include <format>
#include <iostream>

void Frontend::print_result(Results res) {
      if (!res.good_answer) {
            std::cout << std::format(Results::wrong_answer_format,
                                     res.correction.value());
      } else {
            std::cout << Results::good_answer_format;
      }
}
