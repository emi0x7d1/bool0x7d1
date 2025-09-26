import 'token.dart';

class Lexer {
  final String _input;
  int _index = 0;

  Lexer(this._input);

  List<Token> tokenize() {
    final List<Token> tokens = [];
    var token = nextToken();
    while (token.type != TokenType.eof) {
      tokens.add(token);
      token = nextToken();
    }
    return tokens;
  }

  Token nextToken() {
    // Consume whitespace.
    final wsStart = _index;
    while (_index < _input.length && _isWhitespace(_input[_index])) {
      _index++;
    }
    if (wsStart != _index) {
      return Token(
        type: TokenType.whitespace,
        text: _input.substring(wsStart, _index),
      );
    }

    // If we're at the end, return null.
    if (_index >= _input.length) return Token(type: TokenType.eof, text: '');

    // Start lexing.
    final String ch = _input[_index];

    // - Handle identifiers.
    if (_isIdentStart(ch)) {
      return _consumeIdent();
    }

    // - Handle single-character tokens
    final tokenType = _singleCharTokenType(ch);
    if (tokenType != null) {
      _index++;
      return Token(type: tokenType, text: ch);
    }

    // - Handle illegal characters
    _index++;
    return Token(type: TokenType.illegal, text: ch);
  }

  Token _consumeIdent() {
    final int start = _index;
    _index++;
    while (_index < _input.length && _isIdentPart(_input[_index])) {
      _index++;
    }
    return Token(type: TokenType.ident, text: _input.substring(start, _index));
  }

  bool _isWhitespace(String ch) => ' \t\n\r'.contains(ch);

  bool _isIdentStart(String ch) => RegExp(r'^[a-zA-Z_]$').hasMatch(ch);

  bool _isIdentPart(String ch) => RegExp(r'^[a-zA-Z0-9_]$').hasMatch(ch);

  TokenType? _singleCharTokenType(String ch) {
    switch (ch) {
      case '&':
        return TokenType.amp;
      case '|':
        return TokenType.pipe;
      case '!':
        return TokenType.bang;
      case '^':
        return TokenType.caret;
      default:
        return null;
    }
  }
}
