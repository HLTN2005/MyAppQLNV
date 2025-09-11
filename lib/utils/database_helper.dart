
import 'dart:async';//cung cấp Future, async/await. Vì mọi thao tác DB đều bất đồng bộ
import 'dart:io';//để thao tác với thư mục / file trên thiết bị.

import 'package:path/path.dart';//giúp nối đường dẫn an toàn (join()).
import 'package:path_provider/path_provider.dart';//lấy đường dẫn thư mục app (nơi lưu DB).
import 'package:sqflite/sqflite.dart';//
// Đảm bảo đường dẫn này đúng tới model của bạn
import 'package:my_app_1/models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();//tạo duy nhất một đối tượng.
  factory DatabaseHelper() => _instance;//ở bất cứ đâu cũng nhận cùng 1 instance.
  DatabaseHelper._internal();
  //Giúp bạn không tạo nhiều kết nối DB gây lỗi.

  static Database? _database;//cache kết nối SQLite
  static const String tableName = 'nhanvien';//tên bảng. Dùng để dễ đổi, thay vì viết "nhanvien" nhiều chỗ.
  static const String dbName = 'nhanvien_app_v3.db'; // Thay đổi tên DB để chắc chắn tạo mới,tên file DB được lưu trong bộ nhớ app.

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
    //Nếu DB đã mở (_database != null) thì trả luôn.
    // Nếu chưa, gọi _initDatabase() để mở.
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();//getApplicationDocumentsDirectory() lấy thư mục riêng của app
    String path = join(documentsDirectory.path, dbName);//join() →ghép đường dẫn với tên file DB.
    print("DB_PATH: $path"); // Log đường dẫn DB
    return await openDatabase(//(Tuỳ chọn) Thêm onConfigure để mở foreign keys (thói quen tốt):
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,//callback khi DB chưa tồn tại.
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print("DATABASE_HELPER: Đang tạo bảng $tableName (ALL NOT NULL)...");
    await db.execute('''
      CREATE TABLE $tableName(
        sbd TEXT PRIMARY KEY,     -- sbd đã là PRIMARY KEY nên mặc định là NOT NULL
        hoTen TEXT NOT NULL,
        tuoi INTEGER NOT NULL,    -- Thêm NOT NULL
        loai TEXT NOT NULL,       -- Thêm NOT NULL
        luongCB REAL NOT NULL     -- Thêm NOT NULL
      )
    ''');
    print("DATABASE_HELPER: Đã tạo bảng $tableName (ALL NOT NULL) thành công.");
  }

  Future<void> insertNhanVien(NhanVien nv) async {
    final db = await database;
    try {
      print("DB_HELPER_INSERT: Chuẩn bị chèn: ${nv.toMap()}");
      await db.insert(
        tableName,
        nv.toMap(),//Gọi toMap từ models
        // Nếu muốn báo lỗi khi SBD trùng, dùng ConflictAlgorithm.fail
        // Nếu muốn ghi đè, dùng ConflictAlgorithm.replace (nhưng bạn đã kiểm tra trùng ở UI)
        conflictAlgorithm: ConflictAlgorithm.fail,//nếu sbd trùng thì báo lỗi
      );
      print("DB_HELPER_INSERT: Đã chèn thành công SBD ${nv.sbd}");
    } catch (e) {
      print("DB_HELPER_ERROR: Lỗi khi chèn nhân viên SBD ${nv.sbd}: $e");
      rethrow;
    }
  }

  Future<List<NhanVien>> getDanhSachNhanVien() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableName, orderBy: 'hoTen ASC');

    if (maps.isEmpty) {
      return [];
    }
    return List.generate(maps.length, (i) {
      return NhanVien.fromMap(maps[i]);// Gọi hàm lấy dữ liệu DB từ models
    });
    //db.query → lấy tất cả nhân viên.
    // orderBy: 'hoTen ASC' → sắp xếp theo họ tên.
    // maps → danh sách các Map<String, dynamic>.
    // NhanVien.fromMap(maps[i]) → biến map thành object NhanVien.
  }

  Future<NhanVien?> getNhanVienBySbd(String sbd) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'sbd = ?',
      whereArgs: [sbd],
    );//where: 'sbd = ?' + whereArgs: [sbd] → tránh SQL injection.

    if (maps.isNotEmpty) {
      return NhanVien.fromMap(maps.first);
    }
    return null;//Trả về null nếu không tìm thấy.
  }

  Future<int> updateNhanVien(NhanVien nv) async {
    final db = await database;
    try {
      print("DB_HELPER_UPDATE: Chuẩn bị cập nhật: ${nv.toMap()}");
      int count = await db.update(
        tableName,
        nv.toMap(),
        where: 'sbd = ?',
        whereArgs: [nv.sbd],
        //? là placeholder (giữ chỗ).
        // whereArgs: [sbd] sẽ gắn giá trị an toàn vào ?.
        // SQLite sẽ escape (làm sạch dữ liệu) nên hacker không thể chèn code SQL.
      );
      print("DB_HELPER_UPDATE: Đã cập nhật $count dòng cho SBD ${nv.sbd}");
      return count;
    } catch (e) {
      print("DB_HELPER_ERROR: Lỗi khi cập nhật nhân viên SBD ${nv.sbd}: $e");
      rethrow;
    }
  }

  Future<int> deleteNhanVien(String sbd) async {
    final db = await database;
    try {
      print("DB_HELPER_DELETE: Chuẩn bị xóa SBD $sbd");
      int count = await db.delete(
        tableName,
        where: 'sbd = ?',
        whereArgs: [sbd],
      );
      print("DB_HELPER_DELETE: Đã xóa $count dòng cho SBD $sbd");
      return count;
    } catch (e) {
      print("DB_HELPER_ERROR: Lỗi khi xóa nhân viên SBD $sbd: $e");
      rethrow;
    }
  }

  Future<int> deleteAllNhanVien() async {
    final db = await database;
    try {
      print("DB_HELPER_DELETE_ALL: Chuẩn bị xóa tất cả nhân viên");
      int count = await db.delete(tableName);
      print("DB_HELPER_DELETE_ALL: Đã xóa $count dòng.");
      return count;
    } catch (e) {
      print("DB_HELPER_ERROR: Lỗi khi xóa tất cả nhân viên: $e");
      rethrow;
    }
  }

  Future<void> close() async {
    final db = _database; // Không dùng await database để tránh tạo mới nếu đã null
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
      print("DB_HELPER: Database closed.");
    }
  }
}
//Insert/Update cần toMap.
// Select cần fromMap.
// Delete chỉ cần ID (khóa chính).
