import 'package:exprd/exprd.dart';
import 'package:exprd/src/parser.dart';
import 'package:test/test.dart';

void main() {
  group('Lexer', () {
    test('tokenizes ampersands', () {
      final lexer = Lexer('&');
      final tokens = lexer.tokenize();
      expect(tokens, [Token(type: TokenType.amp, text: '&')]);
    });

    test('tokenizes multiple ampersands', () {
      final lexer = Lexer('&&');
      final tokens = lexer.tokenize();
      expect(tokens, [
        Token(type: TokenType.amp, text: '&'),
        Token(type: TokenType.amp, text: '&'),
      ]);
    });

    test('tokenizes whitespace', () {
      final lexer = Lexer('  \t\n');
      final tokens = lexer.tokenize();
      expect(tokens, [Token(type: TokenType.whitespace, text: '  \t\n')]);
    });

    test('tokenizes identifiers', () {
      final lexer = Lexer('foo bar');
      final tokens = lexer.tokenize();
      expect(tokens, [
        Token(type: TokenType.ident, text: 'foo'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.ident, text: 'bar'),
      ]);
    });

    test('tokenizes pipe', () {
      final lexer = Lexer('|');
      final tokens = lexer.tokenize();
      expect(tokens, [Token(type: TokenType.pipe, text: '|')]);
    });

    test('tokenizes bang', () {
      final lexer = Lexer('!');
      final tokens = lexer.tokenize();
      expect(tokens, [Token(type: TokenType.bang, text: '!')]);
    });

    test('tokenizes illegal characters', () {
      final lexer = Lexer('@');
      final tokens = lexer.tokenize();
      expect(tokens, [Token(type: TokenType.illegal, text: '@')]);
    });

    test('tokenizes complex expression', () {
      final lexer = Lexer('foo & bar && !baz | qux');
      final tokens = lexer.tokenize();
      expect(tokens, [
        Token(type: TokenType.ident, text: 'foo'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.amp, text: '&'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.ident, text: 'bar'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.amp, text: '&'),
        Token(type: TokenType.amp, text: '&'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.bang, text: '!'),
        Token(type: TokenType.ident, text: 'baz'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.pipe, text: '|'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.ident, text: 'qux'),
      ]);
    });

    test('handles empty input', () {
      final lexer = Lexer('');
      final tokens = lexer.tokenize();
      expect(tokens, isEmpty);
    });

    test("tokenizes full expression", () {
      final lexer = Lexer('per & !gat | can ^ mon');
      final tokens = lexer.tokenize();
      expect(tokens, [
        Token(type: TokenType.ident, text: 'per'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.amp, text: '&'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.bang, text: '!'),
        Token(type: TokenType.ident, text: 'gat'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.pipe, text: '|'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.ident, text: 'can'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.caret, text: '^'),
        Token(type: TokenType.whitespace, text: ' '),
        Token(type: TokenType.ident, text: 'mon'),
      ]);
    });
  });
  group('Parser', () {
    test('parses simple expression', () {
      var parser = Parser('per & gat | can ^ mon');
      expect(parser.dump(), '(| (& per gat) (^ can mon))');
    });

    test('parses complex expression', () {
      var parser = Parser('per & !gat | can ^ mon');
      expect(parser.dump(), '(| (& per (! gat)) (^ can mon))');
    });
  });
}
