enum CameraPreviewStatus {
  uninitialized,
  ready,
  paused;

  bool get isUninitialized => this == .uninitialized;
  bool get isReady => this == .ready;
  bool get isPaused => this == .paused;
}
