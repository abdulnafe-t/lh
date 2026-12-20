#include "backend/dbio/dbio.hpp"

#include <catch2/catch_test_macros.hpp>
#include <filesystem>
#include <fstream>
#include <string>

using namespace std::string_literals;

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
      DB_IO_Fixture db_io_fixture;
      CHECK(db_io_fixture.fake_db.is_open());
      const auto test_header {"One	two	three"s};
      const auto test_line {"A	B	C"s};

      db_io_fixture.fake_db << test_header << '\n'
                            << test_line << '\n'
                            << std::flush;
      DB_IO db_io {db_io_fixture.db_path};
      CHECK(db_io.read_first_line() == test_header);
      CHECK(db_io.get_db_size() == 2);
      CHECK(db_io.read_random_line().first == test_line);
}

TEST_CASE("DB_IO throws when the path is invalid.") {
      CHECK_THROWS(DB_IO {std::filesystem::path {}});
}
