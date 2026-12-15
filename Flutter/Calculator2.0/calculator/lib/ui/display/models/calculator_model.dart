import 'package:calculator/services/calc_tree_generator.dart';
import 'package:calculator/services/tree_evaluator.dart';
import 'package:material_ui/material_ui.dart';

class CalculatorModel extends ChangeNotifier {
  String displayText = '';

  num result = 0;
  int validExpression = 0;

  int parenIndicator = 0;
  int negateIndicator = 0;

  /// Take in characters from the button matrix.
  /// If the newCharacter is a digit, add it to a number string and pass it to the tree generator.
  /// If the negation flag is set,
  ///   once the number is input, multiply it by -1 and pass the result to the tree generator.
  void updateExpression(String newCharacter) {
    validExpression = 0;
    if (newCharacter == '=') {
      validExpression = _validateExpression();
      if (validExpression == 0) {
        if (displayText.isEmpty) {
          displayText = "0=0";
        } else if (displayText == "0=0") {
          // if user repeatedly enters an empty string, do nothing.
        } else if (displayText.contains('=')) {
          // i.e. 4*3=12 -> 12*3=36
          _repeatOperation();
        } else {
          _treeHandler();
        }
      }
    } else if ((_isOperator(newCharacter) || newCharacter == '(') &&
        displayText.contains('=')) {
      _continueOperation(newCharacter);
    } else if (newCharacter == '(') {
      _parenHandler();
    } else if (newCharacter == 'C') {
      _clearDisplayText();
    } else if (newCharacter == 'b') {
      _backspace();
    } else if (newCharacter == 'n') {
      _negationHandler();
    } else {
      displayText += newCharacter;
    }

    if (displayText.length > 20) {
      // Find some way to notify the user that only
      //  20 characters are allowed in the display.

      displayText = displayText.substring(0, 20);
    }

    notifyListeners();
  }

  int _validateExpression() {
    // Check if the first or last character in the expression is an operator.
    if (_isOperator(displayText[0]) ||
        _isOperator(displayText[displayText.length - 1])) {
      return 1;
    }

    // Check if two operators are next to each other i.e. '*+'.
    int i = 1;
    while (i < displayText.length - 1) {
      if (_isOperator(displayText[i]) && _isOperator(displayText[i + 1])) {
        return 2;
      }
      i++;
    }

    // displayText is valid
    return 0;
  }

  /// If the most recent character is an operator, add '(0-' and set the negateIndicator high.
  ///     This will tell the system to add a parenthesis before the next operator.
  /// Else, strip the most recent operand and subtract it from zero wrapped in parentheses.
  void _negationHandler() {
    String negate = '(0-';
    if (_isOperator(displayText[displayText.length - 1])) {
      negateIndicator = 1;
      displayText += negate;
      displayText += '(-';
    } else {
      int index = displayText.length - 1;
      while (index > 0 && !_isOperator(displayText[index])) {
        index --;
      }

      String exp = displayText.substring(0, index + 1);
      String operand = displayText.substring(index + 1);
      displayText = '$exp$negate$operand)';
      displayText = '$exp(-$operand)';
    }
  }

  void _continueOperation(String newCharacter) {
    String r = _extractResult();

    if (result < 0) {
      displayText = '(0-$r)';
      displayText = '($r)';
    } else {
      if (newCharacter == '(') {
        displayText = '$r*$newCharacter';
        displayText = '$r*$newCharacter';
        parenIndicator++;
      } else {
        displayText = '$r$newCharacter';
        displayText = '$r$newCharacter';
      }
    }
  }

  void _repeatOperation() {
    int equalIndex = _equalIndex();
    // Extract result from displayText
    String r = _extractResult();
    // Find the index of the first operator.
    int index = 0;
    String leadingParens = '';
    while (!_isOperator(displayText[index])) {
      if (displayText[index] == '(') {
        leadingParens += '(';
      }

      index++;
    }
    // Extract everything except the first operator and the equal sign.
    String secondHalfNewExp = displayText.substring(index, equalIndex);
    displayText = '$leadingParens$r$secondHalfNewExp';
    displayText = '$leadingParens$r$secondHalfNewExp';
    _treeHandler();
  }

  void _treeHandler() {
    // Instantiate calculator tree on displayText
    // Generate and evaluate the tree.
    TreeGenerator tree = TreeGenerator(displayText);
    tree.generateTree();
    result = TreeEvaluator.evaluate(tree);
    if (result % 1 == 0) {
      result = result.truncate();
    }

    displayText += '=$result';
  }

  void _parenHandler() {
    /*
       * Add open paren when:
       *  the display text is empty
       *  the previous character is an operator
       */
    if (parenIndicator > 0) {
      if (displayText.isEmpty) {
        displayText += '(';
        displayText += '(';
        parenIndicator++;
      } else if (displayText[displayText.length - 1] == '(' ||
          _isOperator(displayText[displayText.length - 1])) {
        displayText += '(';
        displayText += '(';
        parenIndicator++;
      } else {
        displayText += ')';
        displayText += ')';
        parenIndicator--;
      }
    } else {
      displayText += '(';
      displayText += '(';
      parenIndicator++;
    }
  }

  void _clearDisplayText() {
    displayText = displayText = '';
    parenIndicator = 0;
    result = 0;
  }

  void _backspace() {
    if (displayText.length - 1 <= 0) {
      displayText = displayText = '';
      parenIndicator = 0;
    } else {
      if (displayText[displayText.length - 1] == '(') {
        parenIndicator--;
      }

      displayText = displayText.substring(0, displayText.length - 1);
      displayText = displayText.substring(0, displayText.length - 1);
    }
  }

  bool _isOperator(String character) {
    return character == '+' ||
        character == '-' ||
        character == '*' ||
        character == '/';
  }

  String _extractResult() {
    return displayText.substring(_equalIndex() + 1);
  }

  int _equalIndex() {
    return displayText.indexOf('=');
  }
}
