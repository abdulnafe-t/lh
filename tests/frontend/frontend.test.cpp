#include "frontend/frontend.hpp"

#include <catch2/catch_test_macros.hpp>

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
