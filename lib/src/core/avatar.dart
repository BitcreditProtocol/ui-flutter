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

  AvatarSize get _size => switch (size) {
    // ignore: deprecated_member_use_from_same_package
    AvatarSize.xs => AvatarSize.chip,
    // ignore: deprecated_member_use_from_same_package
    AvatarSize.md => AvatarSize.nav,
    // ignore: deprecated_member_use_from_same_package
    AvatarSize.xl => AvatarSize.lg,
    final s => s,
  };

  double get _dimension => switch (_size) {
    AvatarSize.chip => 24,
    AvatarSize.sm => 32,
    AvatarSize.nav => 44,
    _ => 48,
  };

  double get _fontSize => switch (_size) {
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
    final foreground = gradient != null || dark ? colors.white : colors.text300;

    final placeholder = avatarInitials(name).isEmpty ? placeholderIcon : null;

    final Widget fallback = kind == AvatarKind.anon || placeholder != null
        ? Icon(
            placeholder ?? Icons.person,
            color: foreground,
            size: _fontSize * 1.2,
          )
        : Text(
            avatarInitials(name),
            style: TextStyle(
              fontSize: _fontSize,
              fontWeight: FontWeight.w600,
              color: foreground,
              height: 1,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          );

    return Container(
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
