import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class StatCounterCard extends StatelessWidget {
  final String value;
  final String label;
  final String hindiLabel;
  final bool isHindi;
  final IconData icon;
  final Color iconColor;

  const StatCounterCard({
    super.key,
    required this.value,
    required this.label,
    required this.hindiLabel,
    required this.isHindi,
    required this.icon,
    this.iconColor = AppColors.accentSaffron,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.skyAccent.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: AppColors.royalNavyDark.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Top Navy Accent Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.royalNavyDark, AppColors.skyAccent],
                  ),
                ),
              ),
            ),

            // Top-right subtle glow orb
            Positioned(
              top: -16,
              right: -16,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.skyHighlight.withValues(alpha: 0.12),
                ),
              ),
            ),

            // Card Content (Centered, Flexible, Never Overflowing)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 3D Glass Icon Pedestal
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.white,
                            AppColors.bgPearlLight,
                            Color(0xFFE0F2FE),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: AppColors.glassBorder,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.skyAccent.withValues(alpha: 0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(icon, color: iconColor, size: 20),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Value (e.g. 5000+)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.royalNavyDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 2),

                    // Label (e.g. GLOBAL ALUMNI)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        isHindi ? hindiLabel : label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
