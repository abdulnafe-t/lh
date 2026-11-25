#include "backend/dbio/dbio.hpp"

#include "random/random.hpp"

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

std::pair<std::string_view, size_t> DB_IO::read_random_line() const {
      if (lines.size() < 2) {
            throw std::runtime_error {"DB_IO::read_random_line: db is empty."};
      }

      auto index {1 + Random::get(0UZ, (lines.size() - 2))};
      return {lines[index], index};
}

const std::vector<std::string>& DB_IO::read_all() const {
      return lines;
}

void DB_IO::add_entry(const std::string& new_entry) {
      if (new_entry.find_first_not_of(" \t\r\n") == std::string::npos) {
            throw std::invalid_argument {
            "DB_IO::add_entry: Can’t add empty entries."};
      }

      auto out {std::ofstream {db_path, std::ios::app}};
      out << new_entry;
      if (new_entry.back() != '\n') {
            out << '\n';
      }
      lines.push_back(new_entry);
}

std::string_view DB_IO::read_first_line() const {
      if (lines.empty()) {
            throw std::runtime_error {"DB_IO::read_first_line: db is empty."};
      }

      return lines[0];
}
