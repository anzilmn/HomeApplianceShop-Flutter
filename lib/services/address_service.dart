// services/address_service.dart

import 'package:flutter/material.dart';
import '../models/address.dart';
import '../data/repositories/address_repository.dart';

class AddressService with ChangeNotifier {
  // --- State Variables ---
  List<Address> _addresses = [];
  bool _isLoading = false;
  String? _errorMessage;

  // --- Getters ---
  List<Address> get addresses => _addresses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Instance of the repository
  final AddressRepository _addressRepository = AddressRepository();

  // --- Helper Methods ---
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // --- Core Methods ---

  // 1. Fetch Addresses
  Future<void> fetchAddresses(int userId) async {
    _setLoading(true);
    _setError(null);
    try {
      final fetchedAddresses = await _addressRepository.fetchAddressesByUserId(userId);
      _addresses = fetchedAddresses;
    } catch (e) {
      _setError('Failed to fetch addresses.');
      print('Error fetching addresses: $e');
    }
    _setLoading(false);
  }

  // 2. Add Address
  Future<bool> addAddress(Address address) async {
    _setLoading(true);
    _setError(null);
    try {
      final newId = await _addressRepository.addAddress(address);
      if (newId != null) {
        // If successful, re-fetch all addresses to update the list and default status
        await fetchAddresses(address.userId); 
        _setLoading(false);
        return true;
      }
      _setError('Failed to add address.');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An error occurred while adding the address.');
      _setLoading(false);
      return false;
    }
  }

  // 3. Update Address
  Future<bool> updateAddress(Address address) async {
    _setLoading(true);
    _setError(null);
    try {
      final success = await _addressRepository.updateAddress(address);
      if (success) {
        // If successful, re-fetch all addresses to update the list and default status
        await fetchAddresses(address.userId);
        _setLoading(false);
        return true;
      }
      _setError('Failed to update address.');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An error occurred while updating the address.');
      _setLoading(false);
      return false;
    }
  }

  // 4. Delete Address
  Future<bool> deleteAddress(int addressId, int userId) async {
    _setLoading(true);
    _setError(null);
    try {
      final success = await _addressRepository.deleteAddress(addressId, userId);
      if (success) {
        // If successful, remove locally and notify
        _addresses.removeWhere((a) => a.id == addressId);
        notifyListeners();
        _setLoading(false);
        return true;
      }
      _setError('Failed to delete address.');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An error occurred while deleting the address.');
      _setLoading(false);
      return false;
    }
  }
}