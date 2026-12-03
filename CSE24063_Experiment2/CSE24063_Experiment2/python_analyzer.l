%{
#include <stdio.h>
#include <string.h>

int indentStack[100] = {0};
char bracketStack[100];

int indentTop = 0, bracketTop = -1;
int blockCount = 0, tokenCount = 0;
int indentErrors = 0, syntaxErrors = 0;

int currentIndent = 0;
int blockStart = 0, colonFound = 0;
int expectIndent = 0, firstToken = 1;
int idx;

void checkIndent(int level)
{
    if(expectIndent)
    {
        if(level > indentStack[indentTop] && indentTop < 99)
            indentStack[++indentTop] = level;
        else
        {
            printf("Error: Expected indented block\n");
            indentErrors++;
        }

        expectIndent = 0;
    }
    else if(level > indentStack[indentTop])
    {
        printf("Error: Unexpected indentation\n");
        indentErrors++;
    }

    while(indentTop > 0 && level < indentStack[indentTop])
        indentTop--;

    if(level < indentStack[indentTop] ||
       (level > indentStack[indentTop] && indentTop > 0))
    {
        printf("Error: Inconsistent indentation\n");
        indentErrors++;
    }
}

void checkLine()
{
    if(blockStart)
    {
        if(!colonFound)
        {
            printf("Error: Missing colon\n");
            syntaxErrors++;
        }
        else
        {
            blockCount++;
            expectIndent = 1;
        }
    }

    blockStart = colonFound = 0;
    firstToken = 1;
}
%}

%option noyywrap
%x LINE COMMENT SQ DQ

%%

<LINE>[ \t]*#[^\n]* { }

<LINE>[ \t]*\r?\n { }

<LINE>[ \t]*[^ \t\r\n#] {
    currentIndent = 0;

    for(idx = 0; idx < yyleng - 1; idx++)
    {
        if(yytext[idx] == '\t')
            currentIndent += 8 - currentIndent % 8;
        else
            currentIndent++;
    }

    if(bracketTop == -1)
    {
        printf("\nIndentation: %d\n", currentIndent);
        checkIndent(currentIndent);
    }

    yyless(yyleng - 1);
    BEGIN(INITIAL);
}

<LINE>[ \t\r]+ { }

if|else|elif|for|while|def|class|try|except|finally|with {
    printf("Block Keyword: %s\n", yytext);

    if(firstToken)
        blockStart = 1;

    firstToken = 0;
    tokenCount++;
}

return|import|from|as|in|is|and|or|not|True|False|None|break|continue|pass|raise {
    printf("Keyword: %s\n", yytext);
    firstToken = 0;
    tokenCount++;
}

[a-zA-Z_][a-zA-Z0-9_]* {
    printf("Identifier: %s\n", yytext);
    firstToken = 0;
    tokenCount++;
}

[0-9]+(\.[0-9]+)? {
    printf("Number: %s\n", yytext);
    firstToken = 0;
    tokenCount++;
}

"'" {
    printf("String: ");
    BEGIN(SQ);
}

\" {
    printf("String: ");
    BEGIN(DQ);
}

<SQ>[^'\\\n]+ {
    printf("%s", yytext);
}

<DQ>[^"\\\n]+ {
    printf("%s", yytext);
}

<SQ,DQ>\\[^\n] {
    printf("%s", yytext);
}

<SQ>"'" {
    printf("\n");
    tokenCount++;
    firstToken = 0;
    BEGIN(INITIAL);
}

<DQ>\" {
    printf("\n");
    tokenCount++;
    firstToken = 0;
    BEGIN(INITIAL);
}

<SQ,DQ>\n {
    printf("\nError: Unclosed string\n");
    syntaxErrors++;
    checkLine();
    BEGIN(LINE);
}

<SQ,DQ><<EOF>> {
    printf("\nError: Unclosed string\n");
    syntaxErrors++;
    return 0;
}

"#" {
    BEGIN(COMMENT);
}

<COMMENT>[^\n]+ { }

<COMMENT>\n {
    if(bracketTop == -1)
        checkLine();

    BEGIN(LINE);
}

":" {
    if(bracketTop == -1)
        colonFound = 1;

    tokenCount++;
}

"("|"["|"{" {
    if(bracketTop < 99)
        bracketStack[++bracketTop] = yytext[0];
    else
    {
        printf("Error: Bracket stack overflow\n");
        syntaxErrors++;
    }

    tokenCount++;
    firstToken = 0;
}

")"|"]"|"}" {
    if(bracketTop == -1 ||
       (yytext[0] == ')' && bracketStack[bracketTop] != '(') ||
       (yytext[0] == ']' && bracketStack[bracketTop] != '[') ||
       (yytext[0] == '}' && bracketStack[bracketTop] != '{'))
    {
        printf("Error: Unmatched bracket %s\n", yytext);
        syntaxErrors++;
    }
    else
        bracketTop--;

    tokenCount++;
}

"=="|"!="|">="|"<="|"="|"+"|"-"|"*"|"/"|"%"|">"|"<" {
    printf("Operator: %s\n", yytext);
    tokenCount++;
    firstToken = 0;
}

","|"." {
    tokenCount++;
}

\n {
    if(bracketTop == -1)
        checkLine();

    BEGIN(LINE);
}

[ \t\r]+ { }

. {
    printf("Unknown Symbol: %s\n", yytext);
    syntaxErrors++;
}

%%

int main()
{
    printf("Enter Python Code:\n");

    BEGIN(LINE);
    yylex();

    if(blockStart)
        checkLine();

    if(expectIndent)
    {
        printf("Error: Missing block body\n");
        indentErrors++;
    }

    if(bracketTop != -1)
    {
        printf("Error: Unmatched brackets\n");
        syntaxErrors++;
    }

    printf("\n--- PYTHON ANALYSIS REPORT ---\n");
    printf("Total Blocks: %d\n", blockCount);
    printf("Total Tokens: %d\n", tokenCount);
    printf("Indentation Errors: %d\n", indentErrors);
    printf("Syntax Errors: %d\n", syntaxErrors);

    if(indentErrors == 0 && syntaxErrors == 0)
        printf("Python Block Structure is Valid\n");
    else
        printf("Python Block Structure is Invalid\n");

    return 0;
}
