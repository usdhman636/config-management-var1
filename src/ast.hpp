#ifndef CFG2TOML_AST_HPP
#define CFG2TOML_AST_HPP

#include <memory>
#include <string>
#include <vector>

namespace cfg {

enum class ExprKind {
    Number,
    Ident,
    Add,
    Sub,
    UnaryPlus,
    UnaryMinus,
    Sqrt
};

/**
 * @brief AST node for constant expressions evaluated at translation time.
 */
struct Expr {
    ExprKind kind;
    int line = 1;
    double number_val = 0.0;
    std::string ident;
    std::unique_ptr<Expr> left;
    std::unique_ptr<Expr> right;

    static std::unique_ptr<Expr> make_number(double v, int line) {
        auto node = std::make_unique<Expr>();
        node->kind = ExprKind::Number;
        node->number_val = v;
        node->line = line;
        return node;
    }

    static std::unique_ptr<Expr> make_ident(std::string name, int line) {
        auto node = std::make_unique<Expr>();
        node->kind = ExprKind::Ident;
        node->ident = std::move(name);
        node->line = line;
        return node;
    }

    static std::unique_ptr<Expr> make_binary(
        ExprKind k, std::unique_ptr<Expr> lhs, std::unique_ptr<Expr> rhs, int line
    ) {
        auto node = std::make_unique<Expr>();
        node->kind = k;
        node->left = std::move(lhs);
        node->right = std::move(rhs);
        node->line = line;
        return node;
    }

    static std::unique_ptr<Expr> make_unary(
        ExprKind k, std::unique_ptr<Expr> operand, int line
    ) {
        auto node = std::make_unique<Expr>();
        node->kind = k;
        node->left = std::move(operand);
        node->line = line;
        return node;
    }
};

enum class ValueNodeKind {
    Number,
    Array,
    ConstExpr
};

/**
 * @brief AST node for configuration values (numbers, lists, constant expressions).
 */
struct ValueNode {
    ValueNodeKind kind;
    int line = 1;
    double number_val = 0.0;
    std::vector<std::unique_ptr<ValueNode>> elements;
    std::unique_ptr<Expr> expr;

    static std::unique_ptr<ValueNode> make_number(double v, int line) {
        auto node = std::make_unique<ValueNode>();
        node->kind = ValueNodeKind::Number;
        node->number_val = v;
        node->line = line;
        return node;
    }

    static std::unique_ptr<ValueNode> make_array(
        std::vector<std::unique_ptr<ValueNode>> elems, int line
    ) {
        auto node = std::make_unique<ValueNode>();
        node->kind = ValueNodeKind::Array;
        node->elements = std::move(elems);
        node->line = line;
        return node;
    }

    static std::unique_ptr<ValueNode> make_expr(std::unique_ptr<Expr> e, int line) {
        auto node = std::make_unique<ValueNode>();
        node->kind = ValueNodeKind::ConstExpr;
        node->expr = std::move(e);
        node->line = line;
        return node;
    }
};

struct Statement {
    bool is_const_decl = false;
    int line = 1;
    std::string name;
    std::unique_ptr<ValueNode> value;
};

using Program = std::vector<Statement>;

extern Program g_parsed_program;
extern std::string g_parse_error;

} // namespace cfg

extern int g_current_line;

#endif // CFG2TOML_AST_HPP