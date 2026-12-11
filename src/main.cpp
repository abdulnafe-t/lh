#include "backend/backend.hpp"
#include "frontend/frontend.hpp"
#include "utils/utils.hpp"

#include <cstdlib>
#include <exception>
#include <filesystem>
#include <iostream>
#include <isocline.h>
#include <lyra/lyra.hpp>
#include <string>
#include <string_view>

using namespace std::string_literals;

int main(int argc, char* argv[]) {
      try {
            static constexpr auto default_iterations {10UZ};
            static constexpr auto default_language {"zh"s};

            auto iterations {default_iterations};
            auto language {default_language};

            std::filesystem::path path;

            bool show_help = false;

            const auto cli =
            lyra::help(show_help).description("")
            | lyra::opt(path, "string")["-p"]["--path"](
            "Path to the DB. If set, takes precedence over -l,--language")
            | lyra::opt(iterations,
                        "int")["-i"]["--iterations"]("How many rounds to play")
            | lyra::opt(language, "string")["-l"]["--language"](
            "Which language to use. Ignored if -p,--path is set");

            const auto result = cli.parse({argc, argv});

            if (!result) {
                  const auto error_message =
                  "Error in command line: " + result.message();
                  Frontend::print_error(error_message);
                  std::cerr << cli << "\n";
                  return EXIT_FAILURE;
            }

            if (show_help) {
                  std::cout << cli << "\n";
                  return EXIT_SUCCESS;
            }

            if (iterations == 0) {
                  Frontend::print_message(Frontend::zero_rounds_message);
                  return EXIT_SUCCESS;
            }

            if (path.empty()) {
                  path = Utils::find_db(language);
            }

            Backend back {path};

            ic_set_history(nullptr, -1);
            ic_set_default_completer(nullptr, nullptr);

            for (auto i {1UZ}; i <= iterations; i++) {

                  if (!back.new_question()) {
                        Frontend::print_message(Frontend::exhausted_db_message);
                        break;
                  }

                  Frontend::print_word(back.get_word());

                  while (auto question {back.get_next_question()}) {

                        const auto input {
                        Frontend::get_input(question.value())};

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
