/// Token types recognized by the lexer.
enum TokenType {
  ident,
  amp,
  pipe,
  bang,
  caret,
  whitespace,
  eof,
  illegal;

  bool get isOperator =>
      this == amp || this == pipe || this == bang || this == caret;
}

/// A lexical token consisting of a [type] and the original [text].
class Token {
  final TokenType type;
  final String text;

  const Token({required this.type, required this.text});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Token &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          text == other.text;

  @override
  int get hashCode => type.hashCode ^ text.hashCode;

  @override
  String toString() => 'Token(type: $type, text: "$text")';
}
