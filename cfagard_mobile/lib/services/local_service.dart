// File: cfagard_mobile/lib/services/local_service.dart
import '../local_db/database_helper.dart';
import '../models/entree_historique.dart';

class LocalService {
  final DatabaseHelper _helper = DatabaseHelper.instance;

  Future<int> sauvegarder(EntreeHistorique entree) async {
    final db = await _helper.database;
    return db.insert(DatabaseHelper.tableHistorique, entree.toMap());
  }

  Future<List<EntreeHistorique>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.tableHistorique,
      orderBy: 'date_sauvegarde DESC',
    );
    return rows.map(EntreeHistorique.fromMap).toList();
  }

  Future<int> supprimer(int id) async {
    final db = await _helper.database;
    return db.delete(
      DatabaseHelper.tableHistorique,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
