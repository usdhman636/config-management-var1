#ifndef CFG2TOML_VALUE_HPP
#define CFG2TOML_VALUE_HPP

#include <memory>
#include <string>
#include <variant>
#include <vector>

namespace cfg {

struct Value;
using ValuePtr = std::shared_ptr<const Value>;
using Array = std::vector<ValuePtr>;

/**
 * @brief Evaluated runtime/translation-time configuration value.
 */
struct Value {
    using Storage = std::variant<double, Array>;
    Storage data;

    explicit Value(double num) : data(num) {}
    explicit Value(Array arr) : data(std::move(arr)) {}

    bool is_number() const noexcept {
        return std::holds_alternative<double>(data);
    }

    bool is_array() const noexcept {
        return std::holds_alternative<Array>(data);
    }

    double as_number() const {
        return std::get<double>(data);
    }

    const Array& as_array() const {
        return std::get<Array>(data);
    }
};

} // namespace cfg

#endif // CFG2TOML_VALUE_HPP