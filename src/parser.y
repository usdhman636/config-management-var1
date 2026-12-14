%language "c++"
%define parse.error detailed

%code requires {
#include "ast.hpp"
#include <memory>
#include <string>
#include <vector>
}

%union {
    double num_val;
    std::string* str_val;
    cfg::Expr* expr_ptr;
    cfg::ValueNode* val_ptr;
    std::vector<std::unique_ptr<cfg::ValueNode>>* val_list_ptr;
}

%token EXPR_START EXPR_END LIST_OPEN LPAREN RPAREN SQRT KW_IS SEMI PLUS MINUS
%token <num_val> NUMBER
%token <str_val> IDENT INVALID_CHAR

%type <expr_ptr> expr
%type <val_ptr> value array_value const_expr_value
%type <val_list_ptr> value_seq

%left PLUS MINUS
%precedence UMINUS UPLUS

%code {
extern int g_current_line;

namespace cfg {
Program g_parsed_program;
std::string g_parse_error;
}

int yylex(yy::parser::semantic_type* yylval_param);

void yy::parser::error(const std::string& msg) {
    cfg::g_parse_error =
        "Line " + std::to_string(g_current_line) + ": " + msg;
}
}

%%

input:
    /* empty */
  | input statement
  ;

statement:
    IDENT KW_IS value SEMI {
        cfg::Statement s;
        s.is_const_decl = true;
        s.line = g_current_line;
        s.name = std::move(*$1);
        delete $1;
        s.value.reset($3);
        cfg::g_parsed_program.push_back(std::move(s));
    }
  | value SEMI {
        cfg::Statement s;
        s.is_const_decl = false;
        s.line = g_current_line;
        s.value.reset($1);
        cfg::g_parsed_program.push_back(std::move(s));
    }
  | IDENT INVALID_CHAR {
        delete $1;
        delete $2;
        error("unexpected character in identifier");
        YYABORT;
    }
  | INVALID_CHAR {
        delete $1;
        error("unexpected token");
        YYABORT;
    }
  ;

value:
    NUMBER {
        $$ = cfg::ValueNode::make_number($1, g_current_line).release();
    }
  | array_value {
        $$ = $1;
    }
  | const_expr_value {
        $$ = $1;
    }
  ;

array_value:
    LIST_OPEN value_seq RPAREN {
        auto owned =
            std::unique_ptr<std::vector<std::unique_ptr<cfg::ValueNode>>>($2);
        $$ = cfg::ValueNode::make_array(
            std::move(*owned), g_current_line
        ).release();
    }
  | LIST_OPEN RPAREN {
        std::vector<std::unique_ptr<cfg::ValueNode>> empty_elems;
        $$ = cfg::ValueNode::make_array(
            std::move(empty_elems), g_current_line
        ).release();
    }
  ;

value_seq:
    value {
        auto vec =
            std::make_unique<std::vector<std::unique_ptr<cfg::ValueNode>>>();
        vec->push_back(std::unique_ptr<cfg::ValueNode>($1));
        $$ = vec.release();
    }
  | value_seq value {
        $1->push_back(std::unique_ptr<cfg::ValueNode>($2));
        $$ = $1;
    }
  ;

const_expr_value:
    EXPR_START expr EXPR_END {
        auto e = std::unique_ptr<cfg::Expr>($2);
        $$ = cfg::ValueNode::make_expr(std::move(e), g_current_line).release();
    }
  ;

expr:
    NUMBER {
        $$ = cfg::Expr::make_number($1, g_current_line).release();
    }
  | IDENT {
        std::string name = std::move(*$1);
        delete $1;
        $$ = cfg::Expr::make_ident(std::move(name), g_current_line).release();
    }
  | expr PLUS expr {
        auto lhs = std::unique_ptr<cfg::Expr>($1);
        auto rhs = std::unique_ptr<cfg::Expr>($3);
        $$ = cfg::Expr::make_binary(
            cfg::ExprKind::Add, std::move(lhs), std::move(rhs), g_current_line
        ).release();
    }
  | expr MINUS expr {
        auto lhs = std::unique_ptr<cfg::Expr>($1);
        auto rhs = std::unique_ptr<cfg::Expr>($3);
        $$ = cfg::Expr::make_binary(
            cfg::ExprKind::Sub, std::move(lhs), std::move(rhs), g_current_line
        ).release();
    }
  | PLUS expr %prec UPLUS {
        auto op = std::unique_ptr<cfg::Expr>($2);
        $$ = cfg::Expr::make_unary(
            cfg::ExprKind::UnaryPlus, std::move(op), g_current_line
        ).release();
    }
  | MINUS expr %prec UMINUS {
        auto op = std::unique_ptr<cfg::Expr>($2);
        $$ = cfg::Expr::make_unary(
            cfg::ExprKind::UnaryMinus, std::move(op), g_current_line
        ).release();
    }
  | SQRT LPAREN expr RPAREN {
      auto op = std::unique_ptr<cfg::Expr>($3);
      $$ = cfg::Expr::make_unary(
          cfg::ExprKind::Sqrt, std::move(op), g_current_line
      ).release();
  }
  | LPAREN expr RPAREN {
        $$ = $2;
    }
  ;

%%
