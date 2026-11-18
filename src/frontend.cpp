#include "frontend.hpp"

#include "prompt.hpp"

#include <format>
#include <iostream>
#include <string>
#include <string_view>

using namespace std::string_literals;

void Frontend::print_result(Results res) {
      if (!res.is_good_answer) {
            std::cout << std::format(Results::wrong_answer_format,
                                     res.real_answer.value());
      } else {
            std::cout << Results::good_answer_format;
      }
}

std::string Frontend::get_input(Prompt prompt) {

      std::cout << (*prompt.successive_questions)[0] << '\n';
      std::cout << (*prompt.successive_questions)[Prompt::next_question] << '\n';

      auto user_input {""s};

      std::cin >> user_input;

      return user_input;
}
