import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Composants du style « doux » : fonds blancs arrondis et ombres légères.

const softShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8)),
];

/// Étiquette blanche arrondie, comme le titre en haut des écrans.
class PillLabel extends StatelessWidget {
  const PillLabel(this.text, {super.key, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: small ? 12 : 28,
      vertical: small ? 6 : 14,
    ),
    decoration: const BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.all(Radius.circular(40)),
      boxShadow: softShadow,
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: small ? 12 : 16, fontWeight: FontWeight.w500),
    ),
  );
}

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: softShadow,
    ),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        fixedSize: const Size.square(56),
      ),
    ),
  );
}

/// Bouton principal violet. `FilledButton` ne sait pas afficher de dégradé.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(
        colors: [AppColors.primary, AppColors.primaryLight, AppColors.primary],
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onPressed,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Bouton secondaire blanc, à côté d'un [GradientButton].
class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(28)),
      boxShadow: softShadow,
    ),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        minimumSize: const Size.fromHeight(56),
      ),
      // Style sur le texte : `textStyle` remplacerait la police du thème.
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
