#include "backend/backend.hpp"
#include "frontend/frontend.hpp"
#include "utils/utils.hpp"

#include <array>
#include <charconv>
#include <cstdlib>
#include <exception>
#include <filesystem>
#include <getopt.h>
#include <string>
#include <string_view>
#include <system_error>

using namespace std::string_literals;

int main(int argc, char* argv[]) {
      try {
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
                        std::string_view const optarg_sv {optarg};
                        auto                   optarg_val {0UZ};
                        auto const [ptr, ec] {std::from_chars(
                        optarg_sv.begin(), optarg_sv.end(), optarg_val)};

                        if (ec != std::errc {} || ptr != optarg_sv.end()) {
                              throw std::invalid_argument {
                              "The -i, --iterations command line options "
                              "expect an integer"};
                        }

                        iterations = optarg_val;
                        if (iterations == 0) {
                              Frontend::print_message(
                              Frontend::zero_rounds_message);
                              return EXIT_SUCCESS;
                        }
                        break;
                  }

                  case 'l': {
                        language = optarg;
                        path     = Utils::find_db(language);
                        break;
                  }

                  case '?':
                  default:  {
                        return EXIT_FAILURE;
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

                        const auto input {
                        Frontend::get_input(back.get_word(), question.value())};

                        if (input) {
                              Frontend::print_result(back.test_answer(*input));
                        } else {
                              goto epilogue;
                        }
                  }

                  Frontend::print_end_of_word(i == iterations);
            }

      epilogue:
            if (!back.get_mistakes().empty()) {
                  Frontend::print_mistakes(back.get_mistakes());
            }

            Frontend::print_message(Frontend::goodbye_message);
            return EXIT_SUCCESS;
      }

      catch (const std::exception& e) {
            Frontend::print_error(e.what());
            return EXIT_FAILURE;
      }
}
