import 'package:flutter/material.dart';

import '../models/user_profile_model.dart';
import '../services/account_service.dart';

class AccountController extends ChangeNotifier {
  AccountController({required AccountService accountService})
    : _accountService = accountService;

  final AccountService _accountService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Stream<List<UserProfileModel>> streamAccounts() =>
      _accountService.streamAccounts();

  Future<bool> updateRole({required String uid, required UserRole role}) {
    return _runGuarded(() {
      return _accountService.updateRole(uid: uid, role: role);
    });
  }

  Future<bool> updateStatus({required String uid, required bool isActive}) {
    return _runGuarded(() {
      return _accountService.updateStatus(uid: uid, isActive: isActive);
    });
  }

  Future<bool> deleteAccountProfile(String uid) {
    return _runGuarded(() {
      return _accountService.deleteAccountProfile(uid);
    });
  }

  Future<bool> _runGuarded(Future<void> Function() task) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await task();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to update accounts. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
