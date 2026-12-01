import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/media_url_helper.dart';

/// Website-matching circular 3D Water-Glass portrait avatar with inside-photo
/// editorial `ALUMNI` / `STUDENT` watermark ribbon and top-right golden Star badge.
class FramedMemberAvatar extends StatefulWidget {
  final String? imageUrl;
  final String name;
  final String? subtitle;
  final double size;
  final bool isStudent;
  final bool showStarBadge;
  final bool isHindi;
  final bool enableFullView;

  const FramedMemberAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.subtitle,
    this.size = 56,
    this.isStudent = false,
    this.showStarBadge = true,
    this.isHindi = false,
    this.enableFullView = true,
  });

  @override
  State<FramedMemberAvatar> createState() => _FramedMemberAvatarState();
}

class _FramedMemberAvatarState extends State<FramedMemberAvatar> {
  bool _loadFailed = false;

  @override
  void didUpdateWidget(covariant FramedMemberAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _loadFailed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullProvider = _loadFailed ? null : buildImageProvider(widget.imageUrl);
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cachePx = (widget.size * dpr).round().clamp(160, 420);
    final thumbProvider =
        buildSizedImageProvider(fullProvider, cacheWidth: cachePx);
    final initial = widget.name.trim().isNotEmpty
        ? widget.name.trim()[0].toUpperCase()
        : (widget.isStudent ? 'S' : 'A');
    final framePadding = widget.size >= 90 ? 4.0 : (widget.size >= 64 ? 3.5 : 3.0);
    final labelText = widget.isStudent
        ? (widget.isHindi ? 'छात्र' : 'STUDENT')
        : (widget.isHindi ? 'पूर्व छात्र' : 'ALUMNI');
    final accentBarColor = widget.isStudent
        ? const Color(0xFF7DD3FC)
        : const Color(0xFFFCD34D);
    final labelColor = widget.isStudent
        ? const Color(0xFFF0F9FF)
        : const Color(0xFFFFFBEB);
    final badgeDiameter = widget.size >= 90 ? 27.0 : (widget.size >= 64 ? 22.0 : 20.0);
    final labelFontSize = widget.size >= 90 ? 9.5 : (widget.size >= 64 ? 7.8 : 7.0);
    final starIconSize = widget.size >= 90 ? 16.0 : (widget.size >= 64 ? 13.5 : 12.5);
    final outerRadius = (widget.size / 2) + framePadding;
    // Anchor star badge directly along the 45-degree upper-right rim of the circular frame
    final badgeOffset =
        (outerRadius - ((outerRadius - 0.5) / math.sqrt2)) - (badgeDiameter / 2);

    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        // Circular Water-Glass outer 3D frame matching previous round silhouette
        Container(
          padding: EdgeInsets.all(framePadding),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white,
                Color(0xFFF0F9FF),
                Color(0xFFE0F2FE),
              ],
            ),
            border: Border.all(
              color: const Color(0xFFBAE6FD),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.16),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (thumbProvider != null)
                    Image(
                      image: thumbProvider,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, __, ___) {
                        if (!_loadFailed && mounted) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) setState(() => _loadFailed = true);
                          });
                        }
                        return _FallbackInitialBox(
                          initial: initial,
                          fontSize: widget.size * 0.36,
                        );
                      },
                    )
                  else
                    _FallbackInitialBox(
                      initial: initial,
                      fontSize: widget.size * 0.36,
                    ),

                  // Bottom dark gradient scrim for crisp role label readability
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: widget.size * 0.44,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            const Color(0xFF001529).withValues(alpha: 0.92),
                            const Color(0xFF001529).withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Inside-Image Editorial Role Watermark fitted cleanly inside circular lower chord
                  Positioned(
                    left: widget.size * 0.185,
                    right: widget.size * 0.185,
                    bottom: widget.size * 0.115,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 3.5,
                              height: 1.2,
                              decoration: BoxDecoration(
                                color: accentBarColor.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              labelText,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: labelFontSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.65,
                                height: 1.0,
                                color: labelColor,
                                fontFamily: 'serif',
                                shadows: const [
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 2),
                            Container(
                              width: 3.5,
                              height: 1.2,
                              decoration: BoxDecoration(
                                color: accentBarColor.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Top-Right Rim Star / Sparkle Mentor & Alumni Emblem
        if (widget.showStarBadge)
          Positioned(
            top: badgeOffset,
            right: badgeOffset,
            child: Container(
              width: badgeDiameter,
              height: badgeDiameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFBBF24), // Amber-400
                    AppColors.accentSaffron, // #FC4A00
                  ],
                ),
                border: Border.all(color: Colors.white, width: 1.6),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentSaffron.withValues(alpha: 0.45),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.star_rounded,
                size: starIconSize,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );

    if (widget.enableFullView && fullProvider != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showFullProfilePhoto(
          context,
          imageProvider: fullProvider,
          name: widget.name,
          subtitle: widget.subtitle,
          roleLabel: labelText,
          isStudent: widget.isStudent,
          isHindi: widget.isHindi,
        ),
        child: avatar,
      );
    }
    return avatar;
  }
}

class _FallbackInitialBox extends StatelessWidget {
  final String initial;
  final double fontSize;

  const _FallbackInitialBox({
    required this.initial,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0EA5E9),
            Color(0xFF0284C7),
            Color(0xFF003366),
          ],
        ),
      ),
      alignment: const Alignment(0, -0.22),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          fontFamily: 'serif',
        ),
      ),
    );
  }
}

