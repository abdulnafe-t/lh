#include "backend/backend.hpp"
#include "frontend/frontend.hpp"
#include "utils/utils.hpp"

#include <array>
#include <filesystem>
#include <getopt.h>
#include <string>

using namespace std::string_literals;

int main(int argc, char* argv[]) {

      static constexpr auto long_options = std::array<option, 4> {
      {{.name    = "path",
        .has_arg = required_argument,
        .flag    = nullptr,
        .val     = 'p'},

       {.name    = "iterations",
        .has_arg = required_argument,
        .flag    = nullptr,
        .val     = 'i'},

       {.name    = "language",
        .has_arg = required_argument,
        .flag    = nullptr,
        .val     = 'l'},

       {.name = nullptr, .has_arg = 0, .flag = nullptr, .val = 0}}};

      try {
            static constexpr auto default_iterations {10};
            static constexpr auto default_language {"zh"s};

            auto iterations {default_iterations};
            auto language {default_language};
            auto path {std::filesystem::path {}};

            int ch;

            while ((ch = getopt_long(argc, argv, "p:i:l:", long_options.data(),
                                     nullptr))
                   != -1) {
                  switch (ch) {

                  case 'p': {
                        path = optarg;
                        break;
                  }

                  case 'i': {
                        iterations = std::stoi(optarg);
                        break;
                  }

                  case 'l': {
                        language = optarg;
                        path     = Utils::find_db(language);
                        break;
                  }

                  case '?':
                  default:  {
                        return 1;
                  }
                  }
            }

            if (path.empty()) {
                  path = Utils::find_db(language);
            }

            Backend back {path};

            for (auto i = 1; i <= iterations; i++) {

                  if (!back.new_question()) {
                        Frontend::print_message(Frontend::exhausted_db_message);
                        continue;
                  }

                  while (auto question {back.get_next_question()}) {
                        auto input {
                        Frontend::get_input(back.get_word(), question.value())};
                        auto res {back.test_answer(input)};

                        if (!res.is_good_answer()) {
                              back.add_mistake(back.get_word());
                        }

                        Frontend::print_result(res);
                  }

                  Frontend::print_end_of_word(i == iterations);
            }

            if (!back.get_mistakes().empty()) {
                  Frontend::print_mistakes(back.get_mistakes());
            }

            return 0;
      }

      catch (const std::exception& e) {
            Frontend::print_error(e.what());
            return 1;
      }
}
