#include "frontend/frontend.hpp"

#include "frontend/readline.hpp"

#include <catch2/catch_test_macros.hpp>
#include <cstdio>
#include <optional>
#include <readline/readline.h>

TEST_CASE("Frontend::format_result shows the answer after a wrong guess.") {
      CHECK(Frontend::format_result(Results("你", false))
            == "\tOops, you got that one wrong!\n\tThe correct answer was 你.");
      CHECK(Frontend::format_result(Results("我", true)) == "\tRight!");
}

TEST_CASE("Frontend::format_mistakes joins the words with commas.") {
      CHECK(Frontend::format_mistakes({"a"})
            == "\tHere are the words you should review: a");
      CHECK(Frontend::format_mistakes({"a", "b", "c"})
            == "\tHere are the words you should review: a,b,c");
}

namespace {
      using File_Ptr = std::unique_ptr<FILE, decltype(&fclose)>;

      File_Ptr make_stream(const std::string& text = "") {
            File_Ptr fs {tmpfile(), fclose};
            fwrite(text.c_str(), 1, strlen(text.c_str()), fs.get());
            fseek(fs.get(), 0, 0);
            return fs;
      }
}

TEST_CASE("Frontend::RL::read_line returns std::nullopt on EOF, and the input "
          "otherwise.") {
      auto discard = make_stream();
      rl_outstream = discard.get();

      auto empty  = make_stream();
      rl_instream = empty.get();
      CHECK(Frontend::RL::read_line() == std::nullopt);

      auto nonempty = make_stream("Some user input here");
      rl_instream   = nonempty.get();

      auto rl = Frontend::RL::read_line();

      CHECK(rl != std::nullopt);
      CHECK(rl.value() == "Some user input here");
}
