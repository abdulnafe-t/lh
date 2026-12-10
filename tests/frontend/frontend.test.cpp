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

      class Stdout_Redirect {
      public:
            explicit Stdout_Redirect()
              : file_ {tmpfile(), fclose}
              , saved_ {dup(STDOUT_FILENO)} {
                  fseek(file_.get(), 0, SEEK_SET);
                  dup2(fileno(file_.get()), STDOUT_FILENO);
                  clearerr(stdout);
            }

            ~Stdout_Redirect() {
                  dup2(saved_, STDOUT_FILENO);
                  close(saved_);
                  clearerr(stdout);
            }

            Stdout_Redirect(const Stdout_Redirect&)               = delete;
            Stdout_Redirect& operator = (const Stdout_Redirect&)  = delete;
            Stdout_Redirect(const Stdout_Redirect&&)              = delete;
            Stdout_Redirect& operator = (const Stdout_Redirect&&) = delete;

      private:
            std::unique_ptr<FILE, decltype(&fclose)> file_;
            int                                      saved_;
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
            const Stdout_Redirect stdout_redirect;
            CHECK(Frontend::get_input("你", "pinyin") == std::nullopt);
      }

      const Stdin_Redirect  stdin_redirect {"Some user input here"};
      const Stdout_Redirect stdout_redirect;
      const auto            rl = Frontend::get_input("你", "pinyin");

      CHECK(rl != std::nullopt);
      if (rl) {
            CHECK(rl.value() == "Some user input here");
      }
}
