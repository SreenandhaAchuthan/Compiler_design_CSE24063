%option noyywrap
%{
#include <stdio.h>
%}

KEYWORD     (int|float|double|char|void|if|else|for|while|return|break|continue)
IDENTIFIER  [a-zA-Z_][a-zA-Z0-9_]*
NUMBER      ([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+-]?[0-9]+)?
OPERATOR    ("=="|"!="|"<="|">="|"++"|"--"|"&&"|"||"|"+="|"-="|[-+*/%=<>!])
SPECIAL     [(){}\[\],;]

%%

"//"[^\n]*          { /* Skip single-line comments. */ }
{KEYWORD}           { printf("%-16s %s\n", "Keyword", yytext); }
{IDENTIFIER}        { printf("%-16s %s\n", "Identifier", yytext); }
{NUMBER}            { printf("%-16s %s\n", "Constant", yytext); }
\"([^\\\"\n]|\\.)*\" { printf("%-16s %s\n", "Constant", yytext); }
\'([^\\'\n]|\\.)\'  { printf("%-16s %s\n", "Constant", yytext); }
{OPERATOR}          { printf("%-16s %s\n", "Operator", yytext); }
{SPECIAL}           { printf("%-16s %s\n", "Special symbol", yytext); }
[ \t\r\n]+          { /* Skip whitespace. */ }
.                   { printf("%-16s %s\n", "Unknown", yytext); }

%%

int main(void)
{
    printf("%-16s %s\n", "TOKEN TYPE", "LEXEME");
    yylex();
    return 0;
}
