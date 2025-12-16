import 'package:flutter/material.dart';
import 'dart:io'; 
import '../models/user.dart';
import '../data/repositories/user_repository.dart';
import '../data/storage/storage_helper.dart';

// VRO MOCK: A placeholder for your real storage service (Firebase Storage / S3)
class _MockFileStorageService {
  Future<String> uploadImage(File imageFile, String path) async {
    print('>>> VRO DEBUG (MockStorage): Starting simulated upload...');
    
    await Future.delayed(const Duration(milliseconds: 800)); 
    
    // VRO FINAL FIX: Return the ACTUAL local file path, disguised as a mock URL.
    // The ProfileImageWidget will recognize this scheme and use Image.file.
    return 'mock-uploaded-file://${imageFile.path}';
  }
}

class AuthService with ChangeNotifier {
  // --- State Variables ---
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  final _fileStorageService = _MockFileStorageService();
  final UserRepository _userRepository = UserRepository();

  // --- Getters ---
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get userName => _currentUser?.name;

  // --- Core Methods ---

  // 1. Load Current User Session
  Future<void> loadCurrentUser() async {
    _setLoading(true);
    _clearError();

    final storedUserId = await StorageHelper.getUserId();

    if (storedUserId != null) {
      final user =
          await _userRepository.getUserById(storedUserId as int);

      if (user != null) {
        _currentUser = user;
      } else {
        await StorageHelper.clearUserId();
        _currentUser = null;
      }
    }

    _setLoading(false, notify: false);
  }

  // 2. Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    final user =
        await _userRepository.loginUser(email, password);

    if (user != null) {
      _currentUser = user;
      await StorageHelper.saveUserId(user.id!);
      _setLoading(false);
      return true;
    } else {
      _errorMessage = 'Invalid email or password.';
      _setLoading(false);
      return false;
    }
  }

  // 3. Signup
  Future<bool> signup(
      String name, String email, String password) async {
    _setLoading(true);
    _clearError();

    final newUser = User(
      name: name,
      email: email,
      password: password,
      role: 'user',
    );

    final registeredUser =
        await _userRepository.registerUser(newUser);

    if (registeredUser != null) {
      _currentUser = registeredUser;
      await StorageHelper.saveUserId(registeredUser.id!);
      _setLoading(false);
      return true;
    } else {
      _errorMessage =
          'Registration failed. User may already exist.';
      _setLoading(false);
      return false;
    }
  }

  // 4. Update Profile Details
  Future<bool> updateUserProfile({
    required String name,
    required String email,
    String? imageUrl,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _clearError();

    final updatedUser = _currentUser!.copyWith(
      name: name,
      email: email,
      imageUrl: imageUrl,
    );

    final success =
        await _userRepository.updateUser(updatedUser);

    if (success) {
      _currentUser = updatedUser;
      _setLoading(false);
      return true;
    } else {
      _errorMessage =
          'Failed to update profile. Email might be in use.';
      _setLoading(false);
      return false;
    }
  }

  // 5. Update Profile Picture
  Future<void> updateProfilePicture(File imageFile) async {
    print('>>> VRO DEBUG (AuthService): Starting updateProfilePicture.');
    
    if (_currentUser == null) {
      print('>>> VRO DEBUG ERROR (AuthService): User not logged in.');
      throw Exception(
          "User must be logged in to update profile picture.");
    }

    _setLoading(true);
    _clearError();

    try {
      print('>>> VRO DEBUG (AuthService): Attempting file upload via MockStorage...');
      
      // 1. Upload the image file
      final rawImageUrl = await _fileStorageService.uploadImage(
        imageFile,
        'user_profiles',
      );
      
      print('>>> VRO DEBUG (AuthService): Upload complete. Raw URL: $rawImageUrl');
      
      // VRO FIX: Append a cache-buster query parameter to force image reload in the UI
      final newImageUrl =
          '$rawImageUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      // 2. Update the local user model with the new, cache-busted URL
      final userWithNewImage =
          _currentUser!.copyWith(imageUrl: newImageUrl);

      print('>>> VRO DEBUG (AuthService): Attempting database update...');

      // 3. Persist the updated user data to the database
      final success =
          await _userRepository.updateUser(userWithNewImage);

      if (success) {
        _currentUser = userWithNewImage;
        print('>>> VRO DEBUG (AuthService): Database update success. Model updated.');
      } else {
        print('>>> VRO DEBUG ERROR (AuthService): Database update failed.');
        throw Exception(
            "Database update failed after file upload.");
      }
    } catch (e) {
      print('>>> VRO DEBUG ERROR (AuthService): Caught error: $e');
      _errorMessage = 'Failed to upload or save picture: $e';
      rethrow;
    } finally {
      _setLoading(false);
      print('>>> VRO DEBUG (AuthService): Finished updateProfilePicture.');
    }
  }

  // 6. Change Password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _clearError();

    final isVerified =
        await _userRepository.verifyUserPassword(
      _currentUser!.id! as int,
      currentPassword,
    );

    if (!isVerified) {
      _errorMessage =
          'The current password you entered is incorrect.';
      _setLoading(false);
      return false;
    }

    final success =
        await _userRepository.updateUserPassword(
      _currentUser!.id! as int,
      newPassword,
    );

    if (success) {
      await logout();
      return true;
    } else {
      _errorMessage =
          'Failed to change password. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  // 7. Logout
  Future<void> logout() async {
    _currentUser = null;
    _clearError();
    await StorageHelper.clearUserId();

    _isLoading = false;
    notifyListeners();
  }

  // --- Helpers ---
  void _setLoading(bool value, {bool notify = true}) {
    _isLoading = value;
    if (notify) notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
