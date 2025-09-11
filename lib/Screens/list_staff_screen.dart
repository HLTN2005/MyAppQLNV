
import 'package:flutter/material.dart';
import 'package:my_app_1/models/models.dart';      // Đường dẫn đến NhanVien model
import 'package:my_app_1/utils/database_helper.dart';
import 'package:my_app_1/screens/add_staff_screen.dart'; // Màn hình thêm nhân viên
import 'package:my_app_1/screens/edit_staff_screen.dart'; // Màn hình sửa nhân viên
import 'package:my_app_1/utils/ui_helpers.dart';     // Cho showSafeSnackBar (nếu bạn có)

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({Key? key}) : super(key: key);

  @override
  _StaffListScreenState createState() => _StaffListScreenState();
  // Tách phần UI tĩnh (class StaffListScreen) và phần state động (_StaffListScreenState).
  // Đây là mô hình chuẩn Flutter:
  // Widget chứa "khung".
  // State chứa "dữ liệu & logic".
}

class _StaffListScreenState extends State<StaffListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();//→ đối tượng duy nhất để làm việc với DB.
  List<NhanVien> _danhSachNhanVien = [];
  bool _isLoading = true;//→ flag để biết đang tải dữ liệu.
  // cho phép bạn hiện CircularProgressIndicator khi đang load

  @override
  void initState() //chạy duy nhất 1 lần khi widget được tạo ra.
   {
    super.initState();
    _loadNhanViens();
  }//Tự động tải danh sách nhân viên lúc vào màn hình.
  //Người dùng không phải nhấn nút gì để load.

  Future<void> _loadNhanViens() async {
    //Future<void> → vì thao tác DB là bất đồng bộ (async).
    //Dùng async/await vì truy xuất DB là bất đồng bộ.

    setState(() {//setState() để update UI mỗi khi dữ liệu thay đổi.
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getDanhSachNhanVien(); // Gọi hàm lấy danh sách từ DB
      setState(() {
        _danhSachNhanVien = data;
        _isLoading = false;
      });
      print("STAFF_LIST_SCREEN: Đã tải ${_danhSachNhanVien.length} nhân viên.");
      if (_danhSachNhanVien.isNotEmpty) {
        // In ra để kiểm tra
        _danhSachNhanVien.forEach((nv) => print("SBD: ${nv.sbd}, Tên: ${nv.hoTen}"));
      }
    } catch (e) {
      print("STAFF_LIST_SCREEN: Lỗi khi tải danh sách nhân viên: $e");
      setState(() {
        _isLoading = false;
      });
      if (mounted) {//kiểm tra widget còn tồn tại hay không (tránh crash nếu user đã rời màn hình).
        showSafeSnackBar(context, "Lỗi khi tải danh sách: $e", isError: true);
      }
    }
  }

  Future<void> _navigateToAddStaffScreen() async {
    final bool? refreshNeeded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => NhapThongTinNhanVienScreen()), // Đảm bảo tên này đúng
    );

    if (refreshNeeded == true && mounted) {
      _loadNhanViens(); // Tải lại danh sách nếu có thay đổi từ màn hình Add
    }
  }

  Future<void> _navigateToEditStaffScreen(NhanVien nhanVien) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditStaffScreen(nhanVien: nhanVien),
      ),
    );

    if (result == true && mounted) {//Nếu màn hình con trả true → có thay đổi → tải lại danh sách.
      _loadNhanViens();
    }
  }

  Future<void> _deleteNhanVien(String sbd, String tenNv) async {
    // Xác nhận trước khi xóa (nên có)
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {//callback để Flutter dựng widget con, có context riêng.
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc chắn muốn xóa nhân viên "$tenNv" (SBD: $sbd)?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('HỦY'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('XÓA'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await _dbHelper.deleteNhanVien(sbd);
        if (mounted) {
          showSafeSnackBar(context, 'Đã xóa nhân viên "$tenNv"');
          _loadNhanViens(); // Tải lại danh sách
        }
      } catch (e) {
        print("STAFF_LIST_SCREEN: Lỗi khi xóa nhân viên SBD $sbd: $e");
        if (mounted) {
          showSafeSnackBar(context, "Lỗi khi xóa nhân viên: $e", isError: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Danh Sách Nhân Viên"),
        backgroundColor: Colors.blue.shade700, // Hoặc màu bạn muốn
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadNhanViens,
            tooltip: "Tải lại danh sách",//chú thích nhỏ hiện ra khi bạn giữ lâu hoặc hover chuột vào widget.
          )
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddStaffScreen,
        tooltip: 'Thêm Nhân Viên Mới',
        child: const Icon(Icons.add),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_danhSachNhanVien.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                "Không có nhân viên nào trong danh sách.",
                style: TextStyle(fontSize: 18, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: Icon(Icons.add),
                label: Text("Thêm Nhân Viên Mới"),
                onPressed: _navigateToAddStaffScreen,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white
                ),
              )
            ],
          ),
        ),
      );
    }

    // Nếu có dữ liệu, hiển thị ListView
    return RefreshIndicator(
      onRefresh: _loadNhanViens, // Cho phép kéo để làm mới
      child: ListView.builder(
        itemCount: _danhSachNhanVien.length,
        itemBuilder: (context, index) {
          final nhanVien = _danhSachNhanVien[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: Text(
                  nhanVien.hoTen.isNotEmpty ? nhanVien.hoTen[0].toUpperCase() : "?",
                  style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(nhanVien.hoTen, style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                "SBD: ${nhanVien.sbd}\n"
                    "Tuổi: ${nhanVien.tuoi} - Lương: ${nhanVien.luongCB.toStringAsFixed(0)}",
              ),
              isThreeLine: true, // Cho phép subtitle có 2 dòng
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: Colors.orange.shade700),
                    onPressed: () => _navigateToEditStaffScreen(nhanVien),
                    tooltip: "Sửa",
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                    onPressed: () => _deleteNhanVien(nhanVien.sbd, nhanVien.hoTen),
                    tooltip: "Xóa",
                  ),
                ],
              ),
              onTap: () {
                // Có thể xem chi tiết hoặc điều hướng đến sửa cũng được
                _navigateToEditStaffScreen(nhanVien);
              },
            ),
          );
        },
      ),
    );
  }
}

//await → khi bạn cần chờ kết quả user chọn (Dialog, Navigator).
// context → vị trí của widget trong UI tree, cần cho Navigator, SnackBar, Dialog.
// builder → callback để Flutter dựng widget con, có context riêng.
