#include "dbio.hpp"

DB_IO::DB_IO(std::string path)
  : db_path {std::move(path)} {
      auto in {std::ifstream {db_path}};
      for (auto line {std::string {}}; std::getline(in, line);)
            lines.push_back(line);
}

std::string DB_IO::read_random_line() const {
      if (lines.empty()) return {};
      return lines[static_cast<std::size_t>(std::rand()) % lines.size()];
}

std::vector<std::string> DB_IO::read_all() const {
      return lines;
}
