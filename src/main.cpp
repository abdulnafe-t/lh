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

                  auto prompt {back.new_question()};

                  while (true) {
                        auto question {prompt.get_next_question()};
                        auto word {prompt.get_word()};

                        auto input {
                        Frontend::get_input(word, question, i == iterations)};

                        if (!input) {
                              break;
                        }

                        auto res {prompt.test_answer(input.value())};

                        if (!res.is_good_answer()) {
                              back.add_mistake(word);
                        }

                        Frontend::print_result(res);
                  }
            }

            if (!back.get_mistakes().empty()) {
                  Frontend::print_mistakes(back.get_mistakes());
            }

            return 0;
      }

      catch (const std::exception& e) {
            std::println(stderr, "{}\nAborting.", e.what());
            return 1;
      }
}
