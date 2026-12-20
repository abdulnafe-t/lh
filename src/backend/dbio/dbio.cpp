#include "backend/dbio/dbio.hpp"

#include "utils/utils.hpp"

#include <cstddef>
#include <filesystem>
#include <fstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>

using namespace std::string_literals;

DB_IO::DB_IO(std::filesystem::path path)
  : db_path {std::move(path)} {
      std::ifstream in {db_path};

      if (!in.is_open()) {
            throw std::runtime_error {"DB_IO: no db found at "s
                                      + db_path.string()};
      }

      for (auto line {""s}; std::getline(in, line);)
            lines.push_back(line);

      if (in.bad()) {
            throw std::runtime_error {"DB_IO: failed reading "
                                      + db_path.string()};
      }
}

std::pair<std::string_view, std::size_t> DB_IO::read_random_line() const {

      const auto sz {lines.size()};

      if (sz < 2) {
            throw std::runtime_error {"DB_IO::read_random_line: db is empty."};
      }

      const auto index {Utils::Random::get(1, sz - 1)};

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
