
class ImageConstants {
  static const List<String> allowedMimeTypes = [
    'image/jpeg',
    'image/jpg', 
    'image/png',
    'image/webp',
  ];
  
  static const List<String> allowedExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  ];
  
  static const int maxFileSize = 5 * 1024 * 1024; // 5MB
  static const int maxTotalSize = 20 * 1024 * 1024; // 20MB 
  static const int maxImageCount = 10; // maximum images
}