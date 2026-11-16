#include "backend.hpp"
#include "frontend.hpp"

int main() {

      Backend back {"../data/zh.txt"};

      for (auto i = 0; i < 10; i++) {

            auto question   = back.new_question();
            auto user_input = Frontend::get_input(question);

            Frontend::print_result(back.test_answer(user_input));
      }

      return 0;
}
