#include "backend/dbio/dbio.hpp"

#include <catch2/catch_test_macros.hpp>
#include <filesystem>
#include <fstream>

TEST_CASE("DB_IO throws when the path is invalid.") {
      const auto wrong_path {std::filesystem::path {"somewrongpath123456789"}};
      REQUIRE_THROWS(DB_IO {wrong_path});
}

class DB_IO_Fixture {
public:
      const std::filesystem::path db_path;
      std::ofstream               fake_db;
      explicit DB_IO_Fixture(const std::filesystem::path& db_path)
        : db_path {db_path}
        , fake_db {db_path} {};

      ~DB_IO_Fixture() {
            fake_db.close();
            std::filesystem::remove(db_path);
      }
};

TEST_CASE("DB_IO can read the first line of its db.") {
      auto        db_io_fixture {DB_IO_Fixture("Some_file.txt")};
      const auto* test_header {"One two three"};

      db_io_fixture.fake_db << test_header << std::flush;
      auto db_io {DB_IO(db_io_fixture.db_path)};
      REQUIRE(db_io.read_first_line() == test_header);
}
