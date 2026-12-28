import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/principal.dart';
import '../api/api_client.dart';
import '../storage/secure_storage.dart';

enum SessionStatus { unknown, unauthenticated, authenticated }

class SessionState {
  const SessionState({
    required this.status,
    this.principal,
  });

  final SessionStatus status;
  final SessionPrincipal? principal;

  bool get isAuthenticated => status == SessionStatus.authenticated;
}

class SessionNotifier extends AsyncNotifier<SessionState> {
  static const _tokenKey = 'api_token';
  static const _principalKey = 'api_principal_json';

  @override
  Future<SessionState> build() async {
    final storage = ref.read(secureStorageProvider);
    final token = await storage.read(key: _tokenKey);
    final principalJson = await storage.read(key: _principalKey);

    if (token == null || principalJson == null) {
      return const SessionState(status: SessionStatus.unauthenticated);
    }

    ref.read(authTokenProvider.notifier).state = token;

    // Validate the stored token against the backend.
    try {
      final response = await ref.read(dioProvider).get('/auth/me');
      final data = response.data as Map<String, dynamic>;
      final type = data['type'] as String? ?? 'member';
      final principal = SessionPrincipal(
        type: type,
        user: data['user'] != null ? StaffUser.fromJson(data['user']) : null,
        member: data['member'] != null
            ? MemberProfile.fromJson(data['member'])
            : null,
      );
      await _persist(principal);
      return SessionState(status: SessionStatus.authenticated, principal: principal);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        await _clear();
        return const SessionState(status: SessionStatus.unauthenticated);
      }
      // Offline or server error: keep the cached session, the API layer will
      // surface errors on the next real request.
      final principal = SessionPrincipal.fromJson(
        jsonDecode(principalJson) as Map<String, dynamic>,
      );
      return SessionState(status: SessionStatus.authenticated, principal: principal);
    }
  }

  Future<void> _persist(SessionPrincipal principal) async {
    final storage = ref.read(secureStorageProvider);
    await storage.write(key: _principalKey, value: jsonEncode(principal.toJson()));
  }

  Future<void> _clear() async {
    final storage = ref.read(secureStorageProvider);
    await storage.delete(key: _tokenKey);
    await storage.delete(key: _principalKey);
    ref.read(authTokenProvider.notifier).state = null;
  }

  Future<SessionPrincipal> _completeLogin(Map<String, dynamic> data) async {
    final token = data['token'] as String;
    final storage = ref.read(secureStorageProvider);
    await storage.write(key: _tokenKey, value: token);
    ref.read(authTokenProvider.notifier).state = token;

    final principal = SessionPrincipal(
      type: data['type'] as String? ?? 'member',
      user: data['user'] != null ? StaffUser.fromJson(data['user']) : null,
      member: data['member'] != null
          ? MemberProfile.fromJson(data['member'])
          : null,
    );
    await _persist(principal);

    state = AsyncData(SessionState(
      status: SessionStatus.authenticated,
      principal: principal,
    ));
    return principal;
  }

  /// Staff sign-in (username + password).
  Future<SessionPrincipal> loginStaff(String username, String password) async {
    final response = await ref.read(dioProvider).post(
      '/auth/staff/login',
      data: {'username': username, 'password': password},
    );
    return _completeLogin(response.data as Map<String, dynamic>);
  }

  /// Member sign-in (member number + PIN).
  Future<SessionPrincipal> loginMember(String memberNo, String pin) async {
    final response = await ref.read(dioProvider).post(
      '/auth/member/login',
      data: {'member_no': memberNo, 'pin': pin},
    );
    return _completeLogin(response.data as Map<String, dynamic>);
  }

  /// First-time member activation: verifies member number + registered phone,
  /// then sets the mobile PIN and signs in.
  Future<SessionPrincipal> activateMember(
    String memberNo,
    String phone,
    String pin,
  ) async {
    final response = await ref.read(dioProvider).post(
      '/auth/member/activate',
      data: {'member_no': memberNo, 'phone': phone, 'pin': pin},
    );
    return _completeLogin(response.data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await ref.read(dioProvider).post('/auth/logout');
    } catch (_) {
      // Token may already be invalid — local sign-out still proceeds.
    }
    await _clear();
    state = const AsyncData(SessionState(status: SessionStatus.unauthenticated));
  }
}

final sessionProvider =
    AsyncNotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);
