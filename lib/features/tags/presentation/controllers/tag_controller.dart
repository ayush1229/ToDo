import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/repository_providers.dart';
import '../../data/models/tag_model.dart';

final tagListProvider = StateNotifierProvider<TagListController, AsyncValue<List<TagModel>>>((ref) {
  return TagListController(ref);
});

class TagListController extends StateNotifier<AsyncValue<List<TagModel>>> {
  final Ref _ref;

  TagListController(this._ref) : super(const AsyncValue.loading()) {
    loadTags();
  }

  Future<void> loadTags() async {
    state = const AsyncValue.loading();
    try {
      final repository = _ref.read(tagRepositoryProvider);
      final tags = await repository.getTags();
      state = AsyncValue.data(tags);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTag(String name, int colorValue) async {
    try {
      final repository = _ref.read(tagRepositoryProvider);
      final newTag = TagModel(name: name, colorValue: colorValue);
      await repository.createTag(newTag);
      await loadTags();
    } catch (e) {
      // Handle error
      print('Error adding tag: $e');
    }
  }

  Future<void> updateTag(TagModel tag) async {
    try {
      final repository = _ref.read(tagRepositoryProvider);
      await repository.updateTag(tag);
      await loadTasks(); // Reload tasks too if they display tag info
      await loadTags();
    } catch (e) {
      print('Error updating tag: $e');
    }
  }

  Future<void> deleteTag(int id) async {
    try {
      final repository = _ref.read(tagRepositoryProvider);
      await repository.deleteTag(id);
      await loadTasks(); // Reload tasks to remove tag links if needed (though DB cascade handles checking, UI needs update)
      await loadTags();
    } catch (e) {
      print('Error deleting tag: $e');
    }
  }
  
  // Helper to refresh tasks when tags change
  Future<void> loadTasks() async {
    // This is optional if we assume tasks will reload themselves or if we use valid streams
    // But for now, we can just let TaskController be refreshed if needed by the UI
  }
}
