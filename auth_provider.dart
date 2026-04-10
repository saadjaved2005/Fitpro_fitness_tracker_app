import 'dart:convert';

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/logger.dart';
import '../utils/cache_manager.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isAuthenticated = false;
  DateTime? _lastAuthCheck;
  final Logger _logger = Logger();
  final CacheManager _cacheManager = CacheManager();

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;

  // Check if auth needs refresh
  bool get shouldRefreshAuth {
    if (_lastAuthCheck == null) return true;
    return DateTime.now().difference(_lastAuthCheck!) > const Duration(hours: 1);
  }

  // Check if user is authenticated on app start
  void checkAuthStatus() {
    _logger.info('Checking authentication status');
    _isAuthenticated = AuthService.isAuthenticated();
    _user = AuthService.getCurrentUser();
    _lastAuthCheck = DateTime.now();
    notifyListeners();
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _logger.info('Attempting login for: $email');
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await AuthService.login(
        email: email,
        password: password,
      );

      if (result.success) {
        _user = result.user;
        _isAuthenticated = true;
        _errorMessage = '';
        _lastAuthCheck = DateTime.now();
        
        // Cache user data
        _cacheManager.set('current_user', _user, duration: const Duration(days: 7));
        
        _logger.info('Login successful for: $email');
      } else {
        _errorMessage = result.message;
        _logger.warning('Login failed: ${result.message}');
      }

      _isLoading = false;
      notifyListeners();
      return result.success;
    } catch (e) {
      _errorMessage = 'An error occurred: ${e.toString()}';
      _logger.error('Login error', e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Signup
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    _logger.info('Attempting signup for: $email');
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await AuthService.signup(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );

      if (result.success) {
        _user = result.user;
        _isAuthenticated = true;
        _errorMessage = '';
        _lastAuthCheck = DateTime.now();
        
        _cacheManager.set('current_user', _user, duration: const Duration(days: 7));
        
        _logger.info('Signup successful for: $email');
      } else {
        _errorMessage = result.message;
        _logger.warning('Signup failed: ${result.message}');
      }

      _isLoading = false;
      notifyListeners();
      return result.success;
    } catch (e) {
      _errorMessage = 'An error occurred: ${e.toString()}';
      _logger.error('Signup error', e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Guest Login
  Future<bool> guestLogin() async {
    _logger.info('Attempting guest login');
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await AuthService.guestLogin();

      if (result.success) {
        _user = result.user;
        _isAuthenticated = true;
        _errorMessage = '';
        _lastAuthCheck = DateTime.now();
        
        _logger.info('Guest login successful');
      } else {
        _errorMessage = result.message;
        _logger.warning('Guest login failed: ${result.message}');
      }

      _isLoading = false;
      notifyListeners();
      return result.success;
    } catch (e) {
      _errorMessage = 'An error occurred: ${e.toString()}';
      _logger.error('Guest login error', e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Forgot Password
  Future<bool> forgotPassword(String email) async {
    _logger.info('Requesting password reset for: $email');
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await AuthService.forgotPassword(email: email);

      _errorMessage = result.message;
      _isLoading = false;
      notifyListeners();
      
      if (result.success) {
        _logger.info('Password reset link sent to: $email');
      } else {
        _logger.warning('Password reset failed: ${result.message}');
      }
      
      return result.success;
    } catch (e) {
      _errorMessage = 'An error occurred: ${e.toString()}';
      _logger.error('Forgot password error', e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Refresh auth token
  Future<bool> refreshAuthToken() async {
    if (!shouldRefreshAuth) {
      return true;
    }

    _logger.info('Refreshing authentication token');
    try {
      final success = await AuthService.refreshToken();
      if (success) {
        _lastAuthCheck = DateTime.now();
        _logger.info('Auth token refreshed successfully');
      } else {
        _logger.warning('Auth token refresh failed');
      }
      return success;
    } catch (e) {
      _logger.error('Auth token refresh error', e);
      return false;
    }
  }

  // Logout
  Future<bool> logout() async {
    _logger.info('Attempting logout');
    _isLoading = true;
    notifyListeners();

    try {
      final success = await AuthService.logout();

      if (success) {
        _user = null;
        _isAuthenticated = false;
        _errorMessage = '';
        _lastAuthCheck = null;
        
        // Clear cached data
        _cacheManager.clear('current_user');
        
        _logger.info('Logout successful');
      } else {
        _logger.warning('Logout failed');
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Logout failed: ${e.toString()}';
      _logger.error('Logout error', e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update User Profile
  Future<void> updateUser(UserModel user) async {
    _logger.info('Updating user profile');
    _user = user;
    _cacheManager.set('current_user', user, duration: const Duration(days: 7));

    try {
      await StorageService.setUserData(jsonEncode(user.toJson()));
      await StorageService.setUserName(user.name);
      await StorageService.setUserEmail(user.email);
      await StorageService.setUserWeight(user.weight);
      await StorageService.setUserGoal(user.fitnessGoal);
    } catch (e) {
      _logger.error('Failed to persist updated user profile', e);
    }

    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _logger.info('Disposing AuthProvider');
    super.dispose();
  }
}
