// ignore_for_file: unused_field

/// Provides grouped asset references used by the application.
class AssetConstant {
  const AssetConstant._();

  /// Icon asset group (`asset/icon`).
  static const icon = _AssetIcon._();

  /// Image asset group (`asset/image`).
  static const image = _AssetImage._();
}

class _AssetIcon {
  const _AssetIcon._();

  static const _basePath = 'asset/icon';

  // TODO: Add asset icon
}

class _AssetImage {
  const _AssetImage._();

  static const _basePath = 'asset/image';

  // TODO: Add asset image
}
