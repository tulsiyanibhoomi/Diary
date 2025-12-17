import 'package:diary/database/diary_database.dart';
import 'package:diary/pages/font_style_selector.dart';
import 'package:diary/pages/set_passcode.dart';
import 'package:diary/pages/theme_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../database/database_functions.dart';
import '../utils/passcode.dart';
import 'lock_screen.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool _notificationsEnabled = true;

  void _toggleNotifications(bool value) {
    setState(() {
      _notificationsEnabled = value;
    });
  }

  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  Future<void> _showAppLockOptions() async {
    final _appLockEnabled = await secureStorage.containsKey(
      key: getStorageKey(PasscodeType.app),
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.lock_reset),
              title:
                  Text(_appLockEnabled ? 'Change Passcode' : 'Enable App Lock'),
              onTap: () async {
                Navigator.pop(context);

                if (_appLockEnabled) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LockScreen(
                        type: PasscodeType.app,
                        onUnlocked: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SetPasscodeScreen(type: PasscodeType.app),
                              ));
                        },
                      ),
                    ),
                  );
                } else {
                  _navigate(SetPasscodeScreen(type: PasscodeType.app));
                }
              },
            ),
            if (_appLockEnabled)
              ListTile(
                leading: const Icon(Icons.lock_open),
                title: const Text('Disable App Lock'),
                onTap: () async {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LockScreen(
                          type: PasscodeType.app,
                          onUnlocked: () async {
                            Navigator.of(context).pop();
                            await secureStorage.delete(
                              key: getStorageKey(PasscodeType.app),
                            );
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('App Lock disabled')),
                            );
                          },
                        ),
                      )
                  );
                },
              ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  Future<void> _showDiaryLockOptions() async {
    final _diaryLockEnabled = await secureStorage.containsKey(
      key: getStorageKey(PasscodeType.diary),
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.lock_reset),
              title:
              Text(_diaryLockEnabled ? 'Change Passcode' : 'Enable Diary Lock'),
              onTap: () async {
                Navigator.pop(context);

                if (_diaryLockEnabled) {
                  final password = await secureStorage.read(
                    key: getStorageKey(PasscodeType.diary),
                  );
                  print('Diary Lock Password: $password');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LockScreen(
                        type: PasscodeType.diary,
                        onUnlocked: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SetPasscodeScreen(type: PasscodeType.diary),
                              ));
                        },
                      ),
                    ),
                  );
                } else {
                  _navigate(SetPasscodeScreen(type: PasscodeType.diary));
                }
              },
            ),
            if (_diaryLockEnabled)
              ListTile(
                leading: const Icon(Icons.lock_open),
                title: const Text('Disable Diary Lock'),
                onTap: () async {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LockScreen(
                          type: PasscodeType.diary,
                          onUnlocked: () async {
                            Navigator.of(context).pop();
                            await secureStorage.delete(
                              key: getStorageKey(PasscodeType.diary),
                            );
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Diary Lock disabled')),
                            );
                            await DiaryDao().unlockAllDiaryEntries();
                          },
                        ),
                      )
                  );
                },
              ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  void _navigate(Widget anotherPage) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) => anotherPage,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const beginOffset = Offset(1.0, 0.0);
          const endOffset = Offset.zero;
          final offsetTween = Tween(begin: beginOffset, end: endOffset)
              .chain(CurveTween(curve: Curves.easeInOut));

          final fadeTween = Tween<double>(begin: 0.0, end: 1.0);

          return SlideTransition(
            position: animation.drive(offsetTween),
            child: FadeTransition(
              opacity: animation.drive(fadeTween),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('Personalization'),
          _buildSwitchTile(
            title: 'Notifications',
            subtitle: 'Get daily diary reminders',
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
            icon: Icons.notifications_active,
          ),
          _buildActionTile(
            title: 'Themes',
            subtitle: 'Choose colors and style for your diary',
            icon: Icons.palette,
            onTap: () {
              _navigate(ThemeSelector());
            },
          ),
          _buildActionTile(
            title: 'Font Style',
            subtitle: 'Customize how your diary text appears',
            icon: Icons.font_download,
            onTap: () {
              _navigate(FontStyleSelector());
            },
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Privacy & Security'),
          _buildActionTile(
            title: 'App Lock',
            subtitle: 'Secure your diary with a passcode',
            icon: Icons.lock,
            onTap: () {
              _showAppLockOptions();
            },
          ),
          _buildActionTile(
            title: 'Diary Entry Lock',
            subtitle: 'Secure your diary entry page with a passcode',
            icon: Icons.lock,
            onTap: () {
              _showDiaryLockOptions();
            },
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Account & Sign In'),
          _buildActionTile(
            title: 'Sign In / Sign Up',
            subtitle: 'Access your diary from any device',
            icon: Icons.login,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Sign In/Up screen coming soon")),
              );
            },
          ),
          _buildActionTile(
            title: 'Manage Account',
            subtitle: 'Update email or password',
            icon: Icons.manage_accounts,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Manage Account coming soon")),
              );
            },
          ),
          _buildActionTile(
            title: 'Log Out',
            subtitle: 'Sign out of your account',
            icon: Icons.logout,
            onTap: () {
              // Handle logout logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Logged out")),
              );
            },
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Data & Backup'),
          _buildActionTile(
            title: 'Export Entries',
            subtitle: 'Save your diary as a PDF/CSV',
            icon: Icons.upload_file,
            onTap: () {},
          ),
          _buildActionTile(
            title: 'Import Backup',
            subtitle: 'Restore your diary from backup',
            icon: Icons.download,
            onTap: () {},
          ),
          _buildActionTile(
            title: 'Cloud Backup',
            subtitle: 'Sync with Google Drive',
            icon: Icons.cloud_upload,
            onTap: () {},
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Feedback & Info'),
          _buildActionTile(
            title: 'Give Feedback',
            icon: Icons.feedback,
            onTap: () {},
          ),
          _buildActionTile(
            title: 'About This App',
            icon: Icons.info,
            onTap: () {},
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              '© 2025 Diary App',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool value,
    required void Function(bool) onChanged,
    required IconData icon,
    String? subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SwitchListTile(
        secondary: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              )
            : null,
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    String? subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              )
            : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}