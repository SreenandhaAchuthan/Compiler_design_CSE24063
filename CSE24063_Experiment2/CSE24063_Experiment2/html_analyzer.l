%{
#include <stdio.h>
#include <string.h>

char tags[100][50];
char attrs[50][50];
char tag[50];

int top = -1, count = 0;
int heading = 0, para = 0;
int hyperlinks = 0, image = 0;
int err = 0, closing = 0;
int hasSrc = 0, hasHref = 0;
int i;

void checkTag(int self)
{
    if(closing)
    {
        if(top == -1 || strcmp(tags[top], tag) != 0)
        {
            printf("Error: Improper closing tag: %s\n", tag);
            err = 1;
        }
        else
            top--;

        return;
    }

    if(strlen(tag) == 2 && tag[0] == 'h'
       && tag[1] >= '1' && tag[1] <= '6')
        heading++;

    if(strcmp(tag, "p") == 0)
        para++;

    if(strcmp(tag, "a") == 0)
    {
        hyperlinks++;

        if(!hasHref)
        {
            printf("Error: Missing href attribute\n");
            err = 1;
        }
    }

    if(strcmp(tag, "img") == 0)
    {
        image++;

        if(!hasSrc)
        {
            printf("Error: Missing src attribute\n");
            err = 1;
        }
    }

    if(!self && strcmp(tag, "img") != 0
       && strcmp(tag, "br") != 0
       && strcmp(tag, "hr") != 0
       && strcmp(tag, "input") != 0
       && strcmp(tag, "meta") != 0
       && strcmp(tag, "link") != 0)
    {
        if(top < 99)
            strcpy(tags[++top], tag);
        else
        {
            printf("Error: Stack overflow\n");
            err = 1;
        }
    }
}
%}

%option noyywrap
%x TAG ATTR

NAME    [a-zA-Z][a-zA-Z0-9_-]{0,48}

%%

"</" {
    closing = 1;
    count = hasSrc = hasHref = 0;
    BEGIN(TAG);
}

"<" {
    closing = 0;
    count = hasSrc = hasHref = 0;
    BEGIN(TAG);
}

<TAG>{NAME} {
    strcpy(tag, yytext);

    if(closing)
        printf("Closing Tag: %s\n", tag);
    else
        printf("Opening Tag: %s\n", tag);

    BEGIN(ATTR);
}

<ATTR>{NAME} {
    printf("Attribute: %s\n", yytext);

    for(i = 0; i < count; i++)
    {
        if(strcmp(attrs[i], yytext) == 0)
        {
            printf("Error: Duplicate attribute: %s\n", yytext);
            err = 1;
        }
    }

    if(count < 50)
        strcpy(attrs[count++], yytext);
    else
    {
        printf("Error: Too many attributes\n");
        err = 1;
    }

    if(strcmp(yytext, "src") == 0)
        hasSrc = 1;

    if(strcmp(yytext, "href") == 0)
        hasHref = 1;
}

<ATTR>\"[^\"\n]*\" {
    printf("Attribute Value: %s\n", yytext);
    printf("Value Length: %d\n", yyleng - 2);
}

<ATTR>\'[^\'\n]*\' {
    printf("Attribute Value: %s\n", yytext);
    printf("Value Length: %d\n", yyleng - 2);
}

<ATTR>"=" { }

<ATTR>"/>" {
    printf("Self-closing Tag: %s\n", tag);
    checkTag(1);
    BEGIN(INITIAL);
}

<ATTR>">" {
    checkTag(0);
    BEGIN(INITIAL);
}

<TAG,ATTR>[ \t\n\r]+ { }

<TAG,ATTR>. {
    printf("Error: Invalid tag content: %s\n", yytext);
    err = 1;
}

<TAG,ATTR><<EOF>> {
    printf("Error: Incomplete tag\n");
    err = 1;
    return 0;
}

[^<\n]+ { }

\n { }

%%

int main()
{
    printf("Enter HTML Document:\n\n");

    yylex();

    while(top >= 0)
    {
        printf("Error: Missing closing tag: %s\n", tags[top]);
        top--;
        err = 1;
    }

    printf("\n--- HTML ANALYSIS REPORT ---\n");
    printf("Heading Tags: %d\n", heading);
    printf("Paragraph Tags: %d\n", para);
    printf("Hyperlinks: %d\n", hyperlinks);
    printf("Image Tags: %d\n", image);

    if(err == 0)
        printf("HTML Document is Valid\n");
    else
        printf("HTML Document is Invalid\n");

    return 0;
}
