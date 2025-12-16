// screens/user_app/profile/add_edit_address_screen.dart

import 'package:flutter/material.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_text_field.dart';
// Note: We are using the local Address model defined in AddressListScreen
import 'address_list_screen.dart';

class AddEditAddressScreen extends StatefulWidget {
  final Address? address; // Null if adding, non-null if editing

  const AddEditAddressScreen({super.key, this.address});

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for the form fields
  late TextEditingController _titleController;
  late TextEditingController _recipientNameController;
  late TextEditingController _fullAddressController;
  late TextEditingController _cityController;
  late TextEditingController _zipCodeController;

  late bool _isDefault;

  // Used for displaying mock validation error from a service call
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data or empty strings
    final address = widget.address;

    _titleController =
        TextEditingController(text: address?.title ?? 'Home');
    _recipientNameController =
        TextEditingController(text: address?.recipientName ?? '');
    _fullAddressController =
        TextEditingController(text: address?.fullAddress ?? '');
    _cityController =
        TextEditingController(text: address?.city ?? '');
    _zipCodeController =
        TextEditingController(text: address?.zipCode ?? '');
    _isDefault = address?.isDefault ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _recipientNameController.dispose();
    _fullAddressController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  // --- Submission Logic ---
  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // MOCK: Simulate success delay
      setState(() {
        _errorMessage = null;
      });

      // 1. Create the new or updated Address object
      final newAddress = Address(
        id: widget.address?.id ?? 0, // Use existing ID or 0 for new
        title: _titleController.text,
        recipientName: _recipientNameController.text,
        fullAddress: _fullAddressController.text,
        city: _cityController.text,
        zipCode: _zipCodeController.text,
        isDefault: _isDefault,
      );

      // 2. Return the new/updated address object back to AddressListScreen
      Navigator.of(context).pop(newAddress);
    } else {
      setState(() {
        _errorMessage = 'Please fix the errors in the form.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool isEditing = widget.address != null;

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar:
          CustomAppBar(title: isEditing ? 'Edit Address' : 'Add New Address'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding * 2),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Address Title / Label ---
              // Assuming CustomTextField is Dark Mode aware for input fields
              CustomTextField(
                controller: _titleController,
                labelText: 'Address Label (e.g., Home, Work)',
                prefixIcon: Icons.label_outline,
                validator: (value) =>
                    value!.isEmpty ? 'Title is required.' : null,
              ),
              const SizedBox(height: kPadding),

              // --- Recipient Name ---
              CustomTextField(
                controller: _recipientNameController,
                labelText: 'Recipient Name',
                prefixIcon: Icons.person_outline,
                validator: (value) =>
                    value!.isEmpty ? 'Recipient name is required.' : null,
              ),
              const SizedBox(height: kPadding),

              // --- Full Street Address ---
              CustomTextField(
                controller: _fullAddressController,
                labelText: 'Street Address, Apartment/Suite',
                prefixIcon: Icons.home_outlined,
                validator: (value) =>
                    value!.isEmpty ? 'Full address is required.' : null,
                keyboardType: TextInputType.streetAddress,
              ),
              const SizedBox(height: kPadding),

              // --- City ---
              CustomTextField(
                controller: _cityController,
                labelText: 'City / Town',
                prefixIcon: Icons.location_city_outlined,
                validator: (value) =>
                    value!.isEmpty ? 'City is required.' : null,
              ),
              const SizedBox(height: kPadding),

              // --- Zip Code ---
              CustomTextField(
                controller: _zipCodeController,
                labelText: 'Zip/Postal Code',
                prefixIcon: Icons.local_post_office_outlined,
                validator: (value) =>
                    value!.isEmpty ? 'Zip code is required.' : null,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: kPadding),

              // --- Set as Default Switch ---
              SwitchListTile(
                title: Text(
                  'Set as default address',
                  style: TextStyle(
                    // VRO FIX: Use onSurface for text color on the list tile
                    color: colorScheme.onSurface,
                  ),
                ),
                value: _isDefault,
                onChanged: (bool value) {
                  setState(() {
                    _isDefault = value;
                  });
                },
                // VRO FIX: Use theme secondary/accent color for the active switch
                activeColor: colorScheme.secondary,
              ),
              const SizedBox(height: kPadding),

              // --- Error Message Display ---
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: kPadding),
                  child: Text(
                    _errorMessage!,
                    // VRO FIX: Keep red for errors, but ensure contrast
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // --- Save Button ---
              ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  // VRO FIX: Use theme secondary/accent color for button background
                  backgroundColor: colorScheme.secondary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                ),
                child: Text(
                  isEditing ? 'Save Changes' : 'Add Address',
                  style: TextStyle(
                    fontSize: 18,
                    // VRO FIX: Use theme onSecondary color for button text
                    color: colorScheme.onSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
