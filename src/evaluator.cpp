#include "evaluator.hpp"

#include <cmath>
#include <cstddef>
#include <stdexcept>

namespace cfg {

namespace {

constexpr double kZeroThreshold = 0.0;

std::string make_line_prefix(int line) {
    return "Line " + std::to_string(line) + ": ";
}

} // namespace

double Evaluator::eval_expr(const Expr& expr) const {
    const std::string prefix = make_line_prefix(expr.line);

    switch (expr.kind) {
        case ExprKind::Number:
            return expr.number_val;

        case ExprKind::Ident: {
            auto it = constants_.find(expr.ident);
            if (it == constants_.end()) {
                throw std::runtime_error(
                    prefix + "unknown constant '" + expr.ident + "'"
                );
            }
            if (!it->second->is_number()) {
                throw std::runtime_error(
                    prefix + "constant '" + expr.ident +
                    "' is not numeric in arithmetic expression"
                );
            }
            return it->second->as_number();
        }

        case ExprKind::UnaryPlus:
            return eval_expr(*expr.left);

        case ExprKind::UnaryMinus:
            return -eval_expr(*expr.left);

        case ExprKind::Add:
            return eval_expr(*expr.left) + eval_expr(*expr.right);

        case ExprKind::Sub:
            return eval_expr(*expr.left) - eval_expr(*expr.right);

        case ExprKind::Sqrt: {
            const double arg = eval_expr(*expr.left);
            if (arg < kZeroThreshold) {
                throw std::runtime_error(
                    prefix + "sqrt() domain error: negative argument (" +
                    std::to_string(arg) + ")"
                );
            }
            return std::sqrt(arg);
        }
    }

    throw std::runtime_error(prefix + "unsupported expression node");
}

ValuePtr Evaluator::eval_value(const ValueNode& node) const {
    switch (node.kind) {
        case ValueNodeKind::Number:
            return std::make_shared<const Value>(node.number_val);

        case ValueNodeKind::ConstExpr:
            return std::make_shared<const Value>(eval_expr(*node.expr));

        case ValueNodeKind::Array: {
            Array items;
            items.reserve(node.elements.size());
            for (const auto& elem : node.elements) {
                items.push_back(eval_value(*elem));
            }
            return std::make_shared<const Value>(std::move(items));
        }
    }

    throw std::runtime_error(
        make_line_prefix(node.line) + "unsupported value node"
    );
}

std::vector<OutputEntry> Evaluator::evaluate_program(const Program& program) {
    std::vector<OutputEntry> entries;
    std::size_t anon_index = 1;

    for (const auto& stmt : program) {
        ValuePtr val = eval_value(*stmt.value);
        if (stmt.is_const_decl) {
            constants_[stmt.name] = val;
            entries.emplace_back(stmt.name, val);
        } else {
            entries.emplace_back(
                "entry_" + std::to_string(anon_index++), val
            );
        }
    }

    return entries;
}

} // namespace cfg