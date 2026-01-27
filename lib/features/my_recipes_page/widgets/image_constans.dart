/// Constants for image upload validation and configuration.
///
/// Defines limits and requirements for recipe images uploaded by users.
/// These constants ensure consistent validation across the application
/// and prevent upload of unsupported or excessively large files.
class ImageConstants {
  /// Allowed MIME types for image uploads.
  ///
  /// Used to validate file content types during upload.
  /// Supported formats: JPEG, PNG, WebP
  static const List<String> allowedMimeTypes = [
    'image/jpeg',
    'image/jpg', 
    'image/png',
    'image/webp',
  ];
  
  /// Allowed file extensions for image uploads.
  ///
  /// Used for client-side validation before upload.
  /// Supported extensions: .jpg, .jpeg, .png, .webp
  static const List<String> allowedExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  ];
   /// Maximum size for a single image file (5 MB).
  ///
  /// Prevents upload of excessively large individual files
  /// that could impact performance or storage.
  static const int maxFileSize = 5 * 1024 * 1024; // 5MB

  /// Maximum total size for all images in a recipe (20 MB).
  ///
  /// Limits the combined size of all images uploaded for a single recipe
  /// to ensure reasonable storage usage.
  static const int maxTotalSize = 20 * 1024 * 1024; // 20MB 

  /// Maximum number of images allowed per recipe (10 images).
  ///
  /// Prevents users from uploading an excessive number of images
  /// for a single recipe.
  static const int maxImageCount = 10; // maximum images
}