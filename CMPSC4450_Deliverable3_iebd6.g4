grammar CMPSC4450_Deliverable3_iebd6;


// a bunch of java to make indentations work properly
// tracks indentation depth with indent/dedent tokens
tokens { INDENT, DEDENT }

@lexer::members {
private java.util.LinkedList<Token> tokens = new java.util.LinkedList<>();
private java.util.Stack<Integer> indents = new java.util.Stack<>();

{
    indents.push(0);
}

@Override
public void emit(Token t) {
    super.setToken(t);
    tokens.offer(t);
}

@Override
public Token nextToken() {
    if (!tokens.isEmpty()) {
        return tokens.poll();
    }
    if (_input.LA(1) == EOF && indents.size() > 1) {
        tokens.offer(commonToken(NEWLINE, "\n"));
        while (indents.size() > 1) {
            indents.pop();
            tokens.offer(commonToken(CMPSC4450_Deliverable3_iebd6Parser.DEDENT, ""));
        }
        tokens.offer(commonToken(EOF, "<EOF>"));
        return tokens.poll();
    }
    Token next = super.nextToken();
    return tokens.isEmpty() ? next : tokens.poll();
}

private CommonToken commonToken(int type, String text) {
    CommonToken t = new CommonToken(type, text);
    t.setLine(getLine());
    t.setCharPositionInLine(getCharPositionInLine());
    return t;
}

private int getIndentLength(String spaces) {
    int count = 0;
    for (char ch : spaces.toCharArray()) {
        count += (ch == '\t') ? 4 : 1;
    }
    return count;
}
}

// parser stuff:
// starting point: zero or more statements or blank lines, ending at EOF
program
    : (statement | NEWLINE)* EOF
    ;

// statements are an assignment followed by at least one newline or the end of the file
statement
    : ID assignment expression (NEWLINE+ | EOF)
    | ifStatement
    | whileStatement
    | forStatement
    ;

// if statement has to have an if. it can have infinite elifs, but only one else. also they check for colons
ifStatement
    : 'if' expression ':' block
     ('elif' expression ':' block)*
     ('else' ':' block)?
    ;

// reading for loops is fairly simple, just the keyword. for needs an in too
whileStatement
    : 'while' expression ':' block
    ;

forStatement
    : 'for' ID 'in' expression ':' block
    ;

// blocks are defined without bracket (what a sad world) so we check for indentation.
block
    : NEWLINE INDENT statement+ DEDENT
    ;

assignment
    : '=' 
    | '+=' 
    | '-=' 
    | '*=' 
    | '/='
    | '%='
    ;
// expressions: ordered from highest precedence to lowest
expression
    : '(' expression ')'                  // parentheses
    | ID '(' (expression (',' expression)*)? ')' // function calls like range(0,5)
    | 'not' expression                      // not operator
    | '-' expression                      // unary minus (handles -1000)
    | expression ('*' | '/' | '%') expression   // multiplication, division, modulo
    | expression ('+' | '-') expression         // addition, subtraction
    | expression ('<' | '<=' | '>' | '>=' | '==' | '!=') expression // comparison
    | expression 'and' expression    // and operator
    | expression 'or' expression    // or operator
    | list                          // array / list literal
    | BOOL                          // boolean
    | ID                            // variable reference
    | FLOAT                         // floating point number
    | INT                           // integer
    | STRING                        // string
    ;

// lists: brackets containing an optional comma-separated list of expressions
list
    : '[' (expression (',' expression)*)? ']'
    ;

// lexer stuff:
// these are basic types and their possible definitions
BOOL
    : 'True' 
    | 'False'
    ;

ID
    : [a-zA-Z_][a-zA-Z0-9_]*
    ;

FLOAT
    : [0-9]+ '.' [0-9]+
    ;

INT
    : [0-9]+
    ;

// comments here are reading for any amount of text in quotes
BLOCK_COMMENT
    : ('\'\'\'' .*? '\'\'\'' | '"""' .*? '"""') -> skip
    ;
STRING
    : '"' (~["\r\n])* '"'
    | '\'' (~['\r\n])* '\''
    ;
// we care about newlines here.
// newlines are substantially more complex with indentation being a factor
// notably i had to cite the class these tokens are from in the java portion below which makes it way longer
NEWLINE
    : ('\r'? '\n') [ \t]*
      {
        int nextCh = _input.LA(1);
        if (nextCh == '\r' || nextCh == '\n' || nextCh == '#' || nextCh == EOF) {
            skip();
        } else {
            String text = getText();
            String spaces = text.substring(text.lastIndexOf('\n') + 1);
            int indent = getIndentLength(spaces);
            int prev = indents.peek();
            emit(commonToken(NEWLINE, "\n"));
            if (indent > prev) {
                indents.push(indent);
                emit(commonToken(CMPSC4450_Deliverable3_iebd6Parser.INDENT, ""));
            } else {
                while (indent < indents.peek()) {
                    indents.pop();
                    emit(commonToken(CMPSC4450_Deliverable3_iebd6Parser.DEDENT, ""));
                }
            }
        }
      }
    ;
// white space is still pretty simple though
WS
    : [ \t]+ -> skip
    ;
COMMENT
    : '#' ~[\r\n]* -> skip
    ;