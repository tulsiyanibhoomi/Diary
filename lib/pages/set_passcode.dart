import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../components/number_button.dart';
import '../utils/passcode.dart';

class SetPasscodeScreen extends StatefulWidget {
  final PasscodeType type;
  const SetPasscodeScreen({super.key, required this.type});

  @override
  State<SetPasscodeScreen> createState() => _SetPasscodeScreenState();
}

class _SetPasscodeScreenState extends State<SetPasscodeScreen> {
  final secureStorage = FlutterSecureStorage();
  bool isConfirmStep = false;
  String enteredPin = '';
  String firstPin = '';

  Future<void> _savePasscode(String pin) async {
    await secureStorage.write(key: getStorageKey(widget.type), value: pin);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${widget.type == PasscodeType.app ? "APP" : "DIARY"} Passcode saved!",
          ),
        ),
      );

      Navigator.pop(context);
    }
  }


  void _onKeyPressed(String value) {
    Feedback.forTap(context);
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);

    if (value == 'back') {
      if (enteredPin.isNotEmpty) {
        setState(() {
          enteredPin = enteredPin.substring(0, enteredPin.length - 1);
        });
      }
      return;
    }

    if (enteredPin.length < 4) {
      setState(() {
        enteredPin += value;
      });

      if (enteredPin.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!isConfirmStep) {
            // First step done, move to confirmation
            setState(() {
              firstPin = enteredPin;
              enteredPin = '';
              isConfirmStep = true;
            });
          } else {
            // Confirmation step
            if (enteredPin == firstPin) {
              _savePasscode(enteredPin);
            } else {
              setState(() {
                enteredPin = '';
                firstPin = '';
                isConfirmStep = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Passcodes did not match. Try again.")),
              );
            }
          }
        });
      }
    }
  }

  Widget _buildPinDisplay() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
            (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: index < enteredPin.length ? Colors.black : Colors.transparent,
            border: Border.all(color: Colors.grey),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return GestureDetector(
      onTap: () => _onKeyPressed('back'),
      child: Container(
        margin: const EdgeInsets.all(8),
        width: 80,
        height: 80,
        alignment: Alignment.center,
        child: const Icon(Icons.backspace, size: 28),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Set Passcode")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isConfirmStep ? 'Confirm your Passcode' : 'Enter 4-digit Passcode',
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 20),
          _buildPinDisplay(),
          const SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (var i = 1; i <= 9; i++)
                NumberButton(number: i.toString(), onPressed: _onKeyPressed),
              const SizedBox(width: 80, height: 80),
              NumberButton(number: '0', onPressed: _onKeyPressed),
              _buildBackspaceButton(),
            ],
          ),
        ],
      ),
    );
  }
}