/// Reusable circular avatar supporting HTTP(S) URLs, `data:image/...;base64,...`
/// images, relative backend paths, and clean initial-letter fallback on failure.
class SmartAvatar extends StatefulWidget {
  final String? imageUrl;
  final String name;
  final String? subtitle;
  final double radius;
  final Color backgroundColor;
  final Color textColor;
  final double? fontSize;
  final bool enableFullView;

  const SmartAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.subtitle,
    required this.radius,
    required this.backgroundColor,
    required this.textColor,
    this.fontSize,
    this.enableFullView = true,
  });

  @override
  State<SmartAvatar> createState() => _SmartAvatarState();
}

class _SmartAvatarState extends State<SmartAvatar> {
  bool _loadFailed = false;

  @override
  void didUpdateWidget(covariant SmartAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _loadFailed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullProvider = _loadFailed ? null : buildImageProvider(widget.imageUrl);
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cachePx = (widget.radius * 2 * dpr).round().clamp(160, 420);
    final thumbProvider =
        buildSizedImageProvider(fullProvider, cacheWidth: cachePx);
    final initial = widget.name.trim().isNotEmpty
        ? widget.name.trim()[0].toUpperCase()
        : 'A';

    final avatar = CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.backgroundColor,
      backgroundImage: thumbProvider,
      onBackgroundImageError: thumbProvider != null
          ? (_, __) {
              if (mounted) {
                setState(() => _loadFailed = true);
              }
            }
          : null,
      child: thumbProvider == null
          ? Text(
              initial,
              style: TextStyle(
                fontSize: widget.fontSize ?? (widget.radius * 0.68),
                fontWeight: FontWeight.w900,
                color: widget.textColor,
              ),
            )
          : null,
    );

    if (widget.enableFullView && fullProvider != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showFullProfilePhoto(
          context,
          imageProvider: fullProvider,
          name: widget.name,
          subtitle: widget.subtitle,
        ),
        child: avatar,
      );
    }
    return avatar;
  }
}

/// Opens a LinkedIn-style circular blurred dark overlay photo viewer over any screen/sheet.
Future<void> showFullProfilePhoto(
  BuildContext context, {
  required ImageProvider imageProvider,
  required String name,
  String? subtitle,
  String? roleLabel,
  bool isStudent = false,
  bool isHindi = false,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => _FullProfilePhotoViewer(
        imageProvider: imageProvider,
        name: name,
        subtitle: subtitle,
        roleLabel: roleLabel,
        isStudent: isStudent,
        isHindi: isHindi,
      ),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class _FullProfilePhotoViewer extends StatefulWidget {
  final ImageProvider imageProvider;
  final String name;
  final String? subtitle;
  final String? roleLabel;
  final bool isStudent;
  final bool isHindi;

  const _FullProfilePhotoViewer({
    required this.imageProvider,
    required this.name,
    this.subtitle,
    this.roleLabel,
    this.isStudent = false,
    this.isHindi = false,
  });

  @override
  State<_FullProfilePhotoViewer> createState() =>
      _FullProfilePhotoViewerState();
}

class _FullProfilePhotoViewerState extends State<_FullProfilePhotoViewer> {
  final TransformationController _zoomController = TransformationController();

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final currentScale = _zoomController.value.getMaxScaleOnAxis();
    if (currentScale > 1.2) {
      _zoomController.value = Matrix4.identity();
    } else {
      // Double-tap zooms cleanly around the center of the circular portrait
      _zoomController.value = Matrix4.diagonal3Values(2.1, 2.1, 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final circleSize =
        math.min(media.width * 0.78, media.height * 0.44).clamp(210.0, 320.0);
    final hasRole =
        widget.roleLabel != null && widget.roleLabel!.trim().isNotEmpty;
    final badgeLabel = hasRole
        ? widget.roleLabel!.trim()
        : (widget.isHindi ? 'प्रोफ़ाइल फ़ोटो' : 'Profile Photo');
    final badgeAccent = widget.isStudent
        ? const Color(0xFF7DD3FC)
        : const Color(0xFFFBBF24);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Blurred dark backdrop — tap anywhere outside the circular photo to close (LinkedIn-style)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: const Color(0xE80A0F1E),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar: Role Pill + Close (X)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              !hasRole
                                  ? Icons.person_rounded
                                  : (widget.isStudent
                                      ? Icons.school_rounded
                                      : Icons.star_rounded),
                              size: 14,
                              color: badgeAccent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              badgeLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          tooltip: widget.isHindi ? 'बंद करें' : 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Centered LinkedIn Circular Profile Portrait + Member Headline
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            // Keep taps on the circle from dismissing; double-tap toggles zoom
                            onTap: () {},
                            onDoubleTap: _toggleZoom,
                            child: Container(
                              width: circleSize + 8,
                              height: circleSize + 8,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  width: 2.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    blurRadius: 28,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: InteractiveViewer(
                                  transformationController: _zoomController,
                                  minScale: 1.0,
                                  maxScale: 4.0,
                                  child: Image(
                                    image: widget.imageProvider,
                                    width: circleSize,
                                    height: circleSize,
                                    fit: BoxFit.cover,
                                    filterQuality: FilterQuality.high,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: circleSize,
                                      height: circleSize,
                                      color: const Color(0xFF1E293B),
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                        size: 56,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (widget.name.trim().isNotEmpty)
                            Text(
                              widget.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'serif',
                              ),
                            ),
                          if (widget.subtitle != null &&
                              widget.subtitle!.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.subtitle!,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            widget.isHindi
                                ? 'ज़ूम करने के लिए पिंच या डबल-टैप करें • बंद करने के लिए बाहर टैप करें'
                                : 'Pinch or double-tap to zoom • Tap outside to close',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.50),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
