%{
#include <stdlib.h>
#include "ast.h"
#include "ast.tab.h"
%}

%%

[0-9]+              { yylval.ival = atoi(yytext); return NUMBER; }
[+\-*/^()\n]        { return yytext[0]; }
[ \t]               { /* skip whitespace */ }
.                   { /* ignore unrecognized characters */ }

%%

int yywrap() {
    return 1;
}
