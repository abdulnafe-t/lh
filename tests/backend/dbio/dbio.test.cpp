#include "backend/dbio/dbio.hpp"

#include <catch2/catch_test_macros.hpp>
#include <filesystem>
#include <fstream>
#include <string>

using namespace std::string_literals;

namespace {
      class DB_IO_Fixture {
      public:
            std::filesystem::path db_path {
            std::filesystem::temp_directory_path() / "dbio-test"};

            std::ofstream fake_db {db_path};

            ~DB_IO_Fixture() {
                  fake_db.close();
                  std::error_code ec;
                  std::filesystem::remove(db_path, ec);
            }

            DB_IO_Fixture()                                   = default;
            DB_IO_Fixture(DB_IO_Fixture& other)               = delete;
            DB_IO_Fixture& operator = (DB_IO_Fixture other)   = delete;
            DB_IO_Fixture(DB_IO_Fixture&& other) noexcept     = default;
            DB_IO_Fixture& operator = (DB_IO_Fixture&& other) = delete;
      };
}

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

TEST_CASE("DB_IO throws when asked to read from an empty db.") {
      DB_IO_Fixture fix;
      CHECK(fix.fake_db.is_open());

      const DB_IO db_io {fix.db_path};

      CHECK(db_io.get_db_size() == 0);
      CHECK_THROWS(db_io.read_first_line());
      CHECK_THROWS(db_io.read_random_line());
}

TEST_CASE("DB_IO throws when reading the db fails.") {
      const auto dir_path {std::filesystem::temp_directory_path()
                           / "dbio-test-dir"};
      std::filesystem::create_directory(dir_path);

      CHECK_THROWS(DB_IO {dir_path});

      std::error_code ec;
      std::filesystem::remove(dir_path, ec);
}
