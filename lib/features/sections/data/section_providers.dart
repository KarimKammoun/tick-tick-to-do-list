import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../domain/task_section.dart';
import 'section_repository.dart';

final Provider<SectionRepository> sectionRepositoryProvider =
    Provider<SectionRepository>((Ref ref) {
      return DriftSectionRepository(ref.watch(appDatabaseProvider));
    });

/// Kanban columns of a list, in their display order.
final StreamProviderFamily<List<TaskSection>, String> sectionsProvider =
    StreamProvider.family<List<TaskSection>, String>((Ref ref, String listId) {
      return ref.watch(sectionRepositoryProvider).watchByList(listId);
    });
