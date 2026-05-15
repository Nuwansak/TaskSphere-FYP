import 'package:flutter/material.dart';
import '../../domain/entities/user.dart';
import '../../../../core/notifications/push_notification_service.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final PushNotificationService _pushNotificationService =
      PushNotificationService();

  AuthProvider({required AuthRepository authRepository})
      : _authRepository = authRepository {
    _initializeSession();
  }
  
  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  Future<void> _initializeSession() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final currentUser = await _authRepository.getCurrentUser();
      if (currentUser != null) {
        _user = currentUser;
        // DO NOT AWAIT: Let this run in the background so the app starts instantly
        _pushNotificationService.registerForUser(currentUser.id).catchError((e) {
          print('Auth: Background registration failed: $e');
        });
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.login(
        AuthCredentials(email: email, password: password),
      );
      
      if (result.success && result.user != null) {
        _user = result.user;
        _status = AuthStatus.authenticated;
        _pushNotificationService.registerForUser(result.user!.id).catchError((e) => null);
      } else {
        _status = AuthStatus.error;
        _errorMessage = result.errorMessage ?? 'Login failed';
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      if (result.success && result.user != null) {
        _user = result.user;
        _status = AuthStatus.authenticated;
        _pushNotificationService.registerForUser(result.user!.id).catchError((e) => null);
      } else {
        _status = AuthStatus.error;
        _errorMessage = result.errorMessage ?? 'Registration failed';
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> logout() async {
    final currentUserId = _user?.id;
    if (currentUserId != null) {
      await _pushNotificationService.unregisterForUser(currentUserId);
    }
    await _authRepository.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    String? phone,
    String? imageUrl,
  }) async {
    final current = _user;
    if (current == null) return;

    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _authRepository.updateProfile(
        userId: current.id,
        name: name,
        phone: phone,
        imageUrl: imageUrl,
      );
      _user = updated;
      _status = AuthStatus.authenticated;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
