import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import 'image_constants.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Interactive image uploader widget for recipe forms.
///
/// Allows users to upload and manage images for recipes with:
/// - Multi-image selection from device gallery
/// - Validation for file type, size, dimensions, and total count
/// - Preview of existing and newly selected images
/// - Removal of uploaded images
/// - Integration with Flutter Form validation
///
/// ## Features
/// - Real-time validation with user feedback
/// - Image preview with loading states
/// - Detailed error messages for validation failures
/// - Support for both existing URLs and newly picked files
class ImageUploader extends StatefulWidget {
  final List<String> initialUrls;
  final void Function(List<XFile> picked, List<String> existing) onChanged;
  final bool validate; 
  final String? errorText; 

  const ImageUploader({
    super.key,
    this.initialUrls = const [],
    required this.onChanged,
    this.validate = false,
    this.errorText,
  });

  @override
  State<ImageUploader> createState() => _ImageUploaderState();
}

class _ImageUploaderState extends State<ImageUploader> {
  final picker = ImagePicker();
  final List<XFile> pickedFiles = [];
  late List<String> existingUrls;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    existingUrls = List.from(widget.initialUrls);
  }

  /// Opens image picker and validates selected images.
  ///
  /// Validates each image for type, size, dimensions, and aspect ratio.
  /// Enforces total image count and size limits.
  Future<void> pickImages() async {
    final files = await picker.pickMultiImage(
      maxWidth: 1920, 
      maxHeight: 1080,
      imageQuality: 85, 
    );
    
    if (files.isEmpty) return;

    // Validate each image
    final List<XFile> validFiles = [];
    
    for (final file in files) {
      final validationResult = await _validateImage(file);
      
      if (validationResult.isValid) {
        validFiles.add(file);
      } else {
        _showErrorSnackbar(validationResult.errorMessage!);
      }
    }

    //Check the total number of photos
    final totalCount = existingUrls.length + pickedFiles.length + validFiles.length;
    if (totalCount > ImageConstants.maxImageCount) {
      _showErrorSnackbar("Maximal ${ImageConstants.maxImageCount} Bilder erlaubt");
      return;
    }

    // Check the total size of all photos
    final totalSize = await _calculateTotalSize(validFiles);
    if (totalSize > ImageConstants.maxTotalSize) {
      _showErrorSnackbar("Gesamtgröße überschritten (max. 20MB)");
      return;
    }

    setState(() => pickedFiles.addAll(validFiles));
    widget.onChanged(pickedFiles, existingUrls);
  }

  /// Validates an individual image file against all constraints.
  ///
  /// Checks: file type, size, dimensions, and aspect ratio.
  /// Returns validation result with error message if validation fails.
  ///
  /// [file] The image file to validate
  /// Returns: [ImageValidationResult] with validation status
  Future<ImageValidationResult> _validateImage(XFile file) async {
    // Check file type
    final mimeType = file.mimeType?.toLowerCase();
    final fileName = file.name.toLowerCase();
    
    bool isValidType = false;
    
    // Check by mimeType
    if (mimeType != null) {
      isValidType = ImageConstants.allowedMimeTypes.contains(mimeType);
    }
    
    // If mimeType is not determined, we check by extension
    if (!isValidType) {
      isValidType = ImageConstants.allowedExtensions.any(
        (ext) => fileName.endsWith(ext),
      );
    }
    
    if (!isValidType) {
      return ImageValidationResult.error(
        "Nur JPG, PNG und WebP erlaubt",
      );
    }

    // Checking file size
    final fileSize = await file.length();
    if (fileSize > ImageConstants.maxFileSize) {
      return ImageValidationResult.error(
        "Bild zu groß (max. 5MB)",
      );
    }

    try {
      final bytes = await file.readAsBytes();
      final image = await decodeImageFromList(bytes);
      
      // Minimum photo sizes
      if (image.width < 100 || image.height < 100) {
        return ImageValidationResult.error(
          "Bild zu klein (min. 100x100 Pixel)",
        );
      }
      
      // Max photo sizes
      if (image.width > 5000 || image.height > 5000) {
        return ImageValidationResult.error(
          "Bild zu groß (max. 5000x5000 Pixel)",
        );
      }
      
      // Aspect ratio
      final aspectRatio = image.width / image.height;
      if (aspectRatio < 0.3 || aspectRatio > 3.0) {
        return ImageValidationResult.error(
          "Ungültiges Seitenverhältnis",
        );
      }
    } catch (e) {
      return ImageValidationResult.error(
        "Ungültiges Bildformat",
      );
    }

    return ImageValidationResult.valid();
  }

  /// Calculates total size of new images to be added.
  ///
  /// [newFiles] List of new files to calculate size for
  /// Returns: Total size in bytes
  Future<int> _calculateTotalSize(List<XFile> newFiles) async {
    int totalSize = 0;
    
    // Size of existing picked files
    for (final file in pickedFiles) {
      totalSize += await file.length();
    }
    
    // New file size
    for (final file in newFiles) {
      totalSize += await file.length();
    }
    
    return totalSize;
  }

  /// Shows error message as a snackbar.
  ///
  /// [message] Error message to display
  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Removes a locally selected image file.
  ///
  /// [file] The file to remove from selection
  void removeLocal(XFile file) {
    setState(() => pickedFiles.remove(file));
    widget.onChanged(pickedFiles, existingUrls);
  }

  /// Removes an existing image URL.
  ///
  /// [url] The URL to remove from existing images
  void removeExisting(String url) {
    setState(() => existingUrls.remove(url));
    widget.onChanged(pickedFiles, existingUrls);
  }

  /// Validates images when form is being saved.
  void _validateOnSave() {
   setState(() {
    _validationError = null; 
  });
  }

  /// Listens for changes in the [widget.validate] property from the parent.
  /// 
  /// If the parent form triggers validation, this method calls [_validateOnSave]
  /// to update the internal error state and UI feedback.
  @override
  void didUpdateWidget(covariant ImageUploader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.validate != oldWidget.validate) {
      _validateOnSave();
    }
  }

  bool get _hasError => widget.validate && _validationError != null;

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with icon
         Row(
          children: [
            SvgPicture.network(
              isDarkTheme ?
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/uploadPhotoDark.svg" :
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/pictures-svgrepo-com.svg", 
              width: 24, 
              height: 24,
            ),
            const SizedBox(width: 8),
            const Text(
              "Bilder",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        
        
        // Validation Error Message
        if (_hasError && widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.errorText!,
              style: TextStyle(
                fontSize: 12,
                color:  Theme.of(context).colorScheme.error,
              ),
            ),
          ),
          
        const SizedBox(height: 12),

        // Main uploader container
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDarkTheme ? AppPalette.grey800 : AppPalette.lightSand,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hasError ?  Theme.of(context).colorScheme.error : AppPalette.grey300,
              width: _hasError ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              // Image previews and add button
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  // existing images
                  for (final url in existingUrls)
                    Stack(
                      children: [
                        _ImagePreview(url: url),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: _RemoveButton(onTap: () => removeExisting(url)),
                        ),
                      ],
                    ),

                  // Newly selected images
                  for (final file in pickedFiles)
                    Stack(
                      children: [
                        _ImagePreview(file: file),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: _RemoveButton(onTap: () => removeLocal(file)),
                        ),
                      ],
                    ),

                  // Add button
                  GestureDetector(
                    onTap: () {
                      pickImages(); 
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: isDarkTheme ? AppPalette.grey870 : AppPalette.lightSand,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 32, color: isDarkTheme ? AppPalette.primaryLight : AppPalette.primary),
                          SizedBox(height: 4),
                          Text(
                            "Hinzufügen",
                            style: TextStyle(
                              fontSize: 11,
                              color: isDarkTheme ? AppPalette.primaryLight : AppPalette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Limits Information
              Row(
                children: [
                   Icon(Icons.info_outline, size: 14, color: Theme.of(context).colorScheme.onPrimary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      "Max. ${ImageConstants.maxImageCount} Bilder, je max. 5MB. "
                      "Erlaubt: JPG, PNG, WebP",
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Result of image validation with status and optional error message.
class ImageValidationResult {
  final bool isValid;
  final String? errorMessage;

  ImageValidationResult._({required this.isValid, this.errorMessage});

  factory ImageValidationResult.valid() {
    return ImageValidationResult._(isValid: true);
  }

  factory ImageValidationResult.error(String errorMessage) {
    return ImageValidationResult._(
      isValid: false,
      errorMessage: errorMessage,
    );
  }
}

// Image preview widget
class _ImagePreview extends StatelessWidget {
  final String? url;
  final XFile? file;

  const _ImagePreview({this.url, this.file});

  @override
  Widget build(BuildContext context) {
    Widget img;

    if (file != null) {
      img = FutureBuilder(
        future: file!.readAsBytes(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Container(
              color: AppPalette.grey200,
              child: const Center(child: CircularProgressIndicator()),
            );
          }
          return Image.memory(
            snapshot.data!,
            fit: BoxFit.cover,
          );
        },
      );
    } else if (url != null) {
      img = Image.network(
        url!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppPalette.grey200,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppPalette.grey200,
            child: const Center(
              child: Icon(Icons.broken_image, color: AppPalette.grey300),
            ),
          );
        },
      );
    } else {
      img = const SizedBox.shrink();
    }

    return Container(
      width: 100,
      height: 100,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppPalette.grey200),
      ),
      child: img,
    );
  }
}

// Delete Preview Button
class _RemoveButton extends StatelessWidget {
  final VoidCallback onTap;

  const _RemoveButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppPalette.blackOpacity50,
              blurRadius: 2,
            ),
          ],
        ),
        child: const Icon(
          Icons.close,
          size: 14,
        ),
      ),
    );
  }
}

/// FormField wrapper for [ImageUploader] that integrates with Flutter forms.
///
/// Provides form validation and state management for image uploads
/// within a Form widget.
class ImageUploadFormField extends FormField<List<String>> {
  ImageUploadFormField({
    super.key,
    List<String> initialValue = const [],
    required void Function(List<XFile> picked, List<String> existing) onChanged,
    super.validator,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
  }) : super(
          initialValue: initialValue,
          builder: (FormFieldState<List<String>> field) {
            return ImageUploader(
              initialUrls: field.value ?? [],
              validate: field.hasError,
              errorText: field.errorText,
              onChanged: (picked, existing) {
                field.didChange(existing);
                onChanged(picked, existing);
              },
            );
          },
        );
}
