package lexer

import "core:unicode"
import "core:fmt"

lex :: proc (content: string) -> []Token {
// This function converts each character from `content` into a Token,
// so you can reserve a capacity equal to the length of `content` to
// reduce re-allocations.
    tokens := make([dynamic]Token, 0, len(content))

    for codepoint, _ in content {
        switch {
        case codepoint == '+': append( &tokens, Token { value =  '+', type =  TokenType.Plus } )
        case codepoint == '(': append( &tokens, Token { value =  '(', type =  TokenType.ParenthesisOpen } )
        case codepoint == ')': append( &tokens, Token { value =  ')', type =  TokenType.ParenthesisClose } )
        case codepoint == '!': append( &tokens, Token { value =  '!', type =  TokenType.Exclamation } )
        case codepoint == '$': append( &tokens, Token { value =  '$', type =  TokenType.Dollar } )
        case codepoint == '%': append( &tokens, Token { value =  '%', type =  TokenType.Percent } )
        case codepoint == '^': append( &tokens, Token { value =  '^', type =  TokenType.Caret } )
        case codepoint == '"': append( &tokens, Token { value =  '"', type =  TokenType.Quote } )
        case codepoint == '<': append( &tokens, Token { value =  '<', type =  TokenType.LessThan } )
        case codepoint == '>': append( &tokens, Token { value =  '>', type =  TokenType.GreaterThan } )
        case codepoint == ':': append( &tokens, Token { value =  ':', type =  TokenType.Colon } )
        case codepoint == '|': append( &tokens, Token { value =  '|', type =  TokenType.VerticalLine } )
        case codepoint == '`': append( &tokens, Token { value =  '`', type =  TokenType.Tick } )
        case codepoint == '~': append( &tokens, Token { value =  '~', type =  TokenType.Tilde } )
        case codepoint == '§': append( &tokens, Token { value =  '§', type =  TokenType.Section } )
        case codepoint == '±': append( &tokens, Token { value =  '±', type =  TokenType.PlusMinus } )
        case codepoint == ',': append( &tokens, Token { value =  ',', type =  TokenType.Comma } )
        case codepoint == ';': append( &tokens, Token { value =  ';', type =  TokenType.SemiColon } )
        case codepoint == '=': append( &tokens, Token { value =  '=', type =  TokenType.Equal } )
        case codepoint == '_': append( &tokens, Token { value =  '_', type =  TokenType.Underscore } )
        case codepoint == '[': append( &tokens, Token { value =  '[', type =  TokenType.BracketOpen } )
        case codepoint == ']': append( &tokens, Token { value =  ']', type =  TokenType.BracketClose } )
        case codepoint == '{': append( &tokens, Token { value =  '{', type =  TokenType.CurlyBraceOpen } )
        case codepoint == '}': append( &tokens, Token { value =  '}', type =  TokenType.CurlyBraceClose } )
        case codepoint == '.': append( &tokens, Token { value =  '.', type =  TokenType.Period } )
        case codepoint == ' ': append( &tokens, Token { value =  ' ', type =  TokenType.Whitespace } )
        case codepoint == '#': append( &tokens, Token { value =  '#', type =  TokenType.Octothorp } )
        case codepoint == '@': append( &tokens, Token { value =  '@', type =  TokenType.At } )
        case codepoint == '/': append( &tokens, Token { value =  '/', type =  TokenType.ForwardSlash } )
        case codepoint == '-': append( &tokens, Token { value =  '-', type =  TokenType.Minus } )
        case codepoint == '*': append( &tokens, Token { value =  '*', type =  TokenType.Asterisk } )
        case codepoint == '?': append( &tokens, Token { value =  '?', type =  TokenType.Question } )
        case codepoint == '&': append( &tokens, Token { value =  '&', type =  TokenType.Ampersand } )

        case codepoint == '\'': append( &tokens, Token { value =  '\'', type =  TokenType.Apostrophe } )
        case codepoint == '\\': append( &tokens, Token { value =  '\\', type =  TokenType.ForwardSlash } )
        case codepoint == '\a': append( &tokens, Token { value =  '\a', type =  TokenType.Bel } )
        case codepoint == '\b': append( &tokens, Token { value =  '\b', type =  TokenType.Backspace } )
        case codepoint == '\e': append( &tokens, Token { value =  '\e', type =  TokenType.Escape } )
        case codepoint == '\f': append( &tokens, Token { value =  '\f', type =  TokenType.FormFeed } )
        case codepoint == '\n': append( &tokens, Token { value =  '\n', type =  TokenType.Newline } )
        case codepoint == '\r': append( &tokens, Token { value =  '\r', type =  TokenType.CarriageReturn } )
        case codepoint == '\t': append( &tokens, Token { value =  '\t', type =  TokenType.Tab } )
        case codepoint == '\v': append( &tokens, Token { value =  '\v', type =  TokenType.VerticalTab } )

        case unicode.is_letter(codepoint): append( &tokens, Token { value = codepoint, type =  TokenType.Letter } )
        case unicode.is_digit(codepoint): append( &tokens, Token { value = codepoint, type =  TokenType.Number } )

        case: append(&tokens, Token { value = '□', type = TokenType.Unknown } )
        }
    }

    return tokens[:]
}
