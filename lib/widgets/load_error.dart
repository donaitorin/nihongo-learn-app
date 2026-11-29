import 'package:flutter/material.dart';

import '../theme/app_text.dart';

/// Shown when a JSON asset fails to load or validate. Reaching it means the
/// bundled content is broken, so the copy is deliberately minimal.
// TODO(copy): confirm the wording of this message.
class LoadError extends StatelessWidget {
  const LoadError({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        'No se pudo cargar el contenido.',
        textAlign: TextAlign.center,
        style: AppText.body(14),
      ),
    ),
  );
}
