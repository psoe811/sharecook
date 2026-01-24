/// Represents different types of devices for responsive design.
///
/// Used throughout the application to adapt UI layouts and behavior
/// based on the current device screen size.
enum DeviceType {
  /// Mobile phones and small screen devices.
  /// Typically screens ≤ 460 logical pixels wide.
  mobile,

  /// Tablet devices and medium-sized screens.
  /// Typically screens between 461 and 1024 logical pixels wide.
  tablet,
  
  /// Desktop computers and large screen devices.
  /// Typically screens > 1024 logical pixels wide.
  desktop,
}
