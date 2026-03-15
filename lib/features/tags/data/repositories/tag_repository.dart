import 'package:sqflite/sqflite.dart';
import '../models/tag_model.dart';

class TagRepository {
  final Database _db;

  TagRepository(this._db);

  Future<int> createTag(TagModel tag) async {
    return await _db.insert('tags', tag.toMap());
  }

  Future<List<TagModel>> getTags() async {
    final List<Map<String, dynamic>> maps = await _db.query('tags');
    return List.generate(maps.length, (i) {
      return TagModel.fromMap(maps[i]);
    });
  }

  Future<TagModel?> getTag(int id) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'tags',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return TagModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateTag(TagModel tag) async {
    return await _db.update(
      'tags',
      tag.toMap(),
      where: 'id = ?',
      whereArgs: [tag.id],
    );
  }

  Future<int> deleteTag(int id) async {
    return await _db.delete(
      'tags',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
