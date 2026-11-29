#include "utils/utils.hpp"

#include <catch2/catch_test_macros.hpp>
#include <string_view>
#include <vector>

TEST_CASE(
"Utils::split_line splits on the given delimiter, defaulting to space.") {
      CHECK(Utils::split_line("A B C")
            == std::vector<std::string_view> {"A", "B", "C"});

      CHECK(Utils::split_line("A,B,C", ",")
            == std::vector<std::string_view> {"A", "B", "C"});

      CHECK(Utils::split_line("A B C", ",")
            == std::vector<std::string_view> {"A B C"});
}

TEST_CASE("Utils::split_line filters out empty fields.") {
      CHECK(Utils::split_line("A     B C")
            == std::vector<std::string_view> {"A", "B", "C"});
}

