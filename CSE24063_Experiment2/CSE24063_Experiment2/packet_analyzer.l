%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int ver, src, dest, proto, port, len;
int tcp = 0, udp = 0, icmp = 0;
int packets = 0, err = 0, active = 0;
int type = 0;
int a, b, c, d;
long num;
char value[100];

void report()
{
    if(!ver || !src || !dest || !proto || !port || !len)
    {
        printf("Error: Missing mandatory fields\n");
        err = 1;
    }

    if(err == 0)
    {
        printf("Packet is Valid\n");

        if(type == 1) tcp++;
        if(type == 2) udp++;
        if(type == 3) icmp++;
    }
    else
        printf("Packet is Invalid\n");
}
%}

%option noyywrap
%x BODY

NUM     [0-9]+
IP      {NUM}\.{NUM}\.{NUM}\.{NUM}
SPACE   [ \t]*

%%

PACKET{SPACE}"{" {
    packets++;
    ver = src = dest = proto = port = len = 0;
    err = type = 0;
    active = 1;
    printf("\n--- PACKET %d ---\n", packets);
    BEGIN(BODY);
}

<BODY>VERSION:{SPACE}{NUM} {
    ver = 1;
    num = atol(strchr(yytext, ':') + 1);
    printf("Version: %ld\n", num);

    if(num != 4)
    {
        printf("Error: Invalid IPv4 version\n");
        err = 1;
    }
}

<BODY>(SOURCE|DESTINATION):{SPACE}{IP} {
    if(yytext[0] == 'S')
        src = 1;
    else
        dest = 1;

    printf("%s\n", yytext);

    sscanf(strchr(yytext, ':') + 1,
           "%d.%d.%d.%d", &a, &b, &c, &d);

    if(a > 255 || b > 255 || c > 255 || d > 255)
    {
        printf("Error: Invalid IPv4 address\n");
        err = 1;
    }
}

<BODY>PROTOCOL:{SPACE}(TCP|UDP|ICMP) {
    proto = 1;

    sscanf(strchr(yytext, ':') + 1, "%99s", value);

    printf("Protocol: %s\n", value);
    printf("Protocol name length: %zu\n", strlen(value));

    if(strcmp(value, "TCP") == 0) type = 1;
    if(strcmp(value, "UDP") == 0) type = 2;
    if(strcmp(value, "ICMP") == 0) type = 3;
}

<BODY>PORT:{SPACE}{NUM} {
    port = 1;
    num = atol(strchr(yytext, ':') + 1);

    printf("Port: %ld\n", num);

    if(num > 65535)
    {
        printf("Error: Invalid port number\n");
        err = 1;
    }
}

<BODY>LENGTH:{SPACE}{NUM} {
    len = 1;
    num = atol(strchr(yytext, ':') + 1);

    printf("Packet Length: %ld\n", num);

    if(num < 20 || num > 65535)
    {
        printf("Error: Invalid packet length\n");
        err = 1;
    }
}

<BODY>"}" {
    report();
    active = 0;
    BEGIN(INITIAL);
}

<BODY>[A-Z]+:[^\n]* {
    printf("Error: Malformed field: %s\n", yytext);
    printf("Field length: %d\n", yyleng);
    err = 1;
}

<*>[ \t\n\r]+ { }

<*>. {
    printf("Error: Unexpected character: %s\n", yytext);
    err = 1;
}

%%

int main()
{
    printf("Enter Packet Details:\n");

    yylex();

    if(active)
    {
        printf("Error: Missing closing brace\n");
        err = 1;
        report();
    }

    printf("\n--- PACKET CLASSIFICATION REPORT ---\n");
    printf("Total Packets: %d\n", packets);
    printf("Valid TCP Packets: %d\n", tcp);
    printf("Valid UDP Packets: %d\n", udp);
    printf("Valid ICMP Packets: %d\n", icmp);

    return 0;
}
