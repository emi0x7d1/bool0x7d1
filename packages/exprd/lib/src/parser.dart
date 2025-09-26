import 'package:exprd/src/lexer.dart';
import 'package:exprd/src/token.dart';

// Parsed based on https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing.html
class Parser {
  final List<Token> _tokens;

  int _index = 0;

  Parser(String input) : _tokens = Lexer(input).tokenize();

  void parse() {
    _parseInfix(0);
  }

  Expression _parseInfix(int minBP) {
    var leftOperand = nextToken();

    Expression expr;
    switch (leftOperand.type) {
      case TokenType.ident:
        expr = IdentExpression(leftOperand);
      case TokenType.bang:
        expr = PrefixExpression(
          leftOperand,
          _parseInfix(prefixBindingPower(TokenType.bang)),
        );
      default:
        throw Exception('Expected identifier or prefix operator');
    }

    while (true) {
      var operator = peekToken();
      if (operator.type == TokenType.eof) {
        break;
      }
      if (!operator.type.isOperator) {
        throw Exception('Expected operator');
      }

      var (leftBP, rightBP) = infixBindingPower(operator.type);
      if (leftBP < minBP) {
        break;
      }
      nextToken();

      var rightOperand = _parseInfix(rightBP);
      expr = InfixExpression(expr, operator, rightOperand);
    }

    return expr;
  }

  Token nextToken() {
    if (_index >= _tokens.length) {
      return Token(type: TokenType.eof, text: '');
    }
    var token = _tokens[_index++];
    if (token.type == TokenType.whitespace) {
      return nextToken();
    }
    return token;
  }

  Token peekToken([int offset = 0]) {
    if ((_index + offset) >= _tokens.length) {
      return Token(type: TokenType.eof, text: '');
    }
    var token = _tokens[_index + offset];
    if (token.type == TokenType.whitespace) {
      return peekToken(offset + 1);
    }
    return token;
  }

  String dump() {
    var expr = _parseInfix(0);
    return expr.dump();
  }
}

abstract class Expression {
  String dump();
}

class IdentExpression extends Expression {
  final Token ident;

  IdentExpression(this.ident);

  @override
  String dump() {
    return ident.text;
  }
}

class PrefixExpression extends Expression {
  final Token operator;
  final Expression operand;

  PrefixExpression(this.operator, this.operand);

  @override
  String dump() {
    return '(${operator.text} ${operand.dump()})';
  }
}

class InfixExpression extends Expression {
  final Expression left;
  final Token operator;
  final Expression right;

  InfixExpression(this.left, this.operator, this.right);

  @override
  String dump() {
    return '(${operator.text} ${left.dump()} ${right.dump()})';
  }
}

(int, int) infixBindingPower(TokenType type) {
  switch (type) {
    case TokenType.pipe:
      return (1, 2);
    case TokenType.amp:
      return (3, 4);
    case TokenType.bang:
      return (5, 6);
    case TokenType.caret:
      return (7, 8);
    default:
      throw ArgumentError('Invalid token type: $type');
  }
}

int prefixBindingPower(TokenType type) {
  switch (type) {
    case TokenType.bang:
      return 9;
    default:
      return 0;
  }
}
