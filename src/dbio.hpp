#pragma once

#include <algorithm>
#include <fstream>
#include <string>

using namespace std::string_literals;

class DB_IO {
public:
      std::string db_path;

      std::string read_random_line() const;
      std::string read_all();

      void add_entry(std::string new_entry);
      void remove_entry(std::string entry);
};
