// screens/admin_panel/product_management/edit_product_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io'; 
import 'package:image_picker/image_picker.dart'; 
import '../../../models/product.dart';
import '../../../services/product_service.dart';
import '../../../utils/constants.dart';
import '../../../models/category.dart';
import '../../../widgets/product_image_widget.dart'; 

class EditProductScreen extends StatefulWidget {
  final Product product; 

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController(); 
  
  // State to hold the picked file (using File object)
  File? _pickedImageFile; 
  final ImagePicker _picker = ImagePicker(); 
  
  int? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with the current product data
    _nameController.text = widget.product.name;
    _descriptionController.text = widget.product.description;
    _priceController.text = widget.product.price.toStringAsFixed(2);
    _stockController.text = widget.product.stock.toString();
    _imageUrlController.text = widget.product.imageUrl ?? '';
    _selectedCategoryId = widget.product.categoryId;
    
    // Listen to changes in the URL controller to update the preview
    _imageUrlController.addListener(_onImageUrlChanged);
  }
  
  void _onImageUrlChanged() {
    // If the user manually types a URL, clear the local file state
    if (_pickedImageFile != null) {
      setState(() {
        _pickedImageFile = null;
      });
    }
    // Force a re-build when the image URL text changes to update the preview widget
    setState(() {});
  }
  
  // --- Image Picker Method ---
  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 50);

    if (pickedFile != null) {
      setState(() {
        _pickedImageFile = File(pickedFile.path); // Convert XFile to File
        _imageUrlController.clear(); // Clear URL field if a local file is picked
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
                // VRO FIX: Icon color
                leading: Icon(Icons.photo_library, color: colorScheme.primary),
                title: const Text('Photo Library'),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              ListTile(
                // VRO FIX: Icon color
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

  @override
  void dispose() {
    _imageUrlController.removeListener(_onImageUrlChanged); 
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  // --- Save Product Handler ---
  Future<void> _saveProduct() async {
    final colorScheme = Theme.of(context).colorScheme;

    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a Category and fill all fields.'),
          backgroundColor: colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final productService = Provider.of<ProductService>(context, listen: false);
    
    // Determine the final image URL stored in the model. 
    final String? finalImageUrl = _pickedImageFile != null 
        ? null 
        : _imageUrlController.text.trim().isEmpty 
            ? widget.product.imageUrl 
            : _imageUrlController.text.trim(); 

    // Create the updated Product object
    final productToSave = Product(
      id: widget.product.id, 
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      categoryId: _selectedCategoryId!,
      imageUrl: finalImageUrl,
    );

    // Call the service's update method, passing the new file if it exists.
    await productService.updateProduct(
      productToSave, 
      _pickedImageFile, 
    );

    setState(() {
      _isLoading = false;
    });

    // Show success message and navigate back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Product updated successfully!',
          style: TextStyle(color: colorScheme.onPrimary),
        ),
        backgroundColor: colorScheme.primary,
      ),
    );
    Navigator.of(context).pop();
  }

  // --- Image Picker Area Widget ---
  Widget _buildImagePickerArea() {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Determine the image source for the preview:
    final String? previewImageUrl = _pickedImageFile != null 
        ? _pickedImageFile!.path 
        : _imageUrlController.text.trim().isEmpty 
            ? widget.product.imageUrl
            : _imageUrlController.text.trim();
            
    final bool hasImage = previewImageUrl != null && previewImageUrl.isNotEmpty;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Product Image Preview:',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(
              color: colorScheme.primary.withOpacity(0.5),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(kBorderRadius),
            color: colorScheme.surface,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(kBorderRadius),
            child: ProductImageWidget(
              imageUrl: previewImageUrl,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => _showImageSourceActionSheet(context),
          icon: Icon(Icons.photo_camera, color: colorScheme.onSecondary),
          label: Text(
            hasImage ? 'Change Image' : 'Select Image from Device',
            style: TextStyle(color: colorScheme.onSecondary),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.secondary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadius),
            ),
          ),
        ),
        const SizedBox(height: kPadding),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get categories from the ProductService
    final categories = context.read<ProductService>().categories;
    
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    final Color appBarBackgroundColor = isDarkMode 
        ? colorScheme.surface 
        : Colors.lightBlue.shade700; 

    final Color appBarForegroundColor = isDarkMode
        ? colorScheme.onSurface 
        : Colors.white; 

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Edit Product'),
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
              _buildImagePickerArea(), 

              _buildTextField(
                _imageUrlController,
                'Image URL (Optional)',
                Icons.image_search,
                optional: true,
              ), 
              const SizedBox(height: kPadding),

              _buildCategoryDropdown(categories),
              const SizedBox(height: kPadding),

              _buildTextField(_nameController, 'Name', Icons.label),
              const SizedBox(height: kPadding),
              _buildTextField(
                _descriptionController,
                'Description',
                Icons.description,
                maxLines: 4,
              ),
              const SizedBox(height: kPadding),
              _buildNumericField(
                _priceController,
                'Price (\$)',
                Icons.attach_money,
              ),
              const SizedBox(height: kPadding),
              _buildNumericField(
                _stockController,
                'Stock Quantity',
                Icons.inventory,
              ),
              const SizedBox(height: kPadding * 2),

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
                    : const Icon(Icons.save),
                label: Text(
                  _isLoading ? 'Saving Changes...' : 'Save Changes',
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
  
  // --- Reusable Text Field Builder ---
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    bool optional = false,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon),
      validator: optional
          ? null
          : (value) {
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
