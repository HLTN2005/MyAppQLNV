
import 'package:flutter/material.dart';
import 'package:my_app_1/models/models.dart';
import 'package:my_app_1/utils/database_helper.dart';
import 'package:my_app_1/widgets/buildTextField_widget.dart';
import 'package:my_app_1/utils/ui_helpers.dart';

class EditStaffScreen extends StatefulWidget {
  final NhanVien nhanVien;

  const EditStaffScreen({Key? key, required this.nhanVien}) : super(key: key);

  @override
  _EditStaffScreenState createState() => _EditStaffScreenState();
}

class _EditStaffScreenState extends State<EditStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _hoTenCtrl;
  late TextEditingController _tuoiCtrl;
  late TextEditingController _loaiCtrl;
  late TextEditingController _luongCBCtrl;
  late String _sbdValue;
  final DatabaseHelper _dbHelper = DatabaseHelper();//gọi tới database SQLite để update.

  @override
  void initState() {//Khi mở màn hình → load thông tin nhân viên vào các ô nhập
    super.initState();
    _sbdValue = widget.nhanVien.sbd;
    _hoTenCtrl = TextEditingController(text: widget.nhanVien.hoTen);
    _tuoiCtrl = TextEditingController(text: widget.nhanVien.tuoi.toString());
    _loaiCtrl = TextEditingController(text: widget.nhanVien.loai);
    _luongCBCtrl = TextEditingController(text: widget.nhanVien.luongCB.toString());
  }

  @override
  void dispose() {//Khi đóng màn hình → giải phóng TextEditingController để tránh rò rỉ bộ nhớ.
    _hoTenCtrl.dispose();
    _tuoiCtrl.dispose();
    _loaiCtrl.dispose();
    _luongCBCtrl.dispose();
    super.dispose();
  }

  Future<void> _capNhatNhanVien() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      showSafeSnackBar(context, "Vui lòng kiểm tra lại các thông tin đã nhập.", isError: true);
      return;
    }
    //Nếu người dùng xóa nội dung field rồi bấm Lưu → bạn sẽ cập nhật thành 0 (không đúng nghiệp vụ).
    // tuoi: int.tryParse(_tuoiCtrl.text.trim()) ?? 0,
    // luongCB: double.tryParse(_luongCBCtrl.text.trim()) ?? 0,
    final ten = _hoTenCtrl.text.trim().isEmpty ? widget.nhanVien.hoTen : _hoTenCtrl.text.trim();
    final tuoiText = _tuoiCtrl.text.trim();
    final tuoi = tuoiText.isEmpty ? widget.nhanVien.tuoi : int.parse(tuoiText);

    final loaiText = _loaiCtrl.text.trim();
    final loai = loaiText.isEmpty ? widget.nhanVien.loai : loaiText;

    final luongText = _luongCBCtrl.text.trim();
    final luong = luongText.isEmpty ? widget.nhanVien.luongCB : double.parse(luongText);
    //Nếu người dùng xóa trống ô nhập → giữ lại giá trị cũ thay vì lưu 0.

    final nvUpdated = NhanVien(//Tạo nhân viên mới với dữ liệu đã chỉnh sửa
      sbd: _sbdValue,
      hoTen: ten,
      tuoi: tuoi,
      loai: loai,
      luongCB: luong,
    );

    try {
      int count = await _dbHelper.updateNhanVien(nvUpdated);
      if (!mounted) return;
      if (count > 0) {
        showSafeSnackBar(context, "Đã cập nhật thông tin nhân viên SBD: ${nvUpdated.sbd}");
        Navigator.pop(context, true);
      } else {
        showSafeSnackBar(context, "Không có thay đổi nào được lưu hoặc không tìm thấy SBD để cập nhật.", isError: true);
      }
    } catch (e) {
      print("EDIT_STAFF_ERROR: Lỗi khi cập nhật nhân viên '${nvUpdated.sbd}': $e");
      if (mounted) showSafeSnackBar(context, "Lỗi khi cập nhật. Chi tiết: $e", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chỉnh Sửa Thông Tin NV"),
        backgroundColor: Colors.orange.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Card(
                elevation: 0,
                color: Colors.grey[200],
                margin: const EdgeInsets.only(bottom: 20.0),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    "SBD: $_sbdValue (Không thể sửa)",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blueGrey[700]),
                  ),
                ),
              ),
              buildTextField(
                context: context,
                label: "Họ và tên",
                controller: _hoTenCtrl,
                inputType: InputType.text,
                prefixIcon: Icons.person_outline,
                fieldType: FormFieldType.personName,
              ),
              buildTextField(
                context: context,
                label: "Tuổi",
                controller: _tuoiCtrl,
                inputType: InputType.number,
                prefixIcon: Icons.cake_outlined,
                fieldType: FormFieldType.age,
              ),
              buildTextField(
                context: context,
                label: "Loại nhân viên",
                controller: _loaiCtrl,
                inputType: InputType.text,
                prefixIcon: Icons.category_outlined,
                fieldType: FormFieldType.generalText,
              ),
              buildTextField(
                context: context,
                label: "Lương cơ bản",
                controller: _luongCBCtrl,
                inputType: InputType.numberDecimal,
                prefixIcon: Icons.attach_money_outlined,
                fieldType: FormFieldType.salary,
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                icon: const Icon(Icons.save_alt_outlined),
                label: const Text("Lưu Thay Đổi"),
                onPressed: _capNhatNhanVien,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade700,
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
