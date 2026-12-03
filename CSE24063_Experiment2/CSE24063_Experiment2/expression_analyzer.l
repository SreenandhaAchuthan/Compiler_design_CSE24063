%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char funcStack[100][50];
int argCount[100];
int hasArg[100];

int stackTop = -1;
int opCount = 0, assignCount = 0;
int operandCount = 0, funcCount = 0;
int nestedCount = 0, errorCount = 0;
int exprCount = 0, divFlag = 0;
int pendingFunc = 0;
int idx;

char funcName[50];

void markArgument()
{
    if(stackTop >= 0)
        hasArg[stackTop] = 1;
}

void report()
{
    if(stackTop != -1)
    {
        printf("Error: Unmatched parentheses\n");
        errorCount++;
    }

    printf("\n--- EXPRESSION %d REPORT ---\n", ++exprCount);
    printf("Arithmetic Operators: %d\n", opCount);
    printf("Assignment Operators: %d\n", assignCount);
    printf("Operands: %d\n", operandCount);
    printf("Function Calls: %d\n", funcCount);
    printf("Nested Functions: %d\n", nestedCount);
    printf("Complexity Score: %d\n",
           opCount + operandCount + funcCount);
    printf("Errors: %d\n", errorCount);

    if(errorCount == 0)
        printf("Expression is Valid\n");
    else
        printf("Expression is Invalid\n");

    opCount = assignCount = operandCount = 0;
    funcCount = nestedCount = errorCount = 0;
    stackTop = -1;
    divFlag = pendingFunc = 0;
}
%}

%option noyywrap
%x FUNC

ID      [a-zA-Z_][a-zA-Z0-9_]{0,48}
NUM     [0-9]+(\.[0-9]+)?

%%

{ID}/[ \t]*"(" {
    strcpy(funcName, yytext);
    pendingFunc = 1;
    funcCount++;
    divFlag = 0;

    printf("Function: %s\n", yytext);

    if(strcmp(yytext, "sqrt") == 0 ||
       strcmp(yytext, "pow") == 0 ||
       strcmp(yytext, "log") == 0 ||
       strcmp(yytext, "sin") == 0 ||
       strcmp(yytext, "cos") == 0 ||
       strcmp(yytext, "max") == 0)
        printf("Built-in Mathematical Function\n");

    for(idx = 0; idx <= stackTop; idx++)
    {
        if(funcStack[idx][0] != '\0')
        {
            nestedCount++;
            printf("Nested Function: %s\n", yytext);
            break;
        }
    }

    markArgument();
    BEGIN(FUNC);
}

<FUNC>[ \t]+ { }

<FUNC>"(" {
    if(stackTop < 99)
    {
        stackTop++;
        strcpy(funcStack[stackTop], funcName);
        argCount[stackTop] = 0;
        hasArg[stackTop] = 0;
    }
    else
    {
        printf("Error: Stack overflow\n");
        errorCount++;
    }

    pendingFunc = 0;
    BEGIN(INITIAL);
}

<FUNC>.|\n {
    printf("Error: Invalid function call\n");
    errorCount++;
    pendingFunc = 0;
    BEGIN(INITIAL);
}

{ID} {
    printf("Variable: %s\n", yytext);
    printf("Variable Length: %d\n", yyleng);
    operandCount++;
    divFlag = 0;
    markArgument();
}

{NUM} {
    printf("Number: %s\n", yytext);
    operandCount++;

    if(divFlag && atof(yytext) == 0)
    {
        printf("Error: Division by zero\n");
        errorCount++;
    }

    divFlag = 0;
    markArgument();
}

"=" {
    printf("Assignment Operator: %s\n", yytext);
    assignCount++;
    divFlag = 0;
}

"+"|"-"|"*"|"/"|"%"|"^" {
    printf("Arithmetic Operator: %s\n", yytext);
    opCount++;

    if(yytext[0] == '/')
        divFlag = 1;
    else
        divFlag = 0;
}

"(" {
    if(stackTop < 99)
    {
        stackTop++;
        funcStack[stackTop][0] = '\0';
        argCount[stackTop] = 0;
        hasArg[stackTop] = 0;
    }
    else
    {
        printf("Error: Stack overflow\n");
        errorCount++;
    }

    divFlag = 0;
}

"," {
    if(stackTop >= 0 && funcStack[stackTop][0] != '\0')
    {
        if(!hasArg[stackTop])
        {
            printf("Error: Empty argument\n");
            errorCount++;
        }

        argCount[stackTop]++;
        hasArg[stackTop] = 0;
    }
    else
    {
        printf("Error: Unexpected comma\n");
        errorCount++;
    }

    divFlag = 0;
}

")" {
    if(stackTop < 0)
    {
        printf("Error: Unmatched closing parenthesis\n");
        errorCount++;
    }
    else
    {
        if(funcStack[stackTop][0] != '\0')
        {
            if(!hasArg[stackTop])
            {
                printf("Error: Empty function argument\n");
                errorCount++;
            }
            else
                argCount[stackTop]++;

            printf("Function: %s, Arguments: %d\n",
                   funcStack[stackTop], argCount[stackTop]);
        }

        stackTop--;
        markArgument();
    }

    divFlag = 0;
}

";" {
    report();
}

[ \t\n\r]+ { }

. {
    printf("Error: Unknown symbol %s\n", yytext);
    errorCount++;
}

%%

int main()
{
    printf("Enter Arithmetic Expressions:\n\n");

    yylex();

    if(opCount || assignCount || operandCount ||
       funcCount || errorCount || stackTop != -1 ||
       pendingFunc)
    {
        printf("Error: Missing semicolon\n");
        errorCount++;
        report();
    }

    return 0;
}
