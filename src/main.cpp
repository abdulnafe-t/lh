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
            static constexpr auto default_iterations {10UZ};
            static constexpr auto default_language {"zh"s};

            auto iterations {default_iterations};
            auto language {default_language};

            int                   ch {};
            std::filesystem::path path;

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

            for (auto i {1UZ}; i <= iterations; i++) {

                  if (!back.new_question()) {
                        Frontend::print_message(Frontend::exhausted_db_message);
                        break;
                  }

                  while (auto question {back.get_next_question()}) {
                        Frontend::print_result(
                        back.test_answer(Frontend::get_input(
                        back.get_word(), question.value())));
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
