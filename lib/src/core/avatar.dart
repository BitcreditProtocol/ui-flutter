import 'package:bitcr_ui/src/core/anonymous_user_icon.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

enum AvatarSize {
  @Deprecated('Use AvatarSize.chip (24).')
  xs,
  sm,
  @Deprecated('Use AvatarSize.nav (44).')
  md,
  lg,
  @Deprecated('Use AvatarSize.lg (48).')
  xl,
  chip,
  nav;

  static const List<AvatarSize> design = [chip, sm, nav, lg];
}

enum AvatarKind { personal, company, anon }

final _alphanumeric = RegExp(r'[\p{L}\p{N}]', unicode: true);

String avatarInitials(String name) {
  return name
      .split(RegExp(r'\s+'))
      .map((word) => _alphanumeric.firstMatch(word)?.group(0))
      .whereType<String>()
      .take(2)
      .join()
      .toUpperCase();
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.image,
    this.size = AvatarSize.sm,
    this.kind = AvatarKind.personal,
    this.dark = false,
    this.backgroundColor,
    this.borderColor,
    this.gradient,
    this.placeholderIcon,
    this.hasNotification = false,
    this.enlargeOnTap = false,
    this.enlargeSemanticLabel,
    this.closeEnlargedSemanticLabel,
    this.initials,
    this.dimension,
    this.fontSize,
    this.iconSize,
    this.foregroundColor,
  });

  final String name;
  final String? imageUrl;
  final ImageProvider? image;
  final AvatarSize size;
  final AvatarKind kind;
  final bool dark;
  final Color? backgroundColor;
  final Color? borderColor;
  final Gradient? gradient;
  final IconData? placeholderIcon;

  /// Shows an error-coloured dot at the top right, for an identity with
  /// something to review.
  final bool hasNotification;

  /// Opens the picture full size in a dialog on tap; only when there is one.
  final bool enlargeOnTap;
  final String? enlargeSemanticLabel;
  final String? closeEnlargedSemanticLabel;

  /// Overrides for an app with its own initials rule or size scale; each one
  /// falls back to the [size] and [avatarInitials] default.
  final String? initials;
  final double? dimension;
  final double? fontSize;
  final double? iconSize;
  final Color? foregroundColor;

  AvatarSize get _size => switch (size) {
    // ignore: deprecated_member_use_from_same_package
    AvatarSize.xs => AvatarSize.chip,
    // ignore: deprecated_member_use_from_same_package
    AvatarSize.md => AvatarSize.nav,
    // ignore: deprecated_member_use_from_same_package
    AvatarSize.xl => AvatarSize.lg,
    final s => s,
  };

  double get _dimension => dimension ?? _sizeDimension;

  double get _sizeDimension => switch (_size) {
    AvatarSize.chip => 24,
    AvatarSize.sm => 32,
    AvatarSize.nav => 44,
    _ => 48,
  };

  double get _fontSize => fontSize ?? _sizeFontSize;

  double get _sizeFontSize => switch (_size) {
    AvatarSize.chip => 10,
    AvatarSize.sm => 12,
    AvatarSize.nav => 14,
    _ => 16,
  };

  BorderRadius get _borderRadius => switch (kind) {
    AvatarKind.personal || AvatarKind.anon => BorderRadius.circular(_dimension),
    AvatarKind.company => BorderRadius.circular(_dimension < 44 ? 6 : 8),
  };

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final dim = _dimension;
    final url = imageUrl;
    final provider =
        image ?? (url != null && url.isNotEmpty ? NetworkImage(url) : null);

    final resolvedBackground =
        backgroundColor ?? (dark ? colors.black : colors.elevation50);
    final resolvedBorder = gradient != null
        ? null
        : Border.all(color: borderColor ?? colors.divider75);
    final foreground =
        foregroundColor ??
        (gradient != null || dark ? colors.white : colors.text300);

    final letters = initials ?? avatarInitials(name);
    final placeholder = letters.isEmpty ? placeholderIcon : null;
    final glyphSize = iconSize ?? _fontSize * 1.2;

    final Widget fallback = placeholder != null
        ? Icon(placeholder, color: foreground, size: glyphSize)
        : kind == AvatarKind.anon
        ? AnonymousUserIcon(size: glyphSize, color: foreground)
        : Text(
            letters,
            style: TextStyle(
              fontSize: _fontSize,
              fontWeight: FontWeight.w600,
              color: foreground,
              height: 1,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          );

    final Widget avatar = Container(
      width: dim,
      height: dim,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: gradient == null ? resolvedBackground : null,
        gradient: gradient,
        border: resolvedBorder,
        borderRadius: _borderRadius,
      ),
      child: provider == null
          ? fallback
          : Stack(
              alignment: Alignment.center,
              children: [
                fallback,
                _AvatarImage(image: provider, dimension: dim),
              ],
            ),
    );

    final Widget badged = hasNotification
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                top: kind == AvatarKind.company ? -2 : 2,
                right: -2,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.signalError,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.elevation50, width: 2),
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (!enlargeOnTap || provider == null) return badged;

    return Semantics(
      button: true,
      label: enlargeSemanticLabel,
      child: GestureDetector(
        onTap: () => _showEnlarged(context, provider),
        child: badged,
      ),
    );
  }

  void _showEnlarged(BuildContext context, ImageProvider picture) {
    showDialog<void>(
      context: context,
      builder: (context) => Semantics(
        button: true,
        label: closeEnlargedSemanticLabel,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image(
                  image: picture,
                  fit: BoxFit.contain,
                  semanticLabel: name,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarImage extends StatelessWidget {
  const _AvatarImage({required this.image, required this.dimension});

  final ImageProvider image;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final decodeSize = (dimension * MediaQuery.devicePixelRatioOf(context))
        .round();

    return Image(
      image: ResizeImage(
        image,
        width: decodeSize,
        height: decodeSize,
        policy: ResizeImagePolicy.fit,
      ),
      width: dimension,
      height: dimension,
      fit: BoxFit.cover,
      errorBuilder: (_, e, s) => const SizedBox.shrink(),
    );
  }
}
