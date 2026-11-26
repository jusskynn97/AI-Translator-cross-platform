enum CameraPermissionResult {
  /// Permission has been granted by the user.
  granted,

  /// Permission was denied by the user, but can be requested again.
  denied,

  /// Permission was permanently denied (requires opening app settings).
  permanentlyDenied,
}
