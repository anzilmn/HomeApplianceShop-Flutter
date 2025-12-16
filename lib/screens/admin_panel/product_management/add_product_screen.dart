// screens/admin_panel/product_management/add_product_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io'; 
import 'package:image_picker/image_picker.dart'; 
import '../../../models/product.dart';
import '../../../services/product_service.dart';
import '../../../utils/constants.dart';
import '../../../models/category.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  
  // New state variable to hold the picked image file
  XFile? _imageFile; 
  final ImagePicker _picker = ImagePicker();

  int? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }
  
  // --- Image Picker Method ---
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

  // --- Show Source Dialog ---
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

  // --- Save Product Handler ---
  Future<void> _saveProduct() async {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Check if form is valid AND an image is selected
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null || _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a Category, an Image, and fill all required fields.'),
          backgroundColor: colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final productService = Provider.of<ProductService>(context, listen: false);

    // Create the new Product object
    final productToSave = Product(
      // ID is null for a new product
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      categoryId: _selectedCategoryId!,
      // Use the local image file path for the imageUrl field
      imageUrl: _imageFile!.path, // Now stores the local file path
    );

    // Call the service to save
    await productService.saveProduct(productToSave);

    setState(() {
      _isLoading = false;
    });

    // Show success message and navigate back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Product added successfully!', style: TextStyle(color: colorScheme.onPrimary)),
        // VRO FIX: Use theme primary color
        backgroundColor: colorScheme.primary,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Get categories from the ProductService
    final categories = context.read<ProductService>().categories;
    
    // Theme setup
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // VRO FIX: Conditional App Bar Background Color (Dark Blue for Light Mode)
    final Color appBarBackgroundColor = isDarkMode 
        ? colorScheme.surface 
        : Colors.lightBlue.shade700; // Using a common dark blue for light theme AppBars

    // VRO FIX: Conditional App Bar Foreground Color (text/icons)
    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface 
        : Colors.white; 

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Add New Product'),
        // VRO FIX APPLIED
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        titleTextStyle: TextStyle(
          color: appBarForegroundColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Category Dropdown ---
              _buildCategoryDropdown(categories),
              const SizedBox(height: kPadding),

              // --- Image Picker Widget ---
              _buildImagePickerArea(),
              const SizedBox(height: kPadding),

              // --- Text Fields ---
              _buildTextField(_nameController, 'Name', Icons.label),
              const SizedBox(height: kPadding),
              _buildTextField(_descriptionController, 'Description', Icons.description, maxLines: 4),
              const SizedBox(height: kPadding),
              _buildNumericField(_priceController, 'Price (\$)', Icons.attach_money),
              const SizedBox(height: kPadding),
              _buildNumericField(_stockController, 'Stock Quantity', Icons.inventory),
              const SizedBox(height: kPadding * 2),

              // --- Save Button ---
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveProduct,
                icon: _isLoading 
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: colorScheme.onPrimary,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add_box_outlined),
                label: Text(
                  _isLoading ? 'Adding Product...' : 'Create Product',
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // --- Image Picker Area Widget ---
  Widget _buildImagePickerArea() {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Image:',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 150,
          width: double.infinity,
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
                    File(_imageFile!.path),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Text(
                        'Error loading image.',
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    'No Image Selected',
                    style: TextStyle(color: colorScheme.primary),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => _showImageSourceActionSheet(context),
          icon: Icon(Icons.photo_camera, color: colorScheme.onSecondary), 
          label: Text(
            _imageFile == null ? 'Select Image from Device' : 'Change Image',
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

  // --- Reusable Text Field Builder ---
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label is required.';
        }
        return null;
      },
    );
  }
  
  // --- Reusable Numeric Field Builder ---
  Widget _buildNumericField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      keyboardType: TextInputType.number,
      decoration: _inputDecoration(label, icon),
      validator: (value) {
        if (value == null || value.isEmpty || double.tryParse(value) == null) {
          return '$label must be a valid number.';
        }
        if (label.contains('Stock') && int.tryParse(value)! < 0) {
          return 'Stock cannot be negative.';
        }
        return null;
      },
    );
  }

  // --- Category Dropdown Builder ---
  Widget _buildCategoryDropdown(List<Category> categories) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return DropdownButtonFormField<int>(
      value: _selectedCategoryId,
      decoration: _inputDecoration('Category', Icons.category),
      hint: Text(
        'Select Category',
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      dropdownColor: colorScheme.surface, 
      items: categories.map((category) {
        return DropdownMenuItem<int>(
          value: category.id,
          child: Text(
            category.name,
            style: TextStyle(color: colorScheme.onSurface),
          ),
        );
      }).toList(),
      onChanged: (int? newValue) {
        setState(() {
          _selectedCategoryId = newValue;
        });
      },
      validator: (value) {
        if (value == null) {
          return 'Category is required.';
        }
        return null;
      },
    );
  }

  // --- Input Decoration ---
  InputDecoration _inputDecoration(String label, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: colorScheme.primary),
      prefixIcon: Icon(icon, color: colorScheme.primary.withOpacity(0.7)),
      filled: true,
      fillColor: colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide(color: colorScheme.outline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: BorderSide(color: colorScheme.secondary, width: 2),
      ),
    );
  }
}
