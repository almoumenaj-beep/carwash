import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// The version of the server's code, e.g. "1.0.160"; null when it cannot be read.
final appVersionProvider = FutureProvider.autoDispose<String?>((ref) async {
  try {
    final response = await ref.watch(dioProvider).get<Map<String, dynamic>>('/version');
    return (response.data?['data'] as Map<String, dynamic>?)?['version'] as String?;
  } on DioException {
    return null;
  }
});

/// The version in small muted text, for the foot of the sign-in, home and settings screens. Shows nothing until
/// it is known.
class VersionLabel extends ConsumerWidget {
  const VersionLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value;
    if (version == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Center(
      child: Text(
        'v$version',
        textDirection: TextDirection.ltr,
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
