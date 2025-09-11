import 'package:flutter/material.dart';

// Import các màn hình khác mà MenuScreen sẽ điều hướng đến
import 'package:my_app_1/Screens/add_staff_screen.dart'; // Đổi tên nếu cần
import 'package:my_app_1/Screens/list_staff_screen.dart';
import 'package:my_app_1/Screens/delete_staff_screen.dart'; // Đổi tên nếu cần
// **QUAN TRỌNG: Import SearchForEditScreen**
import 'package:my_app_1/Screens/search_for_edit_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({Key? key}) : super(key: key);//: super(key: key) → truyền key này lên StatelessWidget.
  //Giúp Flutter tối ưu rebuild bằng Key + const constructor.

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          leading: const Icon(Icons.menu_book, size: 30),
          title: const Text(
            "Quản Lý Nhân Viên",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.blue.shade800, // Hoặc màu bạn muốn
        ),
        body: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(20),
          child: GridView.count(
        //GridView.count: hiển thị menu theo dạng lưới (2 cột).
        //     crossAxisCount: 2: lưới có 2 cột.
        //
        //   crossAxisSpacing: 20: khoảng cách ngang giữa các ô.
        //
        //     mainAxisSpacing: 20: khoảng cách dọc giữa các ô.
        //
        //   childAspectRatio: 1.2: tỉ lệ chiều rộng / chiều cao mỗi ô = 1.2.
            crossAxisCount: 2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.2,
            // Tỷ lệ chiều rộng/cao của mỗi item
            children: [
              _buildMenuItem(//hàm helper
                context: context,
                label: "Thêm Nhân Viên",
                icon: Icons.person_add_alt_1,
                color: Colors.green.shade600,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      // Đảm bảo NhapThongTinNhanVienScreen là tên đúng của màn hình thêm
                      builder: (_) => NhapThongTinNhanVienScreen(),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context: context,
                label: "Danh Sách",
                icon: Icons.list_alt_sharp,
                color: Colors.blue.shade600,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => StaffListScreen()),
                  );
                },
              ),
              _buildMenuItem(
                context: context,
                label: "Chỉnh Sửa TT",
                icon: Icons.edit_document,
                color: Colors.orange.shade700,
                onTap: () {
                  // **ĐIỀU HƯỚNG ĐÚNG ĐẾN SearchForEditScreen**
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (BuildContext innerContext) =>
                          SearchForEditScreen(),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context: context,
                label: "Xóa Dữ Liệu",
                icon: Icons.delete_sweep_sharp,
                color: Colors.red.shade700,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => XoaNhanVienScreen(),
                    ), // Đảm bảo XoaNhanVienScreen là tên đúng
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget helper để xây dựng các nút menu
  Widget _buildMenuItem({//tạo widget dùng lại cho 4 nút menu.
    required BuildContext context,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required Color color, // Thêm màu để các nút đẹp hơn
  }) {
    return Card(
      elevation: 4.0,
    // elevation thuộc tính của Card (hoặc Material).
    // Nó quyết định độ cao của bóng đổ (shadow) dưới widget.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      //  shape: hình dạng của card. Mặc định là hình chữ nhật.
      // Ở đây ta truyền RoundedRectangleBorder, tức là hình chữ nhật có bo góc.
      // borderRadius: BorderRadius.circular(15.0) nghĩa là bo tròn tất cả các góc với bán kính 15px.
      child: InkWell(
        // InkWell là một widget trong Flutter Material.
        // Nó “bọc” quanh một widget con (ví dụ Text, Icon, Card).
        // Khi người dùng chạm vào, nó tạo hiệu ứng ripple (gợn sóng, giống nhấn nút trên Android).
        onTap: onTap,
        borderRadius: BorderRadius.circular(15.0),
        //Nếu không set borderRadius cho InkWell, khi bấm ripple sẽ tràn ra ngoài bo góc → nhìn xấu
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            //Đây là một List.
            // Các phần tử bên trong phải là kiểu Widget.
            Icon(icon, size: 48.0, color: color),
            const SizedBox(height: 12.0),
            Text(
              label,
              textAlign: TextAlign.center,//căn chỉnh nội dung chữ trong khung.
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//MenuScreen = cửa chính của app, chia menu dạng lưới 2 cột.
// Dùng GridView.count để layout đẹp.
// Dùng Card + InkWell để nút có bóng + ripple effect.
// Tách hàm _buildMenuItem để code gọn, dễ mở rộng.
// Các màn hình con (add_staff_screen, list_staff_screen, search_for_edit_screen, delete_staff_screen) được mở bằng Navigator.push.
