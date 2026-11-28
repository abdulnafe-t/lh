#include "backend/dbio/dbio.hpp"

#include <catch2/catch_test_macros.hpp>
#include <filesystem>

TEST_CASE("DB_IO throws when the path is invalid.") {
      const auto wrong_path {std::filesystem::path {"somewrongpath123456789"}};
      REQUIRE_THROWS(DB_IO {wrong_path});
}
