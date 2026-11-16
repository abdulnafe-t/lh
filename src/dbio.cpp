#include "dbio.hpp"

#include <fstream>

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

void DB_IO::add_entry(const std::string& new_entry) {
      if (new_entry.find_first_not_of(" \t\r\n") == std::string::npos) {
            throw std::invalid_argument {"DB_IO::add_entry: Can’t add empty entries."};
      }

      auto out {std::ofstream {db_path, std::ios::app}};
      out << new_entry;
      if (new_entry.back() != '\n') {
            out << '\n';
      }
      lines.push_back(new_entry);
}
