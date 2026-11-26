enum CameraPermissionStatus {
  initial,
  requesting,
  granted,
  denied,
  permanentlyDenied;

  bool get isGranted => this == .granted;
  bool get isDenied => this == .denied;
  bool get isPermanentlyDenied => this == .permanentlyDenied;
  bool get isRequesting => this == .requesting;
}
