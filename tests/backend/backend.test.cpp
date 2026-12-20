#include "backend/backend.hpp"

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

      back.new_question();
      CHECK(back.get_word() == "A");

      back.get_next_question();
      CHECK(back.test_answer("B").is_good_answer());

      CHECK(back.get_mistakes().empty());
}

TEST_CASE(
"Repeated calls to Backend::new_question return non-null until the db "
"is exhausted, then they return null.") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two	Three" << '\n'
                  << "A	B	C" << '\n'
                  << std::flush;

      Backend back {fix.db_path};

      CHECK(back.new_question());
      CHECK(!back.new_question());
      CHECK(!back.new_question());
}

TEST_CASE(
"Backend::new_question throws when it detects an invalid line in the db") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two	Three" << '\n'
                  << "A	B" << '\n'
                  << std::flush;

      Backend back {fix.db_path};

      CHECK_THROWS(back.new_question());
}

TEST_CASE("Backend::test_answer stores mistakes.") {
      Backend_Fixture fix;
      fix.fake_db << "One	Two	Three" << '\n'
                  << "A	B	C" << '\n'
                  << std::flush;

      Backend back {fix.db_path};

      back.new_question();
      back.get_next_question();
      CHECK(!back.test_answer("C").is_good_answer());
      CHECK(back.get_mistakes() == std::vector<std::string_view> {"A"});
}

TEST_CASE("Backend::Backend() throws on empty db headers.") {
      Backend_Fixture fix;
      fix.fake_db << "" << '\n' << "A	B	C" << '\n' << std::flush;

      CHECK_THROWS(Backend {fix.db_path});
}
