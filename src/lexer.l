%option noyywrap nounput noinput

%{
#include "ast.hpp"
#include "parser.tab.hpp"

#include <cstdlib>
#include <string>

#define YY_DECL int yylex(yy::parser::semantic_type* yylval)

namespace {

double parse_sci_number(const char* text) {
    char* end_ptr = nullptr;
    return std::strtod(text, &end_ptr);
}

} // namespace
%}

SCI_NUM     [+-]?[0-9]+\.?[0-9]*[eE][+-]?[0-9]+
IDENT       [a-z][a-z0-9_]*

%%

\r\n|\n     { ++g_current_line; }
[ \t\r]+    { /* skip horizontal whitespace */ }

"$<?["      { return yy::parser::token::EXPR_START; }
"]$>"       { return yy::parser::token::EXPR_END; }
"(list"     { return yy::parser::token::LIST_OPEN; }
")"         { return yy::parser::token::RPAREN; }
"("         { return yy::parser::token::LPAREN; }
"sqrt"      { return yy::parser::token::SQRT; }
"is"        { return yy::parser::token::KW_IS; }
";"         { return yy::parser::token::SEMI; }
"+"         { return yy::parser::token::PLUS; }
"-"         { return yy::parser::token::MINUS; }

{SCI_NUM}   {
                yylval->num_val = parse_sci_number(yytext);
                return yy::parser::token::NUMBER;
            }

{IDENT}     {
                yylval->str_val = new std::string(yytext, yyleng);
                return yy::parser::token::IDENT;
            }

.           {
                yylval->str_val = new std::string(yytext, yyleng);
                return yy::parser::token::INVALID_CHAR;
            }

%%