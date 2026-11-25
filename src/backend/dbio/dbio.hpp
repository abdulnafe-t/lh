#pragma once

#include <filesystem>
#include <string>
#include <utility>
#include <vector>

using namespace std::string_literals;

class DB_IO {
private:
      std::filesystem::path    db_path;
      std::vector<std::string> lines;

public:
      explicit DB_IO(std::filesystem::path path);

      [[nodiscard]] std::pair<std::string_view, size_t>
                                                    read_random_line() const;
      [[nodiscard]] std::string_view                read_first_line() const;
      [[nodiscard]] const std::vector<std::string>& read_all() const;

      void add_entry(const std::string& new_entry);
      void remove_entry(const std::string& entry);
};
