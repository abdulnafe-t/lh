#include "backend/dbio/dbio.hpp"

#include <catch2/catch_test_macros.hpp>
#include <filesystem>
#include <fstream>

class DB_IO_Fixture {
public:
      const std::filesystem::path db_path {
      std::filesystem::temp_directory_path() / "dbio-test"};

      std::ofstream fake_db {db_path};

      ~DB_IO_Fixture() {
            fake_db.close();
            std::error_code ec;
            std::filesystem::remove(db_path, ec);
      }
};

TEST_CASE("DB_IO can read its db if it exists and its format is correct.") {
      auto db_io_fixture {DB_IO_Fixture {}};
      REQUIRE(db_io_fixture.fake_db.is_open());
      const auto* test_header {"One two three"};
      const auto* test_line {"A B C"};

      db_io_fixture.fake_db << test_header << '\n'
                            << test_line << '\n'
                            << std::flush;
      auto db_io {DB_IO(db_io_fixture.db_path)};
      REQUIRE(db_io.read_first_line() == test_header);
      REQUIRE(db_io.get_db_size() == 2);
      REQUIRE(db_io.read_random_line().first == test_line);
}

TEST_CASE("DB_IO throws when the path is invalid.") {
      REQUIRE_THROWS(DB_IO {std::filesystem::path {}});
}
