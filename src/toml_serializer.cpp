#include "toml_serializer.hpp"

#include <cmath>
#include <iomanip>
#include <sstream>
#include <stdexcept>

namespace cfg {

namespace {

constexpr int kFloatPrecision = 15;

} // namespace

std::string TomlSerializer::format_number(double num) const {
    if (!std::isfinite(num)) {
        throw std::runtime_error(
            "cannot serialize non-finite floating-point value to TOML"
        );
    }
    if (num == 0.0) {
        num = 0.0; // Normalize -0.0 to 0.0 for clean TOML output.
    }

    std::ostringstream oss;
    oss << std::setprecision(kFloatPrecision) << num;
    std::string text = oss.str();

    // Ensure TOML float representation contains '.' or exponent marker.
    if (text.find('.') == std::string::npos &&
        text.find('e') == std::string::npos &&
        text.find('E') == std::string::npos) {
        text += ".0";
    }
    return text;
}

std::string TomlSerializer::format_value(const Value& val) const {
    if (val.is_number()) {
        return format_number(val.as_number());
    }

    std::ostringstream oss;
    oss << "[";
    const Array& arr = val.as_array();
    for (std::size_t i = 0; i < arr.size(); ++i) {
        if (i > 0) {
            oss << ", ";
        }
        oss << format_value(*arr[i]);
    }
    oss << "]";
    return oss.str();
}

std::string TomlSerializer::serialize(
    const std::vector<OutputEntry>& entries
) const {
    std::ostringstream out;
    for (const auto& [key, val] : entries) {
        out << key << " = " << format_value(*val) << "\n";
    }
    return out.str();
}

} // namespace cfg