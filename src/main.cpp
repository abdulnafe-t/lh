#include "backend/backend.hpp"
#include "frontend/frontend.hpp"

#include <array>
#include <filesystem>
#include <getopt.h>
#include <print>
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
            static const auto     default_db {Utils::find_db(default_language)};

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
                  };

                  case 'i': {
                        iterations = std::stoi(optarg);
                        break;
                  };

                  case 'l': {
                        language = optarg;
                        path     = Utils::find_db(language);
                        break;
                  };

                  case '?':
                  default:  {
                        return 1;
                  }
                  };
            }

            if (path.empty()) {
                  path = Utils::find_db(language);
            }

            Backend back {path};

            for (auto i = 1; i <= iterations; i++) {

                  auto prompt {back.new_question()};
                  auto user_input {
                  Frontend::get_input(prompt, i == iterations)};

                  while (user_input) {

                        auto res {prompt.test_answer(user_input.value())};
                        Frontend::print_result(res);
                        user_input =
                        Frontend::get_input(prompt, i == iterations);
                  }
            }

            if (!back.get_mistakes().empty()) {
                  Frontend::print_mistakes(back.get_mistakes());
            }

            return 0;
      }

      catch (const std::runtime_error& e) {
            std::println(stderr, "{}\nAborting.", e.what());
            return 1;
      }
}
