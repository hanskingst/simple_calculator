// lib/calculator.dart
import 'package:flutter/material.dart';

class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  String _display = "0";
  String _expression = "";
  double? _firstOperand;
  String? _operator;
  bool _startNewNumber = true;

  final List<List<String>> _buttonLayout = [
    ['C', '±', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '⌫', '='],
  ];

  void _handleInput(String value) {
    setState(() {
      switch (value) {
        case 'C':
          _clear();
          break;
        case '±':
          _toggleSign();
          break;
        case '%':
          _percentage();
          break;
        case '⌫':
          _backspace();
          break;
        case '=':
          _calculateResult();
          break;
        case '÷':
        case '×':
        case '−':
        case '+':
          _handleOperator(value);
          break;
        case '.':
          _addDecimal();
          break;
        default:
          _addDigit(value);
      }
    });
  }

  void _clear() {
    _display = "0";
    _expression = "";
    _firstOperand = null;
    _operator = null;
    _startNewNumber = true;
  }

  void _toggleSign() {
    if (_display == "0" || _display == "Error") return;

    if (_display.startsWith('-')) {
      _display = _display.substring(1);
    } else {
      _display = '-$_display';
    }
  }

  void _percentage() {
    if (_display == "Error") return;

    double value = double.tryParse(_display) ?? 0;
    _display = _formatNumber(value / 100);
    _startNewNumber = true;
  }

  void _backspace() {
    if (_display == "Error" || _startNewNumber) {
      _display = "0";
      _startNewNumber = true;
      return;
    }

    if (_display.length > 1) {
      _display = _display.substring(0, _display.length - 1);
      if (_display == '-') {
        _display = "0";
        _startNewNumber = true;
      }
    } else {
      _display = "0";
      _startNewNumber = true;
    }
  }

  void _addDigit(String digit) {
    if (_display == "Error") {
      _clear();
    }

    if (_startNewNumber) {
      _display = digit;
      _startNewNumber = false;
    } else {
      if (_display == "0") {
        _display = digit;
      } else {
        _display += digit;
      }
    }
  }

  void _addDecimal() {
    if (_display == "Error") {
      _clear();
    }

    if (_startNewNumber) {
      _display = "0.";
      _startNewNumber = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _handleOperator(String op) {
    if (_display == "Error") {
      _clear();
      return;
    }

    double currentValue = double.tryParse(_display) ?? 0;

    if (_firstOperand == null) {
      _firstOperand = currentValue;
      _expression = "$_display $op";
    } else if (_operator != null && !_startNewNumber) {
      _calculateResult();
      _firstOperand = double.tryParse(_display) ?? 0;
      _expression = "$_display $op";
    } else {
      _expression = "$_display $op";
    }

    _operator = op;
    _startNewNumber = true;
  }

  void _calculateResult() {
    if (_firstOperand == null || _operator == null || _display == "Error") {
      return;
    }

    double secondOperand = double.tryParse(_display) ?? 0;
    double result;

    try {
      switch (_operator) {
        case '+':
          result = _firstOperand! + secondOperand;
          break;
        case '−':
          result = _firstOperand! - secondOperand;
          break;
        case '×':
          result = _firstOperand! * secondOperand;
          break;
        case '÷':
          if (secondOperand == 0) {
            _display = "Error";
            _expression = "";
            _firstOperand = null;
            _operator = null;
            _startNewNumber = true;
            return;
          }
          result = _firstOperand! / secondOperand;
          break;
        default:
          return;
      }

      _expression = "";
      _display = _formatNumber(result);
      _firstOperand = null;
      _operator = null;
      _startNewNumber = true;
    } catch (e) {
      _display = "Error";
      _expression = "";
      _firstOperand = null;
      _operator = null;
      _startNewNumber = true;
    }
  }

  String _formatNumber(double number) {
    // Handle very large and very small numbers
    if (number.abs() > 1e10 || (number.abs() < 1e-6 && number != 0)) {
      return number.toStringAsExponential(6).replaceAll(RegExp(r'0+e'), 'e');
    }

    // Format to remove unnecessary decimal places
    String result = number.toStringAsFixed(10);
    result = result.replaceAll(RegExp(r'0+$'), '');
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }

    return result;
  }

  Color _getButtonColor(String text) {
    if ('÷×−+='.contains(text)) {
      return Colors.deepOrange;
    } else if ('C±%'.contains(text)) {
      return Colors.grey.shade700;
    } else {
      return Colors.grey.shade800;
    }
  }

  Color _getTextColor(String text) {
    if (text == 'C') {
      return Colors.redAccent;
    }
    return Colors.white;
  }

  Widget _buildButton(String text) {
    return GestureDetector(
      onTap: () => _handleInput(text),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _getButtonColor(text),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: _getTextColor(text),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Calculator',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Display area
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_expression.isNotEmpty)
                    Text(
                      _expression,
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Buttons grid
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: _buttonLayout.map((row) {
                  return Expanded(
                    child: Row(
                      children: row.map((button) {
                        if (button == '0') {
                          return Expanded(
                            flex: 2,
                            child: _buildButton(button),
                          );
                        }
                        return Expanded(
                          child: _buildButton(button),
                        );
                      }).toList(),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
