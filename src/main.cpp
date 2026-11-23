#include "backend/backend.hpp"
#include "frontend/frontend.hpp"

int main() {

      Backend back {"../data/zh.txt"};

      for (auto i = 0; i < 10; i++) {

            auto prompt {back.new_question()};
            auto user_input {Frontend::get_input(prompt)};

            while (user_input) {

                  auto res {prompt.test_answer(user_input.value())};
                  Frontend::print_result(res);
                  user_input = Frontend::get_input(prompt);
            }
      }
      return 0;
}
