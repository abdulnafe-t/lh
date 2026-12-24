#include "backend/backend.hpp"

#include <algorithm>
#include <catch2/catch_test_macros.hpp>
#include <filesystem>
#include <fstream>
#include <ostream>
#include <string_view>
#include <system_error>
#include <vector>

namespace {
      struct Backend_Fixture {
            std::filesystem::path db_path {
            std::filesystem::temp_directory_path() / "backend-test"};

            std::ofstream fake_db {db_path};

            Backend_Fixture()                           = default;
            Backend_Fixture(Backend_Fixture&&) noexcept = default;
            Backend_Fixture(Backend_Fixture&)           = delete;

            Backend_Fixture& operator = (Backend_Fixture&&) noexcept = default;
            Backend_Fixture  operator = (Backend_Fixture&)           = delete;

            ~Backend_Fixture() {
                  fake_db.close();
                  std::error_code ec;
                  std::filesystem::remove(db_path, ec);
            }
      };
}

TEST_CASE(
"Given a valid DB, Backend’s public API returns the expected results.") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two	Three" << '\n'
                  << "A	B	C" << '\n'
                  << std::flush;

      Backend back {fix.db_path};
      CHECK(back.get_mistakes().empty());

      back.new_round();
      CHECK(back.get_round_word() == "A");

      back.get_next_question();
      CHECK(back.test_answer("B").is_good_answer());
      CHECK(back.get_next_question() == "Three");
      CHECK(!back.get_next_question());

      CHECK(back.get_mistakes().empty());
}

TEST_CASE("Repeated calls to Backend::new_round return non-null until the db "
          "is exhausted, then they return null.") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two	Three" << '\n'
                  << "A	B	C" << '\n'
                  << std::flush;

      Backend back {fix.db_path};

      CHECK(back.new_round());
      CHECK(!back.new_round());
      CHECK(!back.new_round());
}

TEST_CASE(
"Backend::Backend() throws when it detects an invalid line in the db") {
      Backend_Fixture too_short;
      too_short.fake_db << "One	Two	Three" << '\n'
                        << "A	B" << '\n'
                        << std::flush;

      CHECK_THROWS(Backend {too_short.db_path});

      Backend_Fixture too_long;
      too_long.fake_db << "One	Two	Three" << '\n'
                       << "A	B	C	D" << '\n'
                       << std::flush;

      CHECK_THROWS(Backend {too_long.db_path});
}

TEST_CASE("Backend::test_answer stores mistakes.") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two	Three" << '\n'
                  << "A	B	C" << '\n'
                  << "D	E	F" << '\n'
                  << std::flush;

      Backend back {fix.db_path};

      for (auto i {0UZ}; i < 2; i++) {
            back.new_round();
            back.get_next_question();
            CHECK(!back.test_answer("wrong").is_good_answer());
      }

      CHECK(std::ranges::contains(back.get_mistakes(), "A"));
      CHECK(std::ranges::contains(back.get_mistakes(), "D"));
}

TEST_CASE("Backend::Backend() throws on empty db headers.") {
      Backend_Fixture fix;
      fix.fake_db << "" << '\n' << "A	B	C" << '\n' << std::flush;

      CHECK_THROWS(Backend {fix.db_path});
}

TEST_CASE("Backend::new_round skips lines that were already fetched.") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two" << '\n'
                  << "A	B" << '\n'
                  << "C	D" << '\n'
                  << std::flush;

      Backend back {fix.db_path};

      const auto first_round {back.new_round()};
      const auto second_round {back.new_round()};

      REQUIRE(first_round.has_value());
      REQUIRE(second_round.has_value());

      if (first_round.has_value() && second_round.has_value()) {
            CHECK(*first_round != *second_round);
      }
      CHECK(!back.new_round());
}
