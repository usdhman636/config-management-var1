#include "ast.hpp"
#include "evaluator.hpp"
#include "parser.tab.hpp"
#include "toml_serializer.hpp"

#include <exception>
#include <iostream>
#include <string>

int g_current_line = 1;

namespace {

constexpr int kExitOk = 0;
constexpr int kExitUsageError = 64;
constexpr int kExitInputError = 65;
constexpr int kParseOk = 0;

void print_help() {
    std::cout
        << "cfg2toml (Variant #1 Configuration Translator)\n"
        << "Reads configuration text from stdin and writes TOML to stdout.\n"
        << "Usage: cfg2toml [--help | -h]\n";
}

} // namespace

int main(int argc, char* argv[]) {
    if (argc > 1) {
        const std::string arg1 = argv[1];
        if (arg1 == "--help" || arg1 == "-h") {
            print_help();
            return kExitOk;
        }
        std::cerr << "Error: unknown argument '" << arg1
                  << "'. Use --help for usage.\n";
        return kExitUsageError;
    }

    cfg::g_parsed_program.clear();
    cfg::g_parse_error.clear();
    g_current_line = 1;

    yy::parser parser;
    const int parse_status = parser.parse();
    if (parse_status != kParseOk) {
        if (!cfg::g_parse_error.empty()) {
            std::cerr << "Syntax error: " << cfg::g_parse_error << "\n";
        } else {
            std::cerr << "Syntax error on line " << g_current_line << "\n";
        }
        return kExitInputError;
    }

    try {
        cfg::Evaluator evaluator;
        const auto entries = evaluator.evaluate_program(cfg::g_parsed_program);

        cfg::TomlSerializer serializer;
        std::cout << serializer.serialize(entries);
    } catch (const std::exception& ex) {
        std::cerr << "Evaluation error: " << ex.what() << "\n";
        return kExitInputError;
    }

    return kExitOk;
}