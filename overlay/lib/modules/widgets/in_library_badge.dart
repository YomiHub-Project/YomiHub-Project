import 'package:flutter/material.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// Light veil over a cover whose series is already in the library so the
/// artwork stays recognizable (ported from Mangayomi 0.9.96).
const Color inLibraryVeil = Color(0x52000000);

/// Compact Material badge showing "In library" on covers the user already
/// follows.
class InLibraryBadge extends StatelessWidget {
  const InLibraryBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = l10nLocalizations(context).in_library;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimary,
        ),
      ),
    );
  }
}
