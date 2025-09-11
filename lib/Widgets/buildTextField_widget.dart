
import 'package:flutter/material.dart';

/// có thể đặt trong file riêng hoặc cùng file với buildTextField
// Đây là cách phân loại trường nhập liệu.
// Mục đích: bạn chỉ cần truyền fieldType khi gọi buildTextField, nó sẽ chọn validator phù hợp
enum FormFieldType {
  generalText, // Văn bản chung, chỉ kiểm tra rỗng nếu isRequired
  personName,  // Họ tên (chữ cái, khoảng trắng, ít nhất 2 từ)
  sbd,         // Số báo danh (ví dụ: không rỗng, có thể có độ dài, chỉ chữ và số)
  age,         // Tuổi (số, trong khoảng hợp lý)
  salary,      // Lương (số thập phân, không âm)
  email,       // Email (định dạng email)
  password,    // Mật khẩu (có thể có yêu cầu độ phức tạp)
  // Thêm các loại khác nếu cần
}


// Trong file widgets/buildTextField_widget.dart

// (Giả sử bạn đã import FormFieldType)

Widget buildTextField({
  required BuildContext context,
  required String label,
  required TextEditingController controller,
  InputType inputType = InputType.text, // Giữ lại inputType cho bàn phím
  IconData? prefixIcon,
  bool isRequired = false,
  FormFieldType fieldType = FormFieldType.generalText, // <<=== THAM SỐ MỚI
  String? Function(String?)? extraValidator, // Vẫn giữ lại để có thể validate tùy chỉnh thêm nếu cần
  //context: môi trường BuildContext của widget (cần cho UI).
  // label: nhãn hiển thị (ví dụ “Tên nhân viên”).
  // controller: quản lý text.
  // inputType: quyết định bàn phím hiển thị (số, chữ, email, …).
  // prefixIcon: icon trong TextFormField.
  // isRequired: nếu true → bắt buộc nhập.
  // fieldType: chọn loại field để validator áp dụng.
  // extraValidator: thêm validator ngoài mặc định (nếu cần).
  // ... các tham số khác của bạn
}) {
  // --- Các validator nội bộ ---
  String? _validatePersonName(String? value) {
    if (value == null || value.isEmpty) { // isRequired đã xử lý rỗng, nhưng vẫn nên check
      return null; // Để validator rỗng của isRequired xử lý
    }
    final RegExp nameRegExp = RegExp(r"^[a-zA-ZàáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđĐ\s]+$");
    if (!nameRegExp.hasMatch(value)) {
      return "Họ tên chỉ được chứa chữ cái và khoảng trắng";
    }
    if (value.trim().split(' ').length < 2) {
      return "Họ tên phải có ít nhất 2 từ";
    }
    return null;
  }

  String? _validateSBD(String? value) {
    if (value == null || value.isEmpty) return null;
    // Ví dụ: SBD phải có ít nhất 5 ký tự và chỉ chứa chữ/số
    if (value.length < 5) return "SBD phải có ít nhất 5 ký tự";
    final RegExp sbdRegExp = RegExp(r"^[a-zA-Z0-9]+$");//được dùng để kiểm tra pattern
    if (!sbdRegExp.hasMatch(value)) return "SBD chỉ được chứa chữ cái và số";
    return null;
  }

  String? _validateAge(String? value) {
    if (value == null || value.isEmpty) return null;
    final age = int.tryParse(value);//dùng để tránh crash khi nhập sai kiểu (vd nhập chữ thay vì số)
    if (age == null) return "Tuổi phải là một con số.";
    if (age <= 0 || age > 120) {
      return "Tuổi phải là số dương và hợp lý (1-120)";
    }
    return null;
  }

  String? _validateSalary(String? value) {
    if (value == null || value.isEmpty) return null;
    final salary = double.tryParse(value);
    if (salary == null) return "Lương phải là một con số.";
    if (salary < 0) {
      return "Lương phải là số không âm";
    }
    return null;
  }
  // Thêm các hàm validate cho các fieldType khác ở đây

  // --- Kết hợp validator ---
  String? combinedValidator(String? value) {
    if (isRequired) {
      if (value == null || value.trim().isEmpty) {
        return '$label không được để trống';
      }
    }

    // Áp dụng validator dựa trên fieldType
    // Chỉ áp dụng nếu value không rỗng (vì isRequired đã kiểm tra rỗng)
    if (value != null && value.isNotEmpty) {
      switch (fieldType) {
        case FormFieldType.personName:
          final nameError = _validatePersonName(value);
          if (nameError != null) return nameError;
          break;
        case FormFieldType.sbd:
          final sbdError = _validateSBD(value);
          if (sbdError != null) return sbdError;
          break;
        case FormFieldType.age:
          final ageError = _validateAge(value);
          if (ageError != null) return ageError;
          break;
        case FormFieldType.salary:
          final salaryError = _validateSalary(value);
          if (salaryError != null) return salaryError;
          break;
        case FormFieldType.generalText:
        // Không có validate cụ thể thêm ngoài isRequired
          break;
      // Thêm case cho các fieldType khác
        default:
          break;
      }
    }

    // Áp dụng extraValidator nếu có
    if (extraValidator != null) {
      return extraValidator(value);
    }
    return null;
  }

  TextInputType keyboardType;
  // ... (logic xác định keyboardType dựa trên inputType của bạn) ...
  // Ví dụ:
  switch (inputType) {
    case InputType.number:
    case InputType.numberDecimal:
      keyboardType = TextInputType.numberWithOptions(//bàn phím số + dấu chấm.
        decimal: inputType == InputType.numberDecimal,
        signed: false, // Giả sử không có số âm cho tuổi, lương
      );
      break;
    case InputType.textAndNumber:
      keyboardType = TextInputType.text; // hoặc thêm inputFormatter tùy pattern
      break;
    default:
      keyboardType = TextInputType.text;
  }


  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0), // Hoặc margin bạn muốn
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label + (isRequired ? " *" : ""), // Thêm dấu * nếu bắt buộc
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      keyboardType: keyboardType,
      validator: combinedValidator, // <<=== SỬ DỤNG VALIDATOR KẾT HỢP
      // autovalidateMode: AutovalidateMode.onUserInteraction, // Tùy chọn
    ),
  );
}

enum InputType {
  text,
  textAndNumber,
  number,
  numberDecimal,
  email,
  password,
}
//Giúp bạn xác định bàn phím hiển thị đúng với loại dữ liệu.
// Tách riêng khỏi FormFieldType để linh hoạt hơn:
// FormFieldType → về logic dữ liệu (tên, tuổi, lương).
// InputType → về hiển thị bàn phím (text, number, email).
//Đây là cách thiết kế SOLID: mỗi enum có một trách nhiệm riêng.

