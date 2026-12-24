#include "frontend/frontend.hpp"

#include "frontend/readline.hpp"
#include "results/results.hpp"

#include <catch2/catch_test_macros.hpp>
#include <cstdio>
#include <memory>
#include <optional>
#include <string>
#include <unistd.h>

TEST_CASE("Frontend::format_result shows the answer after a wrong guess.") {
      CHECK(Frontend::format_result(Results("你", false))
            == "\x1b[91mOops\x1b[39m, you got that one wrong!\nThe correct "
               "answer was 你.");
      CHECK(Frontend::format_result(Results("我", true))
            == "\x1b[92mRight!\x1b[39m");
}

TEST_CASE("Frontend::format_mistakes joins the words with commas.") {
      CHECK(Frontend::format_mistakes({"a"})
            == "Here are the words you should review: \x1b[1ma\x1b[22m");
      CHECK(Frontend::format_mistakes({"a", "b", "c"})
            == "Here are the words you should review: \x1b[1ma,b,c\x1b[22m");
}

namespace {
      class Stdin_Redirect {
      public:
            explicit Stdin_Redirect(const std::string& text = "")
              : file_ {tmpfile(), fclose}
              , saved_ {dup(STDIN_FILENO)} {
                  fwrite(text.c_str(), 1, text.length(), file_.get());
                  fseek(file_.get(), 0, SEEK_SET);
                  dup2(fileno(file_.get()), STDIN_FILENO);
                  clearerr(stdin);
            }

            ~Stdin_Redirect() {
                  dup2(saved_, STDIN_FILENO);
                  close(saved_);
                  clearerr(stdin);
            }

            Stdin_Redirect(const Stdin_Redirect&)               = delete;
            Stdin_Redirect& operator = (const Stdin_Redirect&)  = delete;
            Stdin_Redirect(const Stdin_Redirect&&)              = delete;
            Stdin_Redirect& operator = (const Stdin_Redirect&&) = delete;

      private:
            std::unique_ptr<FILE, decltype(&fclose)> file_;
            int                                      saved_;
      };

      class Output_Redirect {
      public:
            explicit Output_Redirect(FILE* stream)
              : file_ {tmpfile(), fclose}
              , saved_ {dup(fileno(stream))}
              , stream_ {stream} {
                  std::fflush(nullptr);
                  fseek(file_.get(), 0, SEEK_SET);
                  dup2(fileno(file_.get()), fileno(stream_));
                  clearerr(stream_);
            }

            ~Output_Redirect() {
                  std::fflush(nullptr);
                  dup2(saved_, fileno(stream_));
                  close(saved_);
                  clearerr(stream_);
            }

            Output_Redirect(const Output_Redirect&)               = delete;
            Output_Redirect& operator = (const Output_Redirect&)  = delete;
            Output_Redirect(const Output_Redirect&&)              = delete;
            Output_Redirect& operator = (const Output_Redirect&&) = delete;

            std::string read() {
                  std::fflush(nullptr);
                  std::fseek(file_.get(), 0, 0);
                  std::string output;
                  for (auto character {std::fgetc(file_.get())};
                       character != EOF; character = std::fgetc(file_.get())) {
                        output.push_back(static_cast<char>(character));
                  }
                  return output;
            }

      private:
            std::unique_ptr<FILE, decltype(&fclose)> file_;
            int                                      saved_;
            FILE*                                    stream_;
      };
}

TEST_CASE("Frontend::RL::read_line returns std::nullopt on EOF, and the input "
          "otherwise.") {
      {
            const Stdin_Redirect stdin_redirect;
            CHECK(Frontend::RL::read_line() == std::nullopt);
      }

      const Stdin_Redirect stdin_redirect {"Some user input here"};
      const auto           rl = Frontend::RL::read_line();

      CHECK(rl != std::nullopt);
      if (rl) {
            CHECK(rl.value() == "Some user input here");
      }
}

TEST_CASE(
"Frontend::get_input returns std::nullopt on EOF, and the input otherwise.") {
      {
            const Stdin_Redirect  stdin_redirect;
            const Output_Redirect stdout_redirect {stdout};
            CHECK(Frontend::get_input("pinyin") == std::nullopt);
      }

      const Stdin_Redirect  stdin_redirect {"Some user input here"};
      const Output_Redirect stdout_redirect {stdout};
      const auto            rl = Frontend::get_input("pinyin");

      CHECK(rl != std::nullopt);
      if (rl) {
            CHECK(rl.value() == "Some user input here");
      }
}

TEST_CASE("Frontend print functions write the formatted output.") {
      Output_Redirect stdout_redirect {stdout};

      Frontend::print_result(Results("你", false));
      Frontend::print_mistakes({"a", "b"});
      Frontend::print_message("hello");
      Frontend::print_end_of_word(true);
      Frontend::print_end_of_word(false);
      Frontend::print_word("word");

      CHECK(stdout_redirect.read()
            == "\x1b[91mOops\x1b[39m, you got that one wrong!\n"
               "The correct answer was 你.\n"
               "Here are the words you should review: \x1b[1ma,b\x1b[22m\n"
               "hello\n"
               "Good job!\n"
               "------\nMoving on to the next word...\n"
               "The word is: \x1b[1mword\x1b[22m\n");
}

TEST_CASE("Frontend::print_error writes to stderr.") {
      Output_Redirect stderr_redirect {stderr};

      Frontend::print_error("oops");

      CHECK(stderr_redirect.read() == "oops\nAborting.\n");
}

TEST_CASE("Frontend::get_input reprompts after empty input and trims the "
          "answer.") {
      const Stdin_Redirect stdin_redirect {"\n  answer  \n"};
      Output_Redirect      stdout_redirect {stdout};

      const auto input {Frontend::get_input("pinyin")};

      REQUIRE(input.has_value());
      if (input.has_value()) {
            CHECK(*input == "answer");
      }
      CHECK(stdout_redirect.read()
            == "What is its \x1b[1mpinyin\x1b[22m?\n"
               "Answer the question please.\n"
               "What is its \x1b[1mpinyin\x1b[22m?\n");
}
