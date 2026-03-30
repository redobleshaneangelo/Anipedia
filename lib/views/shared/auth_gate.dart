import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../models/user_profile_model.dart';
import '../admin/admin_dashboard_view.dart';
import '../auth/auth_view.dart';
import '../user/user_home_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = context.read<AuthController>();

    return StreamBuilder(
      stream: authController.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingView();
        }

        final user = authSnapshot.data;
        if (user == null) {
          return const AuthView();
        }

        return StreamBuilder<UserProfileModel?>(
          stream: authController.profileStream(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingView();
            }

            final profile = profileSnapshot.data;
            if (profile == null) {
              return const Scaffold(
                body: Center(
                  child: Text('Profile not found. Please sign in again.'),
                ),
              );
            }

            if (!profile.isActive) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                authController.logout();
              });
              return const _LoadingView();
            }

            if (profile.role == UserRole.admin) {
              return AdminDashboardView(profile: profile);
            }

            return UserHomeView(profile: profile);
          },
        );
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
