import 'dart:convert';

import '../models/user_model.dart';
import 'storage_service.dart';

class AuthService {
  // Login with email and password
  static Future<({bool success, String message, UserModel? user})> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        return (
          success: false,
          message: 'Email and password are required',
          user: null,
        );
      }

      // For demo purposes, accept any email/password combination
      // In production, make actual API call
      await Future.delayed(const Duration(seconds: 2));

      // Mock successful login
      final user = UserModel(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@')[0],
        email: email,
        weight: 75.0,
        fitnessGoal: 'Weight Loss',
        createdAt: DateTime.now(),
      );

      // Save token and user data
      await _saveAuthData(
        token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        user: user,
      );

      return (
        success: true,
        message: 'Login successful',
        user: user,
      );
    } catch (e) {
      return (
        success: false,
        message: 'Login failed: ${e.toString()}',
        user: null,
      );
    }
  }

  // Signup with email and password
  static Future<({bool success, String message, UserModel? user})> signup({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      // Validate inputs
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        return (
          success: false,
          message: 'All fields are required',
          user: null,
        );
      }

      if (password != confirmPassword) {
        return (
          success: false,
          message: 'Passwords do not match',
          user: null,
        );
      }

      if (password.length < 6) {
        return (
          success: false,
          message: 'Password must be at least 6 characters',
          user: null,
        );
      }

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      final user = UserModel(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        weight: 0.0,
        fitnessGoal: 'Get Fit',
        createdAt: DateTime.now(),
      );

      // Save token and user data
      await _saveAuthData(
        token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        user: user,
      );

      return (
        success: true,
        message: 'Signup successful',
        user: user,
      );
    } catch (e) {
      return (
        success: false,
        message: 'Signup failed: ${e.toString()}',
        user: null,
      );
    }
  }

  // Guest login
  static Future<({bool success, String message, UserModel? user})>
      guestLogin() async {
    try {
      final user = UserModel(
        id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Guest User',
        email: 'guest@fitpro.app',
        weight: 0.0,
        fitnessGoal: 'Explore',
        createdAt: DateTime.now(),
      );

      await _saveAuthData(
        token: 'guest_token_${DateTime.now().millisecondsSinceEpoch}',
        user: user,
      );

      return (
        success: true,
        message: 'Guest login successful',
        user: user,
      );
    } catch (e) {
      return (
        success: false,
        message: 'Guest login failed: ${e.toString()}',
        user: null,
      );
    }
  }

  // Forgot password
  static Future<({bool success, String message})> forgotPassword({
    required String email,
  }) async {
    try {
      if (email.isEmpty) {
        return (success: false, message: 'Email is required');
      }

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      return (
        success: true,
        message: 'Password reset link sent to $email',
      );
    } catch (e) {
      return (success: false, message: 'Failed to send reset link');
    }
  }

  // Logout
  static Future<bool> logout() async {
    try {
      await StorageService.clearAll();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Check if user is authenticated
  static bool isAuthenticated() {
    return StorageService.getUserLoggedIn();
  }

  // Get current user
  static UserModel? getCurrentUser() {
    try {
      final userData = StorageService.getUserData();
      if (userData != null) {
        return UserModel.fromJson(jsonDecode(userData));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save authentication data
  static Future<void> _saveAuthData({
    required String token,
    required UserModel user,
  }) async {
    await StorageService.setAuthToken(token);
    await StorageService.setUserData(jsonEncode(user.toJson()));
    await StorageService.setUserLoggedIn(true);
    await StorageService.setUserName(user.name);
    await StorageService.setUserEmail(user.email);
    await StorageService.setUserWeight(user.weight);
    await StorageService.setUserGoal(user.fitnessGoal);
  }

  // Refresh token
  static Future<bool> refreshToken() async {
    try {
      // In production, call refresh endpoint
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      return false;
    }
  }
}
