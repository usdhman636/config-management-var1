#ifndef CFG2TOML_EVALUATOR_HPP
#define CFG2TOML_EVALUATOR_HPP

#include "ast.hpp"
#include "value.hpp"

#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

namespace cfg {

using OutputEntry = std::pair<std::string, ValuePtr>;

/**
 * @brief Evaluates Variant #1 AST nodes using a translation-time constant table.
 */
class Evaluator {
public:
    double eval_expr(const Expr& expr) const;
    ValuePtr eval_value(const ValueNode& node) const;
    std::vector<OutputEntry> evaluate_program(const Program& program);

private:
    std::unordered_map<std::string, ValuePtr> constants_;
};

} // namespace cfg

#endif // CFG2TOML_EVALUATOR_HPP