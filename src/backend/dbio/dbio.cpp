#include "backend/dbio/dbio.hpp"

#include "utils/utils.hpp"

#include <filesystem>
#include <fstream>
#include <stdexcept>
#include <string>

using namespace std::string_literals;

DB_IO::DB_IO(std::filesystem::path path)
  : db_path {std::move(path)} {
      auto in {std::ifstream {db_path}};

      if (!in.is_open()) {
            throw std::runtime_error {"DB_IO: no db found at "s
                                      + db_path.string()};
      }

      for (auto line {std::string {}}; std::getline(in, line);)
            lines.push_back(line);
}

std::pair<std::string_view, std::size_t> DB_IO::read_random_line() const {

      auto sz {lines.size()};

      if (sz < 2) {
            throw std::runtime_error {"DB_IO::read_random_line: db is empty."};
      }

      auto index {Utils::Random::get(1, sz - 1)};

      return {lines[index], index};
}

std::string_view DB_IO::read_first_line() const {
      if (lines.empty()) {
            throw std::runtime_error {"DB_IO::read_first_line: db is empty."};
      }

      return lines[0];
}

std::size_t DB_IO::get_db_size() const {
      return lines.size();
}
