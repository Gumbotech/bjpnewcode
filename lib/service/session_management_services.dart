// DesignBoxConsulting (bjpnewcode)
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Session Management Service following Stacked architecture patterns
/// Handles user authentication state, session data, and user context
/// for video processing and other operations
class SessionManagementService {
  
  // Cache for session data to avoid frequent SharedPreferences access
  UserSessionData? _cachedSessionData;
  bool _isSessionCacheValid = false;
  
  /// Get current user session data with caching for performance
  Future<UserSessionData?> getCurrentSession() async {
    try {
      // Return cached data if valid
      if (_isSessionCacheValid && _cachedSessionData != null) {
        return _cachedSessionData;
      }

      final prefs = await SharedPreferences.getInstance();
      
      final String? token = prefs.getString('token');
      final String? userId = prefs.getString('userId');
      final String? deviceId = prefs.getString('deviceId');
      final String? email = prefs.getString('email');
      final String? name = prefs.getString('name');
      final bool isAuthenticated = prefs.getBool('isAuthenticated') ?? false;

      if (token == null || userId == null || !isAuthenticated) {
        _cachedSessionData = null;
        _isSessionCacheValid = true;
        return null;
      }

      _cachedSessionData = UserSessionData(
        token: token,
        userId: userId,
        deviceId: deviceId ?? '',
        email: email,
        name: name,
        isAuthenticated: isAuthenticated,
      );
      
      _isSessionCacheValid = true;
      
      if (kDebugMode) {
        debugPrint('SessionManagementService: Retrieved session for user: $userId');
      }
      
      return _cachedSessionData;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error getting current session: $e');
      }
      return null;
    }
  }

  /// Check if user is authenticated
  Future<bool> isUserAuthenticated() async {
    try {
      final session = await getCurrentSession();
      return session != null && session.isAuthenticated;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error checking authentication: $e');
      }
      return false;
    }
  }

  /// Get user ID for the current session
  Future<String?> getCurrentUserId() async {
    try {
      final session = await getCurrentSession();
      return session?.userId;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error getting user ID: $e');
      }
      return null;
    }
  }

  /// Get authentication token for the current session
  Future<String?> getCurrentToken() async {
    try {
      final session = await getCurrentSession();
      return session?.token;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error getting token: $e');
      }
      return null;
    }
  }

  /// Get device ID for the current session
  Future<String?> getCurrentDeviceId() async {
    try {
      final session = await getCurrentSession();
      return session?.deviceId;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error getting device ID: $e');
      }
      return null;
    }
  }

  /// Update session data and invalidate cache
  Future<void> updateSessionData({
    String? token,
    String? userId,
    String? deviceId,
    String? email,
    String? name,
    bool? isAuthenticated,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (token != null) {
        await prefs.setString('token', token);
      }
      
      if (userId != null) {
        await prefs.setString('userId', userId);
      }
      
      if (deviceId != null) {
        await prefs.setString('deviceId', deviceId);
      }
      
      if (email != null) {
        await prefs.setString('email', email);
      }
      
      if (name != null) {
        await prefs.setString('name', name);
      }
      
      if (isAuthenticated != null) {
        await prefs.setBool('isAuthenticated', isAuthenticated);
      }

      // Invalidate cache to force refresh on next access
      _isSessionCacheValid = false;
      _cachedSessionData = null;
      
      if (kDebugMode) {
        debugPrint('SessionManagementService: Session data updated');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error updating session data: $e');
      }
      rethrow;
    }
  }

  /// Save complete user data from authentication response
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userData', jsonEncode(userData));
      
      // Extract and save individual fields for easy access
      if (userData.containsKey('userId')) {
        await prefs.setString('userId', userData['userId'].toString());
      }
      
      if (userData.containsKey('email')) {
        await prefs.setString('email', userData['email'].toString());
      }
      
      if (userData.containsKey('name')) {
        await prefs.setString('name', userData['name'].toString());
      }

      // Invalidate cache
      _isSessionCacheValid = false;
      _cachedSessionData = null;
      
      if (kDebugMode) {
        debugPrint('SessionManagementService: User data saved');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error saving user data: $e');
      }
      rethrow;
    }
  }

  /// Get complete user data
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? userDataJson = prefs.getString('userData');
      
      if (userDataJson != null) {
        return jsonDecode(userDataJson) as Map<String, dynamic>;
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error getting user data: $e');
      }
      return null;
    }
  }

  /// Clear all session data (logout)
  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Remove session-related keys
      await prefs.remove('token');
      await prefs.remove('userId');
      await prefs.remove('deviceId');
      await prefs.remove('email');
      await prefs.remove('name');
      await prefs.remove('userData');
      await prefs.setBool('isAuthenticated', false);

      // Clear cache
      _isSessionCacheValid = false;
      _cachedSessionData = null;
      
      if (kDebugMode) {
        debugPrint('SessionManagementService: Session cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error clearing session: $e');
      }
      rethrow;
    }
  }

  /// Validate current session token (could be extended to make API call)
  Future<bool> validateSession() async {
    try {
      final session = await getCurrentSession();
      
      if (session == null || !session.isAuthenticated) {
        return false;
      }

      // Basic validation - check if token exists and is not empty
      if (session.token.isEmpty || session.userId.isEmpty) {
        return false;
      }

      // Additional validation could be added here:
      // - Check token expiration
      // - Make API call to validate token
      // - Check token format
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error validating session: $e');
      }
      return false;
    }
  }

  /// Get session context for video processing operations
  Future<VideoProcessingContext?> getVideoProcessingContext() async {
    try {
      final session = await getCurrentSession();
      
      if (session == null) {
        return null;
      }

      return VideoProcessingContext(
        userId: session.userId,
        deviceId: session.deviceId,
        isAuthenticated: session.isAuthenticated,
        userDisplayName: session.name,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SessionManagementService: Error getting video processing context: $e');
      }
      return null;
    }
  }

  /// Refresh session cache (call this after external session updates)
  void refreshSessionCache() {
    _isSessionCacheValid = false;
    _cachedSessionData = null;
  }
}

/// User session data model
class UserSessionData {
  final String token;
  final String userId;
  final String deviceId;
  final String? email;
  final String? name;
  final bool isAuthenticated;

  UserSessionData({
    required this.token,
    required this.userId,
    required this.deviceId,
    this.email,
    this.name,
    required this.isAuthenticated,
  });

  @override
  String toString() {
    return 'UserSessionData(userId: $userId, deviceId: $deviceId, email: $email, name: $name, isAuthenticated: $isAuthenticated)';
  }
}

/// Context data for video processing operations
class VideoProcessingContext {
  final String userId;
  final String deviceId;
  final bool isAuthenticated;
  final String? userDisplayName;

  VideoProcessingContext({
    required this.userId,
    required this.deviceId,
    required this.isAuthenticated,
    this.userDisplayName,
  });

  @override
  String toString() {
    return 'VideoProcessingContext(userId: $userId, deviceId: $deviceId, isAuthenticated: $isAuthenticated, userDisplayName: $userDisplayName)';
  }
}
