// lib/screens/add_staff_screen.dart
import 'package:flutter/material.dart';
// !!! THAY 'my_app_1' BẰNG TÊN PACKAGE THỰC TẾ CỦA BẠN !!!
import 'package:my_app_1/models/models.dart';
import 'package:my_app_1/utils/database_helper.dart';
import 'package:my_app_1/widgets/buildTextField_widget.dart';
import 'package:my_app_1/utils/ui_helpers.dart';

// Đổi tên class nếu bạn muốn, ví dụ AddStaffScreen
class NhapThongTinNhanVienScreen extends StatefulWidget {
  const NhapThongTinNhanVienScreen({Key? key}) : super(key: key);

  @override
  _NhapThongTinNhanVienScreenState createState() =>
      _NhapThongTinNhanVienScreenState();
}

class _NhapThongTinNhanVienScreenState
    extends State<NhapThongTinNhanVienScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _sbdCtrl = TextEditingController();
  final TextEditingController _hoTenCtrl = TextEditingController();
  final TextEditingController _tuoiCtrl = TextEditingController();
  final TextEditingController _loaiCtrl = TextEditingController();
  final TextEditingController _luongCBCtrl = TextEditingController();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void dispose() {//giải phóng bộ nhớ
    _sbdCtrl.dispose();
    _hoTenCtrl.dispose();
    _tuoiCtrl.dispose();
    _loaiCtrl.dispose();
    _luongCBCtrl.dispose();
    super.dispose();
  }

  Future<void> _themNhanVien() async {
    // 1. Validate Form: Kiểm tra xem tất cả các trường có hợp lệ không
    if (!(_formKey.currentState?.validate() ?? false)) {
      showSafeSnackBar(context, "Vui lòng điền đầy đủ và đúng thông tin các trường bắt buộc.", isError: true);
      return;
    }

    // 2. Kiểm tra SBD trùng lặp
    final sbd = _sbdCtrl.text.trim();
    NhanVien? existingNv;
    try {
      existingNv = await _dbHelper.getNhanVienBySbd(sbd);
    } catch (e) {
      print("ADD_STAFF_ERROR: Lỗi khi kiểm tra SBD '$sbd': $e");
      if (mounted) showSafeSnackBar(context, "Lỗi hệ thống khi kiểm tra SBD. Vui lòng thử lại.", isError: true);
      return;
    }

    if (!mounted) return;

    if (existingNv != null) {
      showSafeSnackBar(context, "Lỗi: SBD '$sbd' đã tồn tại! Vui lòng nhập SBD khác.", isError: true);
      return;
    }

    // 3. Parse và Validate các giá trị số một cách cẩn thận
    final String hoTen = _hoTenCtrl.text.trim(); // Đã được validate rỗng bởi form
    final String loaiNv = _loaiCtrl.text.trim(); // Đã được validate rỗng bởi form

    int? tuoiParsed = int.tryParse(_tuoiCtrl.text.trim());
    if (tuoiParsed == null) {
      showSafeSnackBar(context, "Tuổi nhập không hợp lệ. Vui lòng nhập số.", isError: true);
      return;
    }
    if (tuoiParsed <= 0 || tuoiParsed > 120) { // Thêm validation cụ thể cho tuổi
      showSafeSnackBar(context, "Tuổi phải là số dương và hợp lý (1-120).", isError: true);
      return;
    }

    double? luongCBParsed = double.tryParse(_luongCBCtrl.text.trim());
    if (luongCBParsed == null) {
      showSafeSnackBar(context, "Lương cơ bản nhập không hợp lệ. Vui lòng nhập số.", isError: true);
      return;
    }
    if (luongCBParsed < 0) { // Thêm validation cụ thể cho lương
      showSafeSnackBar(context, "Lương cơ bản phải là số không âm.", isError: true);
      return;
    }


    // 4. Tạo đối tượng NhanVien (NON-NULLABLE)
    // Lúc này, tất cả các giá trị đầu vào cho NhanVien đã được đảm bảo là không null và hợp lệ
    final nv = NhanVien(
      sbd: sbd,
      hoTen: hoTen,
      tuoi: tuoiParsed,       // Truyền giá trị đã parse và validate
      loai: loaiNv,           // Truyền giá trị đã validate
      luongCB: luongCBParsed, // Truyền giá trị đã parse và validate
    );

    // 5. Thực hiện chèn nhân viên vào cơ sở dữ liệu
    try {
      await _dbHelper.insertNhanVien(nv);
      if (!mounted) return;
      showSafeSnackBar(context, "Đã thêm nhân viên SBD: ${nv.sbd} thành công!");

      _formKey.currentState?.reset();
      _sbdCtrl.clear();
      _hoTenCtrl.clear();
      _tuoiCtrl.clear();
      _loaiCtrl.clear();
      _luongCBCtrl.clear();

      // Quan trọng: Pop với giá trị true để báo StaffListScreen cần refresh
      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {
      print("ADD_STAFF_ERROR: Lỗi khi thêm nhân viên SBD '${nv.sbd}': $e");
      if (mounted) showSafeSnackBar(context, "Lỗi khi thêm nhân viên. Chi tiết: $e", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Thêm Nhân Viên Mới"), // Tiêu đề cho màn hình
        backgroundColor: Colors.green, // Bạn có thể chọn màu bạn thích
        // Flutter sẽ tự động thêm nút "Back" ở đây nếu màn hình này không phải là màn hình gốc
        // và có thể quay lại (Navigator.canPop(context) == true)
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              buildTextField(
                context: context,
                label: "Số Báo Danh (SBD)",
                controller: _sbdCtrl,
                inputType: InputType.textAndNumber,
                prefixIcon: Icons.badge_outlined,
                isRequired: true,
                fieldType: FormFieldType.sbd, // <<=== SỬ DỤNG fieldType
              ),
              // SizedBox đã được tích hợp vào Padding của buildTextField
              buildTextField(
                context: context,
                label: "Họ và tên",
                controller: _hoTenCtrl,
                inputType: InputType.text,
                prefixIcon: Icons.person_outline,
                isRequired: true,
                fieldType: FormFieldType.personName, // <<=== SỬ DỤNG fieldType
              ),
              buildTextField(
                context: context,
                label: "Tuổi",
                controller: _tuoiCtrl,
                inputType: InputType.number,
                prefixIcon: Icons.cake_outlined,
                isRequired: true,
                fieldType: FormFieldType.age, // <<=== SỬ DỤNG fieldType
              ),
              buildTextField(
                context: context,
                label: "Loại nhân viên",
                controller: _loaiCtrl,
                inputType: InputType.text,
                prefixIcon: Icons.category_outlined,
                isRequired: true,
                fieldType: FormFieldType.generalText, // Hoặc một type cụ thể nếu có validate
              ),
              buildTextField(
                context: context,
                label: "Lương cơ bản",
                controller: _luongCBCtrl,
                inputType: InputType.numberDecimal,
                prefixIcon: Icons.attach_money_outlined,
                isRequired: true,
                fieldType: FormFieldType.salary, // <<=== SỬ DỤNG fieldType
              ),
              const SizedBox(height: 14), // Giảm bớt vì buildTextField đã có bottom padding
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("Thêm Nhân Viên"),
                onPressed: _themNhanVien, // Gọi hàm _themNhanVien khi nhấn
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, // Màu nền của nút
                  foregroundColor: Colors.white, // Màu của icon và chữ
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24), // Tăng padding cho nút to hơn
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0), // Bo tròn góc nút
                  ),
                  elevation: 3, // Độ nổi của nút
              ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

//Đây là flow xử lý chuẩn: Validate → Parse → Model → DB → Cập nhật UI.
