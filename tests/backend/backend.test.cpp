#include "backend/backend.hpp"

#include <catch2/catch_test_macros.hpp>
#include <fstream>

class Backend_Fixture {
public:
      const std::filesystem::path db_path {
      std::filesystem::temp_directory_path() / "backend-test"};

      std::ofstream fake_db {db_path};

      ~Backend_Fixture() {
            fake_db.close();
            std::error_code ec;
            std::filesystem::remove(db_path, ec);
      }
};

TEST_CASE("Given a valid DB, Backend::get_word returns the word being tested") {
      auto fix {Backend_Fixture {}};
      fix.fake_db << "One Two Three" << '\n' << "A B C" << '\n' << std::flush;

      auto back {Backend {fix.db_path}};

      if (back.new_question()) {
            CHECK(back.get_word() == "A");
      }
}
