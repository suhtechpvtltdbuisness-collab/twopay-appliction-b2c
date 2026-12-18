import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

/// Gradient page header with rounded bottom corners.
class AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? child;
  final double bottomPadding;

  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.child,
    this.bottomPadding = 28,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canPop = Navigator.canPop(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.navy, AppColors.darkPrimary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Stack(
          children: [
            const Positioned(top: -50, right: -40, child: _Bubble(170)),
            const Positioned(bottom: -60, left: -30, child: _Bubble(130)),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 16,
                20,
                bottomPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (canPop) ...[
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.white,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(height: 14),
                  ],
                  Text(
                    title,
                    style: text.titleLarge?.copyWith(color: AppColors.white),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ?child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  const _Bubble(this.size);

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0x12FFFFFF),
    ),
  );
}
