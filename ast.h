/* ast.h Node definition shared by lexer and parser */
#ifndef AST_H
#define AST_H

typedef struct Node {
    char op;            /* operator: '+', '-', '*', '/', '^', or 'N' for NEG. '\0' for leaf */
    int value;          /* used only when op=='\0' */
    struct Node* left;  /* left child */
    struct Node* right; /* right child */
} Node;

Node* makeNode(char op, Node* left, Node* right);
Node* makeLeaf(int value);
int evaluate(Node *n);
void printTree(Node *n, int depth);
void freeTree(Node *n);

#endif
