import 'package:flutter/material.dart';

import '../models/syllabary.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/ink_card.dart';
import '../practice/practice_settings.dart';
import 'kana_practice_screen.dart';
import 'kana_table_screen.dart';

class KanaMenuScreen extends StatelessWidget {
  const KanaMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              const _TopRow(),
              const _Title(),
              for (final syllabary in Syllabary.values)
                _SyllabaryCard(syllabary: syllabary),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        const BackCircleButton(semanticsLabel: 'Volver a Kana'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.kana,
            border: AppDecorations.inkBorder,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text(
            'PASO 0',
            style: AppText.body(
              11,
              weight: FontWeight.w800,
              letterSpacing: 0.66,
            ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text('Kana', style: AppText.display(40, height: 1)),
        Text(
          'Elegí un silabario y cómo querés practicarlo',
          style: AppText.body(14, height: 1.4, color: AppColors.accent),
        ),
      ],
    );
  }
}

class _SyllabaryCard extends StatelessWidget {
  const _SyllabaryCard({required this.syllabary});

  final Syllabary syllabary;

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final name = syllabary.title.toLowerCase();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: syllabary.title,
      child: InkCard(
        color: syllabary.color,
        radius: AppRadii.kanaMenuCard,
        shadow: true,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned(
              right: syllabary == Syllabary.hiragana ? -10 : -4,
              top: syllabary == Syllabary.hiragana ? -30 : -28,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: Text(
                    syllabary.glyph,
                    style: AppText.decoration(
                      170,
                      color: AppColors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      _GlyphBox(glyph: syllabary.glyph),
                      Expanded(child: _Titles(syllabary: syllabary)),
                    ],
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      syllabary.description,
                      style: AppText.body(13, height: 1.35),
                    ),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.grid_view_rounded,
                            label: 'Tabla',
                            semanticsLabel: 'Ver la tabla de $name',
                            onTap: () => _open(
                              context,
                              KanaTableScreen(syllabary: syllabary),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.visibility_outlined,
                            label: 'Lectura',
                            semanticsLabel: 'Practicar lectura de $name',
                            onTap: () => _open(
                              context,
                              KanaPracticeScreen(
                                syllabary: syllabary,
                                mode: PracticeMode.reading,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.headphones_outlined,
                            label: 'Escucha',
                            semanticsLabel: 'Practicar escucha de $name',
                            onTap: () => _open(
                              context,
                              KanaPracticeScreen(
                                syllabary: syllabary,
                                mode: PracticeMode.listening,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 70),
        decoration: AppDecorations.card(
          color: AppColors.white,
          radius: AppRadii.practiceTile,
          shadows: AppDecorations.hardShadowTiny,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                Icon(icon, size: 22, color: AppColors.ink),
                Text(label, style: AppText.body(13, weight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphBox extends StatelessWidget {
  const _GlyphBox({required this.glyph});

  final String glyph;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: AppDecorations.card(
        color: AppColors.white,
        radius: AppRadii.practiceTile,
      ),
      child: Text(glyph, style: AppText.display(30, height: 1)),
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles({required this.syllabary});

  final Syllabary syllabary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Text(
          syllabary.japaneseName,
          style: AppText.body(12, weight: FontWeight.w800),
        ),
        Text(syllabary.title, style: AppText.display(28, height: 1.05)),
      ],
    );
  }
}
