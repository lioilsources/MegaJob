import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;
import 'package:uuid/uuid.dart';

import 'config.dart';
import 'repository.dart';
import 'session.dart';

/// What the customer side of the app reads (role zákazník, plan 10): their
/// jobs, the days on them, the outline and their notifications. Times only,
/// never a place (A8). Tests use a fake.
abstract class CustomerRepository {
  Future<List<api.CustomerProject>> projects();
  Future<List<api.CustomerShift>> shifts(String projectId);
  Future<List<api.OutlineNode>> outline(String projectId);
  Future<Uint8List> photo(String projectId, String mediaId);
  Future<List<api.Notification>> notifications();
  Future<void> markRead(DateTime upTo);
}

class ApiCustomerRepository implements CustomerRepository {
  ApiCustomerRepository(this.client);

  final api.ApiClient client;
  static const _uuid = Uuid();

  Future<T> _call<T>(Future<T?> Function() fn) async {
    try {
      final v = await fn();
      if (v == null) throw AppError(500, 'internal');
      return v;
    } catch (e) {
      throw AppError.from(e);
    }
  }

  @override
  Future<List<api.CustomerProject>> projects() => _call(() => api.CustomerApi(client).listMyProjects());

  @override
  Future<List<api.CustomerShift>> shifts(String projectId) =>
      _call(() => api.CustomerApi(client).listMyProjectShifts(projectId));

  @override
  Future<List<api.OutlineNode>> outline(String projectId) => _call(() => api.CustomerApi(client).getMyOutline(projectId));

  @override
  Future<Uint8List> photo(String projectId, String mediaId) => _call(() async {
        final res = await api.CustomerApi(client).getMyProjectPhotoWithHttpInfo(projectId, mediaId);
        if (res.statusCode >= 400) throw api.ApiException(res.statusCode, res.body);
        return res.bodyBytes;
      });

  @override
  Future<List<api.Notification>> notifications() => _call(() => api.MeApi(client).listNotifications());

  @override
  Future<void> markRead(DateTime upTo) async {
    try {
      await api.MeApi(client).markNotificationsRead(_uuid.v4(), api.MarkNotificationsReadRequest(upTo: upTo.toUtc()));
    } catch (e) {
      throw AppError.from(e);
    }
  }
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final token = ref.watch(authSessionProvider);
  final auth = api.HttpBearerAuth();
  if (token != null) auth.accessToken = token;
  return ApiCustomerRepository(api.ApiClient(basePath: ref.watch(apiBaseUrlProvider), authentication: auth));
});

final myProjectsProvider = FutureProvider<List<api.CustomerProject>>((ref) => ref.watch(customerRepositoryProvider).projects());

final projectShiftsProvider = FutureProvider.family<List<api.CustomerShift>, String>(
    (ref, id) => ref.watch(customerRepositoryProvider).shifts(id));

final projectOutlineProvider =
    FutureProvider.family<List<api.OutlineNode>, String>((ref, id) => ref.watch(customerRepositoryProvider).outline(id));

final photoProvider = FutureProvider.family<Uint8List, (String, String)>(
    (ref, key) => ref.watch(customerRepositoryProvider).photo(key.$1, key.$2));

final notificationsProvider =
    FutureProvider<List<api.Notification>>((ref) => ref.watch(customerRepositoryProvider).notifications());
