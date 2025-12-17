import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../components/number_button.dart';
import '../utils/passcode.dart';

class LockScreen extends StatefulWidget {
  final PasscodeType type;
  final VoidCallback onUnlocked;

  const LockScreen({super.key, required this.type, required this.onUnlocked});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  String enteredPin = '';

  Future<void> _verifyPin(String pin) async {
    final storedPin = await secureStorage.read(key: getStorageKey(widget.type));
    if (pin == storedPin) {
      widget.onUnlocked();
    }
    else {
      setState(() => enteredPin = '');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect Passcode')),
      );
    }
  }

  void _onKeyPressed(String value) {
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);

    if (value == 'back') {
      if (enteredPin.isNotEmpty) {
        setState(() {
          enteredPin = enteredPin.substring(0, enteredPin.length - 1);
        });
      }
    } else {
      if (enteredPin.length < 4) {
        setState(() {
          enteredPin += value;
        });
        if (enteredPin.length == 4) {
          Future.delayed(const Duration(milliseconds: 300), () {
            _verifyPin(enteredPin);
          });
        }
      }
    }
  }

  Widget _buildPinIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color:
                index < enteredPin.length ? Colors.black : Colors.transparent,
            border: Border.all(color: Colors.grey),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return NumberButton(
      number: number,
      onPressed: _onKeyPressed,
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
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Padding(
            //   padding: const EdgeInsets.only(bottom: 24),
            //   child: Image.asset(
            //     'assets/logo.png',
            //     height: 100,
            //   ),
            // ),
            const Text(
              'Enter Passcode',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildPinIndicator(),
            const SizedBox(height: 40),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (var i = 1; i <= 9; i++) _buildNumberButton(i.toString()),
                const SizedBox(width: 80, height: 80),
                _buildNumberButton('0'),
                _buildBackspaceButton(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
