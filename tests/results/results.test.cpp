#include "results/results.hpp"

#include <catch2/catch_test_macros.hpp>

TEST_CASE("Results::is_good_answer returns the correct bool.") {
      const Results right_res {"我", true};
      CHECK(right_res.is_good_answer());
      CHECK(right_res.get_real_answer() == "我");

      const Results wrong_res {"你", false};
      CHECK(!wrong_res.is_good_answer());
      CHECK(wrong_res.get_real_answer() == "你");
}
