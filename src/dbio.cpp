#include "dbio.hpp"

std::string DB_IO::read_random_line() const {
      std::ifstream db(db_path);

      auto total_lines {
      std::count(std::istreambuf_iterator<char>(db), std::istreambuf_iterator<char>(),
                 '\n'),
      };

      auto line_number {(std::rand() % total_lines) + 1};

      auto target_line {""s};

      db.seekg(0);

      // Skip lines
      for (int i = 1; i < line_number; ++i)
            std::getline(db, target_line);

      std::getline(db, target_line);

      return target_line;
}
