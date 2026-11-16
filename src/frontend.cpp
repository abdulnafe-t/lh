#include "frontend.hpp"

#include <format>
#include <iostream>
#include <string>
#include <string_view>

using namespace std::string_literals;

void Frontend::print_result(Results res) {
      if (!res.good_answer) {
            std::cout << std::format(Results::wrong_answer_format,
                                     res.correction.value());
      } else {
            std::cout << Results::good_answer_format;
      }
}

std::string Frontend::get_input(std::string_view prompt) {
      std::cout << prompt;
      auto user_input {""s};

      std::cin >> user_input;

      return user_input;
}
