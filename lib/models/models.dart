class NhanVien {
  final String sbd;
  final String hoTen;
  final int tuoi;
  final String loai;
  final double luongCB;

  NhanVien({
    required this.sbd,
    required this.hoTen,
    required this.tuoi,
    required this.loai,
    required this.luongCB,
  });

  Map<String, dynamic> toMap() {// //toMap() → chuyển NhanVien thành Map<String, dynamic> để lưu vào database SQLite.
    return {
      'sbd': sbd,
      'hoTen': hoTen,
      'tuoi': tuoi,
      'loai': loai,
      'luongCB': luongCB,
    };
  }

  factory NhanVien.fromMap(Map<String, dynamic> map) {//factory constructor → tạo ra object từ một Map
    print("NHANVIEN_FROMMAP (NON-NULLABLE): Đang xử lý map: $map");
    try {
      // Nếu cột trong DB là NOT NULL, việc ép kiểu trực tiếp sẽ an toàn.
      // Nếu DB VẪN CÓ THỂ trả về NULL cho các cột này (dù bạn đã đặt NOT NULL trong CREATE TABLE),
      // thì code này SẼ CRASH. Điều này không nên xảy ra với DB được tạo đúng.
      return NhanVien(
        sbd: map['sbd'] as String,
        hoTen: map['hoTen'] as String,
        tuoi: map['tuoi'] as int,       // Ép kiểu trực tiếp sang int
        loai: map['loai'] as String,   // Ép kiểu trực tiếp sang String
          luongCB: (map['luongCB'] as num).toDouble(), //SQLite có thể lưu lương là int hoặc double
        //dùng .toDouble(), dù DB trả về 5000 (int) hay 5000.0 (double) đều convert được.
      );
    } catch (e, stackTrace) {
      print("NHANVIEN_FROMMAP_ERROR (NON-NULLABLE): Lỗi khi parse map $map - LỖI: $e");
      print("NHANVIEN_FROMMAP_STACKTRACE (NON-NULLABLE): $stackTrace");
      // Nếu bạn muốn ứng dụng không crash hoàn toàn ở đây khi có dữ liệu DB không mong muốn,
      // bạn có thể throw một custom exception và bắt nó ở tầng gọi,
      // hoặc trả về một giá trị default không hợp lệ để xử lý ở UI (không khuyến khích).
      // Tốt nhất là đảm bảo DB luôn tuân thủ NOT NULL.
      rethrow;
    }
  }

  @override
  String toString() {//giúp in object ra console dễ đọc.
    return 'NhanVien{sbd: $sbd, hoTen: $hoTen, tuoi: $tuoi, loai: $loai, luongCB: $luongCB}';
  }
}

//Đây là cách 2 chiều dữ liệu với DB:
// toMap() → từ Object → Map (lưu DB).
// fromMap() → từ Map (truy vấn DB) → Object.


//toMap/fromMap → chuẩn hóa giao tiếp với SQLite.
// factory constructor + ép kiểu an toàn → tránh crash khi SQLite trả về int/double lẫn lộn.
// toString() → debug dễ dàng hơn.

//Map<String, dynamic>
// Key (String): tên cột trong bảng (ví dụ "sbd", "hoTen", "tuoi" …).
// Value (dynamic): giá trị của từng cột (có thể là String, int, double …).
