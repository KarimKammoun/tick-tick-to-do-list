import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../domain/focus_session.dart';
import 'focus_session_repository.dart';

final Provider<FocusSessionRepository> focusSessionRepositoryProvider =
    Provider<FocusSessionRepository>((Ref ref) {
      return DriftFocusSessionRepository(ref.watch(appDatabaseProvider));
    });

/// Every recorded session, most recent first.
final StreamProvider<List<FocusSession>> focusSessionsProvider =
    StreamProvider<List<FocusSession>>(
      (Ref ref) => ref.watch(focusSessionRepositoryProvider).watchAll(),
    );
