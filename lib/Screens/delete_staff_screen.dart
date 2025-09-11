
import 'package:flutter/material.dart';
import 'package:my_app_1/models/models.dart';
import 'package:my_app_1/utils/database_helper.dart';
import 'package:my_app_1/widgets/buildTextField_widget.dart';
import 'package:my_app_1/utils/ui_helpers.dart';

import '../models/models.dart'; // Giả sử bạn có file này

class XoaNhanVienScreen extends StatefulWidget {
  const XoaNhanVienScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => XoaNhanVienScreenState();
}

class XoaNhanVienScreenState extends State<XoaNhanVienScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _sbdCtrl = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void dispose() {
    _sbdCtrl.dispose();
    super.dispose();
  }

  Future<void> _xoaNhanVienTheoForm() async {
    if (!(_formKey.currentState?.validate() ?? false))
    //_formKey.currentState:
      // Lấy ra đối tượng FormState hiện tại.
      // Nếu Form chưa được render hoặc bị huỷ → giá trị có thể là null.
      // .validate():
      // Hàm của FormState.
      // Nó sẽ chạy qua tất cả các TextFormField/FormField trong Form.
      // Với mỗi field, nó gọi validator.
      // Nếu tất cả validator trả về null → nghĩa là hợp lệ → validate() trả về true.
      // Nếu có ít nhất 1 validator trả về chuỗi lỗi → validate() trả về false.
      // ?. (toán tử null-safe):
      // Nếu currentState là null → không gọi .validate() mà trả về null luôn.
      // ?? false (toán tử gán mặc định):
      // Nếu kết quả trước đó là null → thay bằng false.
    {
      showSafeSnackBar(context, "Vui lòng nhập SBD của nhân viên cần xóa.", isError: true);
      return;
    }

    final sbd = _sbdCtrl.text.trim();//Lấy text trong ô nhập, xoá khoảng trắng 2 đầu
    NhanVien? nvToDelete;

    try {
      nvToDelete = await _dbHelper.getNhanVienBySbd(sbd);
    } catch (e) {
      print("DELETE_STAFF_ERROR: Lỗi khi kiểm tra SBD '$sbd': $e");
      if (mounted) showSafeSnackBar(context, 'Lỗi hệ thống khi kiểm tra SBD. Vui lòng thử lại.', isError: true);
      return;
    }

    if (!mounted) return;

    if (nvToDelete == null) {
      showSafeSnackBar(context, 'SBD "$sbd" không tồn tại trong cơ sở dữ liệu.');
      return;
    }

    final xacNhan = await showSafeConfirmDialog(
      context: context,
      title: "Xác nhận xóa",
      content: "Bạn có chắc chắn muốn xóa nhân viên:\nSBD: $sbd\nHọ tên: ${nvToDelete.hoTen}?",
      isDestructiveAction: true,
    );

    if (!mounted) return;
    if (xacNhan != true) return;

    try {
      final int rowsAffected = await _dbHelper.deleteNhanVien(sbd);
      if (!mounted) return;

      if (rowsAffected > 0) {
        showSafeSnackBar(context, "Đã xóa nhân viên SBD: $sbd");
        _formKey.currentState?.reset();
        _sbdCtrl.clear();
      } else {
        showSafeSnackBar(context, 'Không thể xóa SBD "$sbd" hoặc SBD không tồn tại.');
      }
    } catch (e) {
      print("DELETE_STAFF_ERROR: Lỗi khi xóa nhân viên '$sbd': $e");
      if (mounted) showSafeSnackBar(context, 'Lỗi khi xóa nhân viên. Chi tiết: $e', isError: true);
    }
  }

  Future<void> _xoaTatCaNhanVien() async {
    List<NhanVien> currentStaff = [];
    try {
      currentStaff = await _dbHelper.getDanhSachNhanVien();
    } catch (e) {
      print("DELETE_STAFF_ERROR: Lỗi khi tải danh sách để xóa tất cả: $e");
      if (mounted) showSafeSnackBar(context, 'Lỗi hệ thống khi kiểm tra dữ liệu. Vui lòng thử lại.', isError: true);
      return;
    }

    if (!mounted) return;

    if (currentStaff.isEmpty) {
      showSafeSnackBar(context, "Danh sách nhân viên hiện đang trống. Không có gì để xóa.");
      return;
    }

    final xacNhanXoaHet = await showSafeConfirmDialog(
      context: context,
      title: "Xác nhận XÓA TOÀN BỘ",
      content: "Bạn có chắc chắn muốn xóa TOÀN BỘ (${currentStaff.length} nhân viên) dữ liệu không? \nHành động này KHÔNG THỂ hoàn tác.",
      isDestructiveAction: true,
      confirmText: "ĐỒNG Ý XÓA HẾT",
    );

    if (!mounted) return;
    if (xacNhanXoaHet != true) return;

    // 3. Thực hiện xóa tất cả nhân viên khỏi cơ sở dữ liệu
    try { // Khối try
      await _dbHelper.deleteAllNhanVien();
      if (!mounted) return; // Kiểm tra lại sau await
      showSafeSnackBar(context, "Đã xóa toàn bộ dữ liệu nhân viên thành công.");
      _sbdCtrl.clear(); // Cũng xóa text trong ô SBD nếu có
    } catch (e) { // **THÊM KHỐI CATCH Ở ĐÂY**
      print("DELETE_STAFF_ERROR: Lỗi khi xóa tất cả nhân viên: $e");
      if (mounted) {
        showSafeSnackBar(context, "Đã xảy ra lỗi khi xóa toàn bộ dữ liệu. Chi tiết: $e", isError: true);
      }
    }
  } // Kết thúc hàm _xoaTatCaNhanVien

  // **HÀM BUILD ĐƯỢC DI CHUYỂN RA NGOÀI VÀ IMPLEMENT Ở ĐÂY**
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Xoá Dữ Liệu Nhân Viên"),
        backgroundColor: Colors.red.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView( // Sử dụng ListView để tránh overflow nếu nội dung nhiều
            children: [
              buildTextField(
                context: context,
                label: "Nhập SBD nhân viên cần xóa",
                controller: _sbdCtrl,
                inputType: InputType.textAndNumber, // Hoặc InputType.text tùy theo định dạng SBD
                prefixIcon: Icons.badge_outlined,
                isRequired: true,
                fieldType: FormFieldType.sbd,
                // isRequired đã được xử lý trong buildTextField
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.delete_forever_outlined),
                label: const Text("Xóa Nhân Viên Theo SBD"),
                onPressed: _xoaNhanVienTheoForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 40),
              const Divider(thickness: 1, height: 40),
              const SizedBox(height: 20),
              Text(
                "Hành động nguy hiểm:",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red.shade900),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
                label: const Text("Xóa Toàn Bộ Dữ Liệu Nhân Viên"),
                onPressed: _xoaTatCaNhanVien,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade900, // Màu đậm hơn để cảnh báo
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
} // Kết thúc class XoaNhanVienScreenState
