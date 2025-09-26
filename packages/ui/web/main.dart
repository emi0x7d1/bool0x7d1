import 'package:exprd/exprd.dart';
import 'package:web/web.dart' as web;

void main() {
  if (web.window.localStorage.getItem('justReloaded') == 'true') {
    web.window.localStorage.removeItem('justReloaded');
    init();
    return;
  }
  web.window.location.reload();
  web.window.localStorage.setItem('justReloaded', 'true');
}

void init() {
  web.document.getElementById('input')?.onChange.listen((event) {
    final input = event.target as web.HTMLInputElement;
    final parser = Parser(input.value);
    try {
      final output = parser.dump();
      web.document.getElementById('output')?.textContent = output;
    } on Exception catch (e) {
      web.document.getElementById('output')?.textContent = e.toString();
    }
  });
}
