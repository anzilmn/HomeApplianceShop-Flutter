// services/user_service.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // VRO FIX: Import Shared Preferences

class UserService with ChangeNotifier {
  int _pendingUserCount = 0;
  // VRO FIX: Add a flag to simulate the server's persisted state
  bool _hasPendingUsersBeenReviewed = false;

  int get pendingUserCount => _pendingUserCount;

  // --- PERSISTENCE KEYS ---
  static const String _kReviewedStatusKey = 'pendingUserReviewedStatus';

  // -------------------------------------------------------------------------
  // 1. VRO FIX: LOAD STATUS FROM STORAGE (Called once in main.dart)
  // -------------------------------------------------------------------------
  Future<void> loadReviewedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    // Load the saved status, defaulting to false if nothing is saved.
    _hasPendingUsersBeenReviewed = prefs.getBool(_kReviewedStatusKey) ?? false;
    print(
        'VRO USER DEBUG: Loaded reviewed status from storage: $_hasPendingUsersBeenReviewed');
  }

  // -------------------------------------------------------------------------
  // 2. FETCH PENDING COUNT (Logic updated to use persistence flag)
  // -------------------------------------------------------------------------
  Future<void> fetchPendingUserCount() async {
    // VRO DEBUG: Log when the fetch starts
    print(
        'VRO USER DEBUG: fetchPendingUserCount called. Current count: $_pendingUserCount');

    // Simulate a network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // VRO FINAL FIX: Check the persistence flag
    if (_hasPendingUsersBeenReviewed) {
      _pendingUserCount = 0;
    } else {
      // If not reviewed, the server mock returns 1 pending user.
      _pendingUserCount = 1;
    }

    // VRO DEBUG: Log the result of the fetch
    print(
        'VRO USER DEBUG: Setting _pendingUserCount to $_pendingUserCount after fetch. (Flag: $_hasPendingUsersBeenReviewed)');

    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // 3. VRO FIX: ADD NEW PENDING USER (New Method to call on successful sign-up)
  // -------------------------------------------------------------------------
  Future<void> addNewPendingUser() async {
    // 1. Increment the count (assuming one user signs up at a time)
    _pendingUserCount = 1;

    // 2. VRO FIX: The server now has a NEW unreviewed user, so reset the flag
    _hasPendingUsersBeenReviewed = false;

    // 3. VRO FIX: Save the new 'false' status to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kReviewedStatusKey, false);

    print(
        'VRO USER DEBUG: New user registered. Count set to 1. Flag set and SAVED to false.');
    notifyListeners();

    // Simulate server side processing delay
    await Future.delayed(const Duration(milliseconds: 100));
  }

  // -------------------------------------------------------------------------
  // 4. MARK USERS AS REVIEWED (Saves status to storage)
  // -------------------------------------------------------------------------
  Future<void> markUsersAsReviewed() async {
    // 1. Set the mock persistence flag to true
    _hasPendingUsersBeenReviewed = true;

    // 2. VRO FIX: Save the new status to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kReviewedStatusKey, true); // <--- SAVES TRUE!

    _pendingUserCount = 0; // Set the local state to 0 immediately
    print(
        'VRO USER DEBUG: markUsersAsReviewed executed. Count set to 0. Flag set and SAVED to true.');

    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));
  }

  // -------------------------------------------------------------------------
  // 5. RESET STATE (Unchanged, only resets local display count)
  // -------------------------------------------------------------------------
  void resetState() {
    _pendingUserCount = 0;
    print(
        '🚨 VRO USER RESET: UserService state successfully reset to 0 on logout. Persisted Flag: $_hasPendingUsersBeenReviewed');
    notifyListeners();
  }
}
