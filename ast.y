%{
#include <stdio.h>
#include <stdlib.h>
#include <math.h> /* Required for pow() in Task 1 */
#include "ast.h"

int yylex();
void yyerror(char *s);
%}

%union {
    int ival;
    Node *nptr;
}

%token <ival> NUMBER
%type <nptr> expr

/* Precedence rules: lowest to highest */
%left '+' '-'
%left '*' '/'
%right UMINUS  
%right '^'     

%%

calc:
      /* empty */
    | calc expr '\n'
      {
          printf("\n--- Expression Tree ---\n");
          printTree($2, 0);
          printf("\n--- Result : %d ---\n\n", evaluate($2));
          freeTree($2);
      }
    ;

expr:
      expr '+' expr      { $$ = makeNode('+', $1, $3); }
    | expr '-' expr      { $$ = makeNode('-', $1, $3); }
    | expr '*' expr      { $$ = makeNode('*', $1, $3); }
    | expr '/' expr      { $$ = makeNode('/', $1, $3); }
    | expr '^' expr      { $$ = makeNode('^', $1, $3); } 
    | '-' expr %prec UMINUS
                         { $$ = makeNode('N', $2, NULL); } 
    | '(' expr ')'       { $$ = $2; }                    
    | NUMBER             { $$ = makeLeaf($1); }
    ;

%%

Node *makeNode(char op, Node *left, Node *right) {
    Node *n = malloc(sizeof(Node));
    n->op = op;
    n->value = 0;
    n->left = left;
    n->right = right;
    return n;
}

Node *makeLeaf(int value) {
    Node *n = malloc(sizeof(Node));
    n->op = '\0';
    n->value = value;
    n->left = NULL;
    n->right = NULL;
    return n;
}

int evaluate(Node *n) {
    if (n == NULL) 
        return 0;

    if (n->op == '\0') 
        return n->value;

    /* Task 2: Handle unary negation directly */
    if (n->op == 'N') 
        return -evaluate(n->left);

    int l = evaluate(n->left);
    int r = evaluate(n->right);

    switch(n->op) {
        case '+': return l + r;
        case '-': return l - r;
        case '*': return l * r;
        case '/': 
            if (r == 0) {
                fprintf(stderr, "Runtime Error: Division by zero\n");
                return 0;
            }
            return l / r;
        case '^': return (int)pow(l, r); /* Task 1 */
    }
    return 0;
}

void printTree(Node *n, int depth) {
    if (n == NULL) 
        return;

    /* Sideways printing: Right subtree first */
    printTree(n->right, depth + 1);

    for (int i = 0; i < depth; i++) 
        printf("    ");

    if (n->op == '\0') 
        printf("%d\n", n->value);
    else if (n->op == 'N') 
        printf("NEG\n"); /* Task 2 requirement */
    else 
        printf("%c\n", n->op);

    /* Left subtree */
    printTree(n->left, depth + 1);
}

void freeTree(Node *n) {
    if (n == NULL) 
        return;
    freeTree(n->left);
    freeTree(n->right);
    free(n);
}

int main() {
    printf("AST Calculator (Ctrl+D to quit)\n\n");
    yyparse();
    return 0;
}

void yyerror(char *s) {
    printf("Syntax Error: %s\n", s);
}
