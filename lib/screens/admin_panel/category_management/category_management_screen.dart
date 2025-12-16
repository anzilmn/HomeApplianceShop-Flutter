// screens/admin_panel/category_management/category_management_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// VRO FIX: Added necessary imports for image picking and file handling
import 'dart:io';
import 'package:image_picker/image_picker.dart';
// VRO FIX: End of Imports
import '../../../models/category.dart';
import '../../../services/product_service.dart';
import '../../../utils/constants.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState
    extends State<CategoryManagementScreen> {
  final TextEditingController _categoryNameController =
      TextEditingController();
  
  // VRO FIX: The text controller is no longer needed but kept for cleanup
  final TextEditingController _iconPathController =
      TextEditingController();
  
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  // VRO FIX: New state variable to hold the picked image file
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _categoryNameController.dispose();
    _iconPathController.dispose();
    super.dispose();
  }
  
  // --- VRO FIX: Image Picker Method ---
  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
      });
    }
    // Close the dialog after picking
    if (mounted) Navigator.of(context).pop();
  }

  // --- VRO FIX: Show Source Dialog ---
  void _showImageSourceActionSheet(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library, color: colorScheme.primary),
                title: const Text('Photo Library'),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: colorScheme.primary),
                title: const Text('Camera'),
                onTap: () => _pickImage(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Add Category Handler (VRO FIX: Updated to use _imageFile) ---
  Future<void> _addCategory() async {
    if (!_formKey.currentState!.validate()) return;

    final colorScheme = Theme.of(context).colorScheme;

    setState(() {
      _isLoading = true;
    });

    final productService =
        Provider.of<ProductService>(context, listen: false);

    final newCategory = Category(
      name: _categoryNameController.text.trim(),
      // VRO FIX: Use the picked image path, or null if no image was picked
      iconPath: _imageFile?.path,
    );

    try {
      await productService.addCategory(newCategory);

      // Clear fields and image state
      _categoryNameController.clear();
      _iconPathController.clear();
      setState(() {
        _imageFile = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Category "${newCategory.name}" added successfully!'),
          backgroundColor: colorScheme.secondary,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding category: $e'),
          backgroundColor: colorScheme.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Theme setup
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    // VRO FIX: Conditional App Bar Colors
    final Color appBarBackgroundColor = isDarkMode
        ? colorScheme.surface
        : Colors.lightBlue.shade700;

    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface
        : Colors.white;

    final productService = context.watch<ProductService>();
    final categories = productService.categories;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Category Management'),
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        titleTextStyle: TextStyle(
          color: appBarForegroundColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: Column(
        children: [
          // Add Category Form
          _buildAddCategoryForm(),

          Divider(
            height: 20,
            thickness: 1,
            color:
                colorScheme.onBackground.withOpacity(0.1),
          ),

          // Category List
          _buildCategoryList(categories),
        ],
      ),
    );
  }
  
  // --- VRO FIX: Image Picker Area Widget (Copied and adapted) ---
  Widget _buildImagePickerArea() {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Icon Image (Optional):',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 100, // Smaller container size
          width: 100,
          decoration: BoxDecoration(
            border: Border.all(
              color: colorScheme.primary.withOpacity(0.5),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(kBorderRadius),
            color: colorScheme.surface,
          ),
          child: _imageFile != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                  child: Image.file(
                    // Use the Dart:io File class to display the local path
                    File(_imageFile!.path),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(Icons.broken_image, color: colorScheme.error),
                      ),
                  ),
                )
              : Center(
                  child: Icon(
                    Icons.category_outlined,
                    size: 40,
                    color: colorScheme.primary.withOpacity(0.6),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => _showImageSourceActionSheet(context),
          icon: Icon(Icons.photo_camera, color: colorScheme.onSecondary),
          label: Text(
            _imageFile == null ? 'Select Icon Image' : 'Change Icon Image',
            style: TextStyle(color: colorScheme.onSecondary),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.secondary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadius),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildAddCategoryForm() {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.all(kPadding),
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(kBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add New Category',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(
                      color: colorScheme.primary,
                    ),
              ),
              const SizedBox(height: kPadding),

              // Category Name
              TextFormField(
                controller: _categoryNameController,
                decoration: _inputDecoration(
                  'Category Name',
                  Icons.label,
                ),
                style: TextStyle(
                  color: colorScheme.onSurface,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Category name is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: kPadding),

              // VRO FIX: Replaced old Icon Path TextFormField with Image Picker
              _buildImagePickerArea(),
              const SizedBox(height: kPadding),
              // VRO FIX: The old TextFormField for _iconPathController is removed here.
              
              // Save Button
              ElevatedButton.icon(
                onPressed:
                    _isLoading ? null : _addCategory,
                icon: _isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child:
                            CircularProgressIndicator(
                          color:
                              colorScheme.onSecondary,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        Icons.add,
                        color:
                            colorScheme.onSecondary,
                      ),
                label: Text(
                  _isLoading
                      ? 'Adding...'
                      : 'Add Category',
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        colorScheme.onSecondary,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      colorScheme.secondary,
                  padding:
                      const EdgeInsets.symmetric(
                          vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            kBorderRadius),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryList(List<Category> categories) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: categories.isEmpty
          ? Center(
              child: Text(
                'No categories found.',
                style: TextStyle(
                  color:
                      colorScheme.onBackground,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: kPadding,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                
                // VRO FIX: Display image from local path if available, otherwise use a default icon.
                Widget leadingWidget = category.iconPath != null && File(category.iconPath!).existsSync()
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(category.iconPath!),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, color: colorScheme.error),
                      ),
                    )
                  : Icon(
                        Icons.category_outlined,
                        color: colorScheme.primary,
                      );
                
                return Card(
                  elevation: 1,
                  margin:
                      const EdgeInsets.only(bottom: 8),
                  color: colorScheme.surface,
                  child: ListTile(
                    // VRO FIX: Use the new leading widget
                    leading: leadingWidget,
                    title: Text(
                      category.name,
                      style: TextStyle(
                        color:
                            colorScheme.onSurface,
                      ),
                    ),
                    trailing: Text(
                      'ID: ${category.id}',
                      style: TextStyle(
                        color: colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // --- Themed InputDecoration ---
  InputDecoration _inputDecoration(
      String label, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: colorScheme.onSurfaceVariant,
      ),
      prefixIcon: Icon(
        icon,
        color: colorScheme.primary.withOpacity(0.7),
      ),
      filled: true,
      fillColor: colorScheme.background,
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.outline,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.secondary,
          width: 2,
        ),
      ),
      errorStyle: TextStyle(
        color: colorScheme.error,
      ),
    );
  }
}