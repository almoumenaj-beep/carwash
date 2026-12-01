import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_request.dart';
import '../domain/home_dashboard.dart';

final homeDashboardRepositoryProvider = Provider<HomeDashboardRepository>(
  (ref) => HomeDashboardRepository(ref.watch(dioProvider)),
);

/// The home screen's summary at a branch; null means every branch the user works in.
final homeDashboardProvider = FutureProvider.autoDispose.family<HomeDashboard, String?>(
  (ref, branchId) => ref.watch(homeDashboardRepositoryProvider).get(branchId: branchId),
);

class HomeDashboardRepository {
  HomeDashboardRepository(this._dio);

  final Dio _dio;

  Future<HomeDashboard> get({String? branchId}) async {
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>('/dashboard', queryParameters: {'branch_id': ?branchId}),
    );
    return HomeDashboard.fromJson(unwrapData(response));
  }
}
