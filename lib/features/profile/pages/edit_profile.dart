import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sharecook/features/my_recipes_page/widgets/image_constans.dart';
import 'package:sharecook/providers/auth_provider.dart';
import 'package:sharecook/shared/constants.dart';
import 'package:sharecook/shared/widgets/app_navigation/mobile_drawer.dart';
import 'package:sharecook/shared/widgets/app_navigation/responsive_nav.dart';
import '../../my_recipes_page/widgets/image_uploader.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Page for editing user information.
class EditUser extends ConsumerStatefulWidget {
  const EditUser({super.key});

  @override
  ConsumerState<EditUser> createState() => _EditUserState();
}

class _EditUserState extends ConsumerState<EditUser> {
  late TextEditingController _usernameController;

  final _formKey = GlobalKey<FormState>();

  final ImagePicker picker = ImagePicker();
  XFile? image;
  bool _pictureEdited = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _usernameController.text = ref.read(authProvider).value!.username!;
  }

  @override
  void dispose() {
    super.dispose();
    _usernameController.dispose();
  }

  Future<void> _pickImage() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920, 
      maxHeight: 1080,
      imageQuality: 85, 
    );
    
    if (file == null) return;
    
    final validationResult = await _validateImage(file);
    
    if (validationResult.isValid) {
      setState(() {
        image = file;
      });
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validationResult.errorMessage!),
        ),
      );
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme 
        ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
        : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );
    

    final user = ref.watch(authProvider.select((u) => u.value));
    final auth = ref.watch(authProvider);

    // For desktop version
    if (nav.isDesktop) {
      return Scaffold(        
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 100 : 20,
                        vertical: isDesktop ? 32 : 16,
                      ),
                      child: Column(
                        children: [
                            SizedBox(height: 30),
                            EditableAvatar(
                              size: 200,
                              avatar: _buildAvatar(_getUploadedAvatar() ?? user?.profilePicture, 200),
                              onEdit: () {
                                _pickImage();
                              },
                            ),
                            SizedBox(height: 30),
                            SizedBox(
                              width: 400,
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _usernameController,
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(),
                                        labelText: 'Nutzernamen bearbeiten',
                                        hintText: 'Geben Sie einen neuen Nutzernamen ein',
                                        hintStyle: TextStyle(color: Colors.grey),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Bitte gib einen Nutzernamen ein';
                                        }
                                        return null;
                                      },
                                      onFieldSubmitted: (_) async {
                                        if (_formKey.currentState!.validate()) {
                                          if (_usernameController.text != user?.username) {
                                            await ref.read(authProvider.notifier).setUsername(_usernameController.text);
                                          }
                                          if (_pictureEdited) {
                                            await ref.read(authProvider.notifier).setProfilePicture(File(image!.path), image!.name);
                                          }
                                        }
                                        if (!context.mounted) return;
                                        Navigator.of(context).maybePop();
                                      },
                                    ),
                                    SizedBox(height: 30),
                                    auth.when(
                                      data: (_) => Row(
                                        children: [
                                          FilledButton(
                                            onPressed: () async {
                                              if (_formKey.currentState!.validate()) {
                                                if (_usernameController.text != user?.username) {
                                                  await ref.read(authProvider.notifier).setUsername(_usernameController.text);
                                                }
                                                if (_pictureEdited) {
                                                  await ref.read(authProvider.notifier).setProfilePicture(File(image!.path), image!.name);
                                                }
                                              }
                                              if (!context.mounted) return;
                                              Navigator.of(context).maybePop();
                                            },
                                            child: const Text('Änderungen speichern'),
                                          ),
                                          SizedBox(width: 15),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).maybePop();
                                            },
                                            child: const Text("Abbrechen"),
                                          ),
                                        ],
                                      ),
                                      loading: () => const CircularProgressIndicator(),
                                      error: (err, stack) => Center(child: Text('Error: $err')),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ]
                      )
                    ),
                    SizedBox(height: 60),
                    const ResponsiveFooter(),
                  ]
                )
              )
            )
          ],
        ),
      );
    }

    // For mobile/tablet version
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 100 : 20,
                vertical: isDesktop ? 32 : 16,
              ),
              child: Column(
                children: [
                  SizedBox(height: 20),
                  Center(
                    child:  EditableAvatar(
                      size: 150,
                      avatar: _buildAvatar(_getUploadedAvatar() ?? user?.profilePicture, 150),
                      onEdit: () {
                        _pickImage();
                      },
                    ),
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: 400,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Nutzernamen bearbeiten',
                              hintText: 'Geben sie einen neuen Nutzernamen ein',
                              hintStyle: TextStyle(color: Colors.grey),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Bitte gib einen Nutzernamen ein';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) async {
                              if (_formKey.currentState!.validate()) {
                                if (_usernameController.text != user?.username) {
                                  await ref.read(authProvider.notifier).setUsername(_usernameController.text);
                                }
                                if (_pictureEdited) {
                                  await ref.read(authProvider.notifier).setProfilePicture(File(image!.path), image!.name);
                                }
                              }
                              if (!context.mounted) return;
                              Navigator.of(context).maybePop();
                            },
                          ),
                          SizedBox(height: 20),
                          auth.when(
                            data: (_) => Row(
                              children: [
                                FilledButton(
                                  onPressed: () async {
                                    if (_formKey.currentState!.validate()) {
                                      if (_usernameController.text != user?.username) {
                                        await ref.read(authProvider.notifier).setUsername(_usernameController.text);
                                      }
                                      if (_pictureEdited) {
                                        await ref.read(authProvider.notifier).setProfilePicture(File(image!.path), image!.name);
                                      }
                                    }
                                    if (!context.mounted) return;
                                    Navigator.of(context).maybePop();
                                  },
                                  child: const Text('Änderungen speichern'),
                                ),
                                SizedBox(width: 10),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).maybePop();
                                  },
                                  child: const Text("Abbrechen"),
                                ),
                              ],
                            ),
                            loading: () => const CircularProgressIndicator(),
                            error: (err, stack) => Center(child: Text('Error: $err')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 200),
            const ResponsiveFooter(),    
          ]
        )
      )
    );
    
  }

  Widget _buildAvatar(Widget? avatar, double size) {
    if (avatar == null) {
      return Text('Avatar Error');
    }
    if (avatar is Icon) {
      return ClipOval(
        child: Container(
          width: size,
          height: size,
          color: Colors.black26,
          child: Icon(
            avatar.icon,
            size: size*0.8
          ),
        ),
      );
    } else {
      return ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: avatar
        ),
      );
    }
  }

  Widget? _getUploadedAvatar() {
  if (image == null) return null;
  _pictureEdited = true;Navigator.of(context).maybePop();

  return Image.file(
    File(image!.path),
    fit: BoxFit.cover,
  );
}
}

class EditableAvatar extends ConsumerStatefulWidget {
  final Widget avatar;
  final double size;
  final VoidCallback? onEdit;

  const EditableAvatar({
    super.key,
    required this.avatar,
    this.size = 100,
    this.onEdit,
  });

  @override
  ConsumerState<EditableAvatar> createState() => _EditableAvatarState();
}

class _EditableAvatarState extends ConsumerState<EditableAvatar> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onEdit,
        child: Stack(
          alignment: Alignment.center,
          children: [
            widget.avatar,

            AnimatedOpacity(
              opacity: _hovered ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: ClipOval(
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  color: Colors.black45,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.edit,
                    color: primaryOrange,
                    size: widget.size*0.3
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}