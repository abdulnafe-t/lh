#include "results/results.hpp"

#include <catch2/catch_test_macros.hpp>

TEST_CASE("Results::is_good_answer returns the correct bool.") {
      const auto right_res {Results("我", true)};
      REQUIRE(right_res.is_good_answer());
      REQUIRE(right_res.get_real_answer() == "我");

      const auto wrong_res {Results("你", false)};
      REQUIRE(!wrong_res.is_good_answer());
      REQUIRE(wrong_res.get_real_answer() == "你");
}
