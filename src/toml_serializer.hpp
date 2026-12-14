#ifndef CFG2TOML_TOML_SERIALIZER_HPP
#define CFG2TOML_TOML_SERIALIZER_HPP

#include "evaluator.hpp"

#include <string>
#include <vector>

namespace cfg {

/**
 * @brief Serializes evaluated configuration entries into valid TOML text.
 */
class TomlSerializer {
public:
    std::string serialize(const std::vector<OutputEntry>& entries) const;

private:
    std::string format_number(double num) const;
    std::string format_value(const Value& val) const;
};

} // namespace cfg

#endif // CFG2TOML_TOML_SERIALIZER_HPP