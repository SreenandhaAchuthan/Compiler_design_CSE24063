%{
#include <stdio.h>

int sel = 0, frm = 0;
int brackets = 0, semi = 0;
int err = 0;
int tbl = 0, als = 0;
int clauses = 0, funcs = 0;
%}

%option noyywrap caseless
%x STRING

%%

SELECT {
    sel = 1;
    clauses++;
    printf("Clause: %s\n", yytext);
}

FROM {
    frm = 1;
    tbl = 1;
    clauses++;
    printf("Clause: %s\n", yytext);
}

WHERE|HAVING|GROUP[ \t]+BY|ORDER[ \t]+BY {
    clauses++;
    printf("Clause: %s\n", yytext);
}

COUNT|SUM|AVG|MIN|MAX {
    funcs++;
    printf("Aggregate Function: %s\n", yytext);
}

AND|OR|NOT {
    printf("Logical Operator: %s\n", yytext);
}

">="|"<="|"!="|"<>"|"="|">"|"<" {
    printf("Comparison Operator: %s\n", yytext);
}

AS {
    als = 1;
}

ASC|DESC {
    printf("Sorting Keyword: %s\n", yytext);
}

"'" {
    printf("String Literal: ");
    BEGIN(STRING);
}

<STRING>[^'\n]+ {
    printf("%s", yytext);
}

<STRING>"'" {
    printf("\n");
    BEGIN(INITIAL);
}

<STRING>\n {
    printf("\nError: Unclosed string\n");
    err = 1;
    BEGIN(INITIAL);
}

<STRING><<EOF>> {
    printf("\nError: Unclosed string\n");
    err = 1;
    return 0;
}

[0-9]+(\.[0-9]+)? {
    printf("Number: %s\n", yytext);
}

[a-zA-Z_][a-zA-Z0-9_]* {
    if(tbl == 1)
    {
        printf("Table Name: %s\n", yytext);
        tbl = 0;
    }
    else if(als == 1)
    {
        printf("Alias: %s\n", yytext);
        als = 0;
    }
    else
        printf("Column Name: %s\n", yytext);
}

"(" {
    brackets++;
}

")" {
    brackets--;
    if(brackets < 0)
    {
        printf("Error: Unexpected closing parenthesis\n");
        err = 1;
    }
}

";" {
    semi = 1;
    return 0;
}

","|"*" { }

[ \t\n\r]+ { }

. {
    printf("Unknown Symbol: %s\n", yytext);
    err = 1;
}

%%

int main()
{
    printf("Enter SQL Query:\n\n");

    yylex();

    printf("\n--- QUERY ANALYSIS REPORT ---\n");

    printf("Total Clauses: %d\n", clauses);
    printf("Aggregate Functions: %d\n", funcs);

    if(sel == 0)
    {
        printf("Error: Missing SELECT clause\n");
        err = 1;
    }

    if(frm == 0)
    {
        printf("Error: Missing FROM clause\n");
        err = 1;
    }

    if(tbl == 1)
    {
        printf("Error: Missing table name\n");
        err = 1;
    }

    if(als == 1)
    {
        printf("Error: Missing alias name\n");
        err = 1;
    }

    if(brackets != 0)
    {
        printf("Error: Unmatched parentheses\n");
        err = 1;
    }

    if(semi == 0)
    {
        printf("Error: Missing semicolon\n");
        err = 1;
    }

    if(err == 0)
        printf("SQL Query is Valid\n");
    else
        printf("SQL Query is Invalid\n");

    return 0;
}
