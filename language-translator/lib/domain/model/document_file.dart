class DocumentFile {
  const DocumentFile({
    required this.name,
    required this.path,
    required this.sizeInBytes,
    required this.extension,
  });

  final String name;
  final String path;
  final int sizeInBytes;
  final String extension;

  String get normalizedExtension => extension.toLowerCase().replaceAll('.', '');

  bool get isPdf => normalizedExtension == 'pdf';
  bool get isDocx => normalizedExtension == 'docx';
  bool get isDoc => normalizedExtension == 'doc';
  bool get isText => normalizedExtension == 'txt';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentFile &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          path == other.path &&
          sizeInBytes == other.sizeInBytes &&
          extension == other.extension;

  @override
  int get hashCode =>
      name.hashCode ^ path.hashCode ^ sizeInBytes.hashCode ^ extension.hashCode;
}
