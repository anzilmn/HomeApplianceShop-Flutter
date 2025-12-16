import 'package:flutter/material.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';

// Import the next screen we'll create
import 'add_edit_address_screen.dart';

// --- MODEL PLACEHOLDER ---
class Address {
  final int id;
  final String title; // Home, Work, Other
  final String recipientName;
  final String fullAddress;
  final String city;
  final String zipCode;
  final bool isDefault;

  Address({
    required this.id,
    required this.title,
    required this.recipientName,
    required this.fullAddress,
    required this.city,
    required this.zipCode,
    this.isDefault = false,
  });
}
// -------------------------

class AddressListScreen extends StatefulWidget {
  const AddressListScreen({super.key});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  // --- MOCK DATA (Replace with Provider/Service logic later) ---
  final List<Address> _addresses = [
    Address(
      id: 1,
      title: 'Home',
      recipientName: 'Vro Coder',
      fullAddress: '123 Flutter Lane, Near Dart Bridge',
      city: 'Flutterville',
      zipCode: '10001',
      isDefault: true,
    ),
    Address(
      id: 2,
      title: 'Work',
      recipientName: 'Vro Inc.',
      fullAddress: '456 Widget Tower, Floor 7',
      city: 'Flutterville',
      zipCode: '10002',
      isDefault: false,
    ),
  ];
  // -------------------------------------------------------------

  void _navigateToAddEditAddress({Address? address}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditAddressScreen(address: address),
      ),
    );

    // MOCK: Handle returned address
    if (result != null && result is Address) {
      setState(() {
        // Unset other defaults
        if (result.isDefault) {
          for (int i = 0; i < _addresses.length; i++) {
            if (_addresses[i].id != result.id) {
              _addresses[i] = _addresses[i].copyWith(isDefault: false);
            }
          }
        }

        if (address == null) {
          // Add new address
          _addresses.add(result.copyWith(id: _addresses.length + 1));
        } else {
          // Update existing address
          final index = _addresses.indexWhere((a) => a.id == address.id);
          if (index != -1) {
            _addresses[index] = result;
          }
        }
      });
    }
  }

  // --- Address Tile Widget ---
  Widget _buildAddressTile(Address address, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: kPadding),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        side: address.isDefault
            ? BorderSide(color: colorScheme.secondary, width: 2)
            : BorderSide.none,
      ),
      child: ListTile(
        leading: Icon(
          address.title == 'Home'
              ? Icons.home_outlined
              : address.title == 'Work'
                  ? Icons.work_outline
                  : Icons.location_on_outlined,
          color: colorScheme.primary,
        ),
        title: Text(
          address.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(address.recipientName),
            Text(address.fullAddress),
            Text('${address.city}, ${address.zipCode}'),
            if (address.isDefault)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  'Default Address',
                  style: TextStyle(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: Icon(
            Icons.edit,
            color: colorScheme.onSurface.withOpacity(0.5),
          ),
          onPressed: () => _navigateToAddEditAddress(address: address),
        ),
        onTap: () {
          debugPrint('Address selected: ${address.title}');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: const CustomAppBar(title: 'Saved Addresses'),
      body: _addresses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    size: 80,
                    color: colorScheme.onBackground.withOpacity(0.5),
                  ),
                  const SizedBox(height: kPadding),
                  Text(
                    'You have no saved addresses.',
                    style: TextStyle(
                      color: colorScheme.onBackground.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(kPadding),
              itemCount: _addresses.length,
              itemBuilder: (context, index) {
                return _buildAddressTile(_addresses[index], context);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditAddress(),
        backgroundColor: colorScheme.secondary,
        child: Icon(Icons.add, color: colorScheme.onSecondary),
      ),
    );
  }
}

// --- Extension for mock update ---
extension on Address {
  Address copyWith({
    int? id,
    String? title,
    String? recipientName,
    String? fullAddress,
    String? city,
    String? zipCode,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      title: title ?? this.title,
      recipientName: recipientName ?? this.recipientName,
      fullAddress: fullAddress ?? this.fullAddress,
      city: city ?? this.city,
      zipCode: zipCode ?? this.zipCode,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
