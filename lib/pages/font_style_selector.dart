import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../fonts/font_provider.dart';

class FontStyleSelector extends StatelessWidget {
  const FontStyleSelector({super.key});

  final List<String> fonts = const [
    'Roboto',
    'Lobster',
    'Pacifico',
    'Indie Flower',
    'Dancing Script',
    'Bebas Neue',
    'Shadows Into Light',
    'Orbitron',
    'Source Code Pro',
    'Amatic SC',
    'Great Vibes',
    'Nunito',
    'Playfair Display',
    'Quicksand',
    'Raleway',
    'Satisfy'
  ];

  @override
  Widget build(BuildContext context) {
    final fontProvider = Provider.of<FontProvider>(context);
    final selectedFont = fontProvider.selectedFont;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Choose a Font"),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.9),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Text(
                "Select a font style that fits your diary's mood.",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: fonts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final font = fonts[index];
                  final isSelected = font == selectedFont;

                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 400 + (index * 50)),
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary.withOpacity(0.1)
                                : theme.cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.dividerColor.withOpacity(0.3),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            leading: Icon(
                              isSelected
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.disabledColor,
                            ),
                            title: Text(
                              'Every page is a new beginning.',
                              style: TextStyle(
                                fontFamily: font,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Text(
                              font,
                              style: TextStyle(
                                fontFamily: font,
                                fontSize: 14,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withOpacity(0.7),
                              ),
                            ),
                            onTap: () async {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                barrierColor: Colors.black.withOpacity(0.3), // subtle overlay
                                builder: (_) => Center(
                                  child: AnimatedOpacity(
                                    opacity: 1,
                                    duration: const Duration(milliseconds: 300),
                                    child: Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.surface,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          )
                                        ],
                                      ),
                                      child: const CircularProgressIndicator(),
                                    ),
                                  ),
                                ),
                              );

                              fontProvider.setFont(font);
                              await Future.delayed(const Duration(milliseconds: 1500));

                              Navigator.of(context).pop();

                              await Future.delayed(const Duration(milliseconds: 150));

                              Navigator.pop(context);
                            },

                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}