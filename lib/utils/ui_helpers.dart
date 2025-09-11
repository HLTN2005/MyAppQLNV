// lib/utils/ui_helpers.dart
import 'package:flutter/material.dart';

// Hiển thị SnackBar một cách an toàn, kiểm tra widget có còn mounted không
// context: BuildContext của widget gọi SnackBar
// message: Nội dung tin nhắn cần hiển thị
// isError: true nếu đây là SnackBar lỗi (sẽ có màu đỏ)
// duration: Thời gian hiển thị SnackBar
void showSafeSnackBar(BuildContext context, String message, {bool isError = false, Duration duration = const Duration(seconds: 4)}) {
  // Chỉ hiển thị SnackBar nếu context (widget) vẫn còn trong cây widget
  // Điều này rất quan trọng để tránh lỗi khi gọi SnackBar sau một hành động `async`
  // mà widget có thể đã bị hủy (unmounted).
  if (context.mounted) {
    // Xóa SnackBar hiện tại (nếu có) trước khi hiển thị SnackBar mới
    // Giúp tránh việc nhiều SnackBar chồng chéo nếu hàm này được gọi nhanh nhiều lần
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message), // Nội dung của SnackBar
        // Đặt màu nền dựa trên việc có phải là lỗi hay không
        //Nên có màu fallback khi theme không set màu SnackBar
        backgroundColor: isError
            ? Colors.redAccent.shade100
            : (Theme.of(context).snackBarTheme.backgroundColor ?? Colors.black87),
        behavior: SnackBarBehavior.floating, // SnackBar sẽ nổi lên, không che FAB hoặc bottom navigation
        duration: duration, // Thời gian hiển thị
        // Bo góc cho SnackBar (tùy chọn thẩm mỹ)
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        // Margin cho SnackBar khi behavior là floating (tùy chọn thẩm mỹ)
        margin: const EdgeInsets.fromLTRB(10, 5, 10, 10),
      ),
    );
  } else {
    // Ghi log nếu widget không còn mounted, giúp dễ dàng debug hơn
    // thay vì ứng dụng bị crash hoặc không hiển thị gì mà không rõ lý do.
    print("UI_HELPER_LOG: SnackBar SKIPPED (widget was not mounted): $message");
  }

  //context.mounted: Kiểm tra xem widget gọi hàm này còn tồn tại trong cây widget không.
  // Nếu widget đã bị huỷ (ví dụ user chuyển màn hình khác), thì không gọi SnackBar để tránh crash.

  // ScaffoldMessenger.of(context).removeCurrentSnackBar();
  // → Xoá SnackBar cũ trước, để tránh nhiều cái chồng nhau.
  // ScaffoldMessenger.of(context).showSnackBar(SnackBar(...))
  // → Hiển thị SnackBar mới.
  // backgroundColor: Nếu isError = true thì dùng màu đỏ cảnh báo, ngược lại thì dùng màu mặc định.
  // behavior: SnackBarBehavior.floating: Làm SnackBar nổi lên, không che mất FloatingActionButton.
  // shape & margin: Làm đẹp SnackBar (bo góc, cách lề).
}

// Hiển thị Dialog xác nhận một cách an toàn và trả về kết quả dưới dạng Future<bool?>
// context: BuildContext của widget gọi Dialog
// title: Tiêu đề của Dialog
// content: Nội dung chi tiết của Dialog
// confirmText: Chữ hiển thị trên nút xác nhận (mặc định: "Đồng ý")
// cancelText: Chữ hiển thị trên nút hủy (mặc định: "Hủy")
// isDestructiveAction: true nếu hành động xác nhận có tính phá hủy (ví dụ: xóa),
//                      sẽ đổi màu nút xác nhận thành màu đỏ để cảnh báo người dùng.
// Trả về:
// - true: Nếu người dùng nhấn nút xác nhận.
// - false: Nếu người dùng nhấn nút hủy.
// - null: Nếu context không hợp lệ (widget không còn mounted) trước khi Dialog được hiển thị.
Future<bool?> showSafeConfirmDialog({
  required BuildContext context,
  required String title,
  required String content,
  String confirmText = "Đồng ý",
  String cancelText = "Hủy",
  bool isDestructiveAction = false,
}) async {
  // Chỉ hiển thị Dialog nếu context (widget) vẫn còn trong cây widget
  if (!context.mounted) {
    print("UI_HELPER_LOG: ConfirmDialog SKIPPED (widget was not mounted): Title - $title");
    return null; // Trả về null nếu context không hợp lệ
  }

  return await showDialog<bool>(
    context: context, // Sử dụng context đã được kiểm tra là mounted
    barrierDismissible: false, // Người dùng phải nhấn một trong các nút, không thể bấm ra ngoài để tắt Dialog
    builder: (BuildContext dialogContext) { // `dialogContext` là context riêng của Dialog
      return AlertDialog(
        title: Text(title), // Tiêu đề Dialog
        content: Text(content), // Nội dung Dialog
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bo góc Dialog
        actions: <Widget>[ // Các nút hành động của Dialog
          TextButton(
            child: Text(cancelText),
            onPressed: () {
              // Khi nhấn nút hủy, đóng Dialog và trả về `false`
              Navigator.of(dialogContext).pop(false);
            },
          ),
          ElevatedButton(
            child: Text(confirmText, style: const TextStyle(color: Colors.white)), // Chữ trên nút xác nhận
            style: ElevatedButton.styleFrom(
              // Đặt màu nút xác nhận: màu đỏ nếu là hành động xóa, màu primary của theme nếu không
              backgroundColor: isDestructiveAction ? Colors.red.shade700 : Theme.of(context).primaryColor,
            ),
            onPressed: () {
              // Khi nhấn nút xác nhận, đóng Dialog và trả về `true`
              Navigator.of(dialogContext).pop(true);
            },
          ),
        ],
      );
    },
  );

  //if (!context.mounted) return null;
  // → Tránh crash nếu widget đã bị huỷ trước khi hiển thị Dialog.
  // showDialog<bool>: Hàm gốc của Flutter để hiển thị Dialog.

  // Trả về Future<bool?>:
  // true → Người dùng bấm Đồng ý.
  // false → Người dùng bấm Hủy.
  // null → Không hiển thị được (widget bị huỷ).

  // barrierDismissible: false: Không cho người dùng bấm ra ngoài để tắt Dialog → bắt buộc chọn một nút.

  // builder: (BuildContext dialogContext):
  // Đây là context riêng của Dialog → khi bạn gọi Navigator.of(dialogContext).pop(...) thì chỉ đóng Dialog thôi, không ảnh hưởng đến toàn bộ app.

  // Các nút:
  // Hủy: Navigator.of(dialogContext).pop(false) → đóng và trả về false.
  // Đồng ý: Navigator.of(dialogContext).pop(true) → đóng và trả về true.
  // Nếu isDestructiveAction = true (ví dụ xóa dữ liệu) thì nút Đồng ý sẽ có màu đỏ để cảnh báo.
}


//showSafeSnackBar: Hiển thị thông báo nhỏ an toàn.
// showSafeConfirmDialog: Hiển thị popup xác nhận an toàn.
// Bạn sẽ tái sử dụng 2 hàm này ở nhiều màn hình khác nhau → không cần viết lại SnackBar/Dialog thủ công mỗi lần.
