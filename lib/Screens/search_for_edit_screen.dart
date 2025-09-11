
import 'package:flutter/material.dart';
import 'package:my_app_1/models/models.dart';      // Đường dẫn đến NhanVien model
import 'package:my_app_1/utils/database_helper.dart';
import 'package:my_app_1/widgets/buildTextField_widget.dart';
import 'package:my_app_1/utils/ui_helpers.dart';
import 'package:my_app_1/screens/edit_staff_screen.dart'; // Import EditStaffScreen

class SearchForEditScreen extends StatefulWidget {
  const SearchForEditScreen({Key? key}) : super(key: key);

  @override
  _SearchForEditScreenState createState() => _SearchForEditScreenState();
}

class _SearchForEditScreenState extends State<SearchForEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _sbdCtrl = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  NhanVien? nvCanSua; // Không cần lưu trữ ở state nữa nếu chỉ dùng tạm thời trong hàm

  @override
  void dispose() {
    _sbdCtrl.dispose();
    super.dispose();
  }

  Future<void> _timVaChuyenDenManHinhSua() async {
    // Validate form trước
    if (!(_formKey.currentState?.validate() ?? false)) {
      //buildTextField đã xử lý isRequired, nhưng bạn có thể thêm validate chung ở đây nếu cần
      showSafeSnackBar(context, "Vui lòng nhập SBD cần tìm.", isError: true);
      return;
    }

    final sbd = _sbdCtrl.text.trim();
    NhanVien? nvTimThay; // Khai báo biến để lưu kết quả tìm kiếm

    try {
      nvTimThay = await _dbHelper.getNhanVienBySbd(sbd);
    } catch (e) {
      print("SEARCH_EDIT_ERROR: Lỗi khi tìm kiếm SBD '$sbd': $e");
      if (mounted) { // Kiểm tra mounted trước khi dùng context
        showSafeSnackBar(
            context, "Lỗi hệ thống khi tìm kiếm SBD. Vui lòng thử lại.",
            isError: true);
      }
      return; // Dừng hàm nếu có lỗi
    }

    if (!mounted) return; // Kiểm tra lại sau await

    if (nvTimThay != null) {
      // Tìm thấy nhân viên, điều hướng đến màn hình EditStaffScreen và truyền nhân viên đó
      // Đồng thời chờ kết quả trả về (true nếu có thay đổi và cần refresh màn hình danh sách)
      // EditStaffScreen yêu cầu NhanVien (non-nullable)
      // Vì nvTimThay là NhanVien? và chúng ta đã kiểm tra != null,
      // nên có thể truyền nvTimThay trực tiếp hoặc dùng nvTimThay! (nếu EditStaffScreen yêu cầu NhanVien)
      final bool? result = await Navigator.push<bool>(//Chờ kết quả trả về (result).
        context,
        MaterialPageRoute(
          builder: (_) => EditStaffScreen(nhanVien: nvTimThay!),
        ),
      );

// Nếu EditStaffScreen trả về true (đã cập nhật)
      if (result == true && mounted) {
        // Cách 2: Giữ người dùng ở lại SearchForEditScreen,
        // chỉ báo snackbar và cho phép họ tìm nhân viên khác
        _sbdCtrl.clear();
        showSafeSnackBar(
            context, "Nhân viên đã được cập nhật. Bạn có thể tìm NV khác.");
      }
    }
  }

  @override
  Widget build(BuildContext context) { // context được định nghĩa ở đây cho build method
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tìm & Chỉnh Sửa Nhân Viên"),
        backgroundColor: Colors.orange.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Nhập Số Báo Danh (SBD) của nhân viên bạn muốn chỉnh sửa thông tin.",
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              buildTextField(
                context: context, // Truyền context vào đây
                label: "Số Báo Danh (SBD)",
                controller: _sbdCtrl,
                inputType: InputType.textAndNumber, // Hoặc InputType.text tùy bạn muốn cho phép ký tự nào
                prefixIcon: Icons.badge_outlined,
                isRequired: true,
                fieldType: FormFieldType.sbd,
                // isRequired đã được xử lý trong buildTextField (nếu isRequired = true)
                // validator của buildTextField sẽ kiểm tra nếu trường này rỗng
              ),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                icon: const Icon(Icons.search_outlined),
                label: const Text("Tìm và Chỉnh Sửa"),
                onPressed: _timVaChuyenDenManHinhSua,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

