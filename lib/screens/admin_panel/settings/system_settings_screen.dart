// screens/admin_panel/settings/system_settings_screen.dart

import 'package:flutter/material.dart';
import '../../../../utils/constants.dart';
import '../../../../data/repositories/settings_repository.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  final SettingsRepository _settingsRepo = SettingsRepository();
  final TextEditingController _taxController = TextEditingController();
  final TextEditingController _shippingController = TextEditingController();
  
  static const String _taxKey = 'tax_rate';
  static const String _shippingKey = 'shipping_cost';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await _settingsRepo.initializeDefaultSettings(); 
    
    final taxRate = await _settingsRepo.getSettingValue(_taxKey, 0.08);
    final shippingCost = await _settingsRepo.getSettingValue(_shippingKey, 5.00);

    setState(() {
      _taxController.text = (taxRate * 100).toStringAsFixed(2);
      _shippingController.text = shippingCost.toStringAsFixed(2);
    });
  }

  Future<void> _saveSetting(String key, TextEditingController controller) async {
    final String input = controller.text;
    double? value;
    final colorScheme = Theme.of(context).colorScheme;

    if (key == _taxKey) {
      value = (double.tryParse(input) ?? 0.0) / 100.0;
    } else {
      value = double.tryParse(input);
    }

    if (value == null || value < 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: Invalid number entered.',
              style: TextStyle(color: colorScheme.onError),
            ),
            backgroundColor: colorScheme.error,
          ),
        );
      }
      return;
    }

    try {
      final success = await _settingsRepo.updateSettingValue(key, value);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${key.replaceAll('_', ' ')} updated successfully!',
              ),
              backgroundColor: colorScheme.primary,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to update ${key.replaceAll('_', ' ')}.',
              ),
              backgroundColor: colorScheme.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: $e'),
            backgroundColor: colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text('System Settings'),
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        titleTextStyle: TextStyle(
          color: appBarForegroundColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPadding * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Global E-commerce Configuration',
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            Divider(color: colorScheme.outlineVariant),
            const SizedBox(height: kPadding),

            _buildSettingField(
              context,
              title: 'Sales Tax Rate',
              subtitle: 'The percentage of sales tax applied to all orders.',
              controller: _taxController,
              suffixText: '%',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onSave: () => _saveSetting(_taxKey, _taxController),
            ),

            const SizedBox(height: kPadding * 2),

            _buildSettingField(
              context,
              title: 'Standard Shipping Cost',
              subtitle: 'The flat rate charged for standard shipping.',
              controller: _shippingController,
              suffixText: 'USD',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onSave: () =>
                  _saveSetting(_shippingKey, _shippingController),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingField(
    BuildContext context, {
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required String suffixText,
    required TextInputType keyboardType,
    required VoidCallback onSave,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: colorScheme.onBackground,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onBackground.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: kPadding / 2),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: keyboardType,
                style: TextStyle(color: colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: title,
                  labelStyle: TextStyle(color: colorScheme.primary),
                  filled: true,
                  fillColor: colorScheme.surface,
                  suffixText: suffixText,
                  suffixStyle:
                      TextStyle(color: colorScheme.onSurfaceVariant),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(kBorderRadius),
                    borderSide:
                        BorderSide(color: colorScheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(kBorderRadius),
                    borderSide: BorderSide(
                        color: colorScheme.primary, width: 2.0),
                  ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: kPadding),
            ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save),
              label: const Text('Save'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _taxController.dispose();
    _shippingController.dispose();
    super.dispose();
  }
}
