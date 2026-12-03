# Kế Hoạch Chi Tiết Xây Dựng Chức Năng Đăng Ký Tài Khoản — PolyCoffee

Tài liệu này mô tả đặc tả yêu cầu và kế hoạch kỹ thuật để xây dựng chức năng **Đăng ký tài khoản (`/register`)**, đảm bảo tương thích hoàn toàn với hệ thống **Đăng nhập (`LoginServlet`)**, **Phân quyền (`AuthFilter`, `AuthUtil`)** và cấu trúc dữ liệu hiện tại của dự án **PolyCoffee**.

---

## 1. Mục tiêu & Phạm vi

- Cho phép khách hàng tự đăng ký tài khoản mới từ giao diện công khai (`/register`).
- Đảm bảo tài khoản đăng ký mới có vai trò **`CUSTOMER`**, đăng nhập được ngay qua `/login` và tuân thủ đầy đủ cơ chế phân quyền của `AuthFilter`.
- **Nguyên tắc an toàn hệ thống:** Không chỉnh sửa các file nền tảng (`entity/*`, `utils/*`, `DAO/CrudDAO.java`, `pom.xml`, `web.xml`).

---

## 2. Yêu cầu nghiệp vụ & Phân quyền đã thống nhất

### 2.1. Vai trò & Phân quyền
| Hạng mục | Quy định |
| :--- | :--- |
| **Vai trò mặc định khi tự đăng ký** | Chỉ gán vai trò **`CUSTOMER`** (tra cứu động qua `RoleDAO.findByName("CUSTOMER")`). |
| **Tài khoản nội bộ (`STAFF`, `ADMIN`)** | Không cho phép tự đăng ký. Chỉ `ADMIN` được tạo trong trang quản lý người dùng (`/admin/users`). |
| **Trạng thái & Điểm mặc định** | `is_active = true` (kích hoạt ngay), `loyalty_points = 0`. |
| **Kiểm soát truy cập sau đăng nhập** | `CUSTOMER` đăng nhập thành công sẽ được `LoginServlet` điều hướng về `/`. Khi truy cập `/admin/*`, `/staff/*`, `/pos/*`, `/bills/*`, `AuthFilter` sẽ chặn và trả lỗi `403 Forbidden`. |
| **Người dùng đã đăng nhập** | Nếu đã có session hợp lệ (`AuthUtil.isAuthenticated(req)`), truy cập `GET /register` sẽ tự động chuyển hướng theo vai trò hiện tại (tương tự `LoginServlet`). |

### 2.2. Quy tắc dữ liệu & Validation
| Trường trên Form | Bắt buộc | Quy tắc kiểm tra (Server-side) | Kiểm tra trùng DB |
| :--- | :---: | :--- | :---: |
| `username` | Có | Không rỗng; khuyến nghị 4–30 ký tự, không chứa khoảng trắng. | Có (`existsByUsername`) |
| `fullName` | Có | Không rỗng sau khi `trim()`. | Không |
| `phone` | Có | Không rỗng; đúng định dạng số điện thoại (VD: `^0[0-9]{9,10}$`). | Có (`existsByPhone`) |
| `email` | Không | Nếu có nhập thì phải đúng định dạng email hợp lệ. | Có (`existsByEmail` nếu không rỗng) |
| `password` | Có | Không rỗng; độ dài tối thiểu **6 ký tự**. Lưu dạng plain-text đồng bộ với `LoginServlet`. | Không |
| `confirmPassword` | Có | Phải khớp chính xác với `password`. | Không |

> **Lưu ý UX:** Khi validate thất bại, hệ thống giữ lại các giá trị đã nhập (`username`, `fullName`, `phone`, `email`) — **không** giữ lại mật khẩu — và hiển thị thông báo lỗi rõ ràng trên form.

---

## 3. Luồng xử lý tổng quan

```mermaid
flowchart TD
    A["Người dùng truy cập GET /register"] --> B{"Đã đăng nhập?<br/>AuthUtil.isAuthenticated"}
    B -- "Có" --> C["Chuyển hướng theo Role<br/>(ADMIN -> /admin/dashboard, STAFF -> /home, CUSTOMER -> /)"]
    B -- "Chưa" --> D["Hiển thị /views/register.jsp"]
    D --> E["Submit POST /register"]
    E --> F{"Validate đầu vào<br/>(rỗng, SĐT, email, password >= 6, confirm)"}
    F -- "Lỗi" --> G["Forward register.jsp + thông báo lỗi + giữ dữ liệu cũ"]
    F -- "Hợp lệ" --> H{"Kiểm tra trùng DB<br/>(username, phone, email)"}
    H -- "Trùng" --> G
    H -- "Không trùng" --> I["Lấy Role CUSTOMER qua RoleDAO.findByName"]
    I --> J["UserDAO.create(user)<br/>(active=true, loyaltyPoints=0)"]
    J --> K["Redirect /login?register=success"]
    K --> L["login.jsp hiển thị thông báo đăng ký thành công"]
```

---

## 4. Chi tiết thiết kế theo từng tầng

### 4.1. Tầng DAO (`src/main/java/DAO/`)
- **Tái sử dụng các phương thức đã có:**
  - `UserDAO.existsByUsername(String username)`
  - `UserDAO.existsByEmail(String email)`
  - `UserDAO.create(User entity)`
  - `RoleDAO.findByName(String name)` (truyền `"CUSTOMER"`)
- **Bổ sung mới trong `UserDAO.java`:**
  - `public boolean existsByPhone(String phone)`: kiểm tra số điện thoại đã tồn tại trong bảng `users` chưa (chuẩn hóa `TRIM(phone)` trước khi so sánh, đóng `ResultSet`/`Statement`/`Connection` bằng `closeResultSet(rs)`).

### 4.2. Tầng Controller (`src/main/java/controller/RegisterServlet.java`)
- Khai báo `@WebServlet("/register")`.
- **`doGet(req, resp)`**:
  1. Kiểm tra `AuthUtil.isAuthenticated(req)`. Nếu đã đăng nhập, điều hướng theo `AuthUtil.getRole(req)` tương tự `LoginServlet`.
  2. Ngược lại, forward tới `/views/register.jsp`.
- **`doPost(req, resp)`**:
  1. Đọc tham số bằng `ParamUtil.getString(...)` cho `username`, `fullName`, `phone`, `email` và `req.getParameter(...)` cho `password`, `confirmPassword`.
  2. Thực hiện validate định dạng và độ dài mật khẩu.
  3. Kiểm tra trùng `username`, `phone`, và `email` (chỉ kiểm tra `email` khi người dùng có nhập).
  4. Lấy `Role customerRole = roleDAO.findByName("CUSTOMER")`. Nếu không tìm thấy role trong DB thì báo lỗi hệ thống an toàn.
  5. Tạo đối tượng `User` qua `User.builder()` với `roleId(customerRole.getId())`, `active(true)`, `loyaltyPoints(0)` và gọi `userDAO.create(user)`.
  6. Redirect về `req.getContextPath() + "/login?register=success"`.

### 4.3. Tầng Giao diện (`src/main/webapp/views/` & `assets/`)
- **Tạo mới `views/register.jsp`:**
  - Khai báo UTF-8 và JSTL 3.0 (`jakarta.tags.core`).
  - Dùng chung stylesheet `assets/login.css` để đồng bộ màu sắc, card, input, nút hiện/ẩn mật khẩu với `login.jsp`.
  - Hiển thị khối thông báo lỗi (`<c:if test="${not empty error}">`).
  - Các input: `fullName`, `username`, `phone`, `email` (tùy chọn), `password`, `confirmPassword`.
  - Footer có liên kết quay lại trang đăng nhập (`/login`) và trang chủ (`/`).
- **Cập nhật `views/login.jsp`:**
  - Thêm khối hiển thị thông báo thành công khi `param.register == 'success'`: *"Đăng ký tài khoản thành công! Vui lòng đăng nhập."*
  - Thêm liên kết `"Chưa có tài khoản? Đăng ký ngay"` trỏ tới `${pageContext.request.contextPath}/register`.

---

## 5. Danh sách các file sẽ tạo / cập nhật

| File | Trạng thái | Nội dung thay đổi |
| :--- | :--- | :--- |
| `src/main/java/DAO/UserDAO.java` | Cập nhật | Thêm phương thức `existsByPhone(String phone)` |
| `src/main/java/controller/RegisterServlet.java` | Tạo mới | Xử lý `GET/POST /register`, validate, tạo user role `CUSTOMER` |
| `src/main/webapp/views/register.jsp` | Tạo mới | Giao diện form đăng ký đồng bộ `login.css` |
| `src/main/webapp/views/login.jsp` | Cập nhật | Thêm thông báo `?register=success` và link sang `/register` |

---

## 6. Kế hoạch kiểm thử (Test Cases)

| STT | Kịch bản kiểm thử | Đầu vào / Thao tác | Kết quả mong đợi |
| :---: | :--- | :--- | :--- |
| 1 | **Đăng ký thành công (Happy Path)** | Nhập đầy đủ `fullName`, `username` mới, `phone` mới, `email` hợp lệ (hoặc bỏ trống), `password` & `confirmPassword` (>= 6 ký tự, khớp nhau) | Tạo user trong DB với `role_id = CUSTOMER`, `is_active = true`, `loyalty_points = 0`; chuyển hướng về `/login?register=success` và hiển thị thông báo thành công. |
| 2 | **Đăng nhập ngay bằng tài khoản vừa tạo** | Dùng tài khoản vừa đăng ký đăng nhập tại `/login` | Đăng nhập thành công, session lưu `currentRole = CUSTOMER`, chuyển hướng về `/`. |
| 3 | **Kiểm tra phân quyền `CUSTOMER`** | Tài khoản mới đăng nhập thử truy cập `/admin/dashboard`, `/admin/users`, `/staff/*`, `/pos/*` | `AuthFilter` chặn lại và trả HTTP `403 Forbidden`. |
| 4 | **Validate thiếu trường bắt buộc** | Để trống `username` hoặc `phone` hoặc `fullName` | Không tạo DB; giữ lại các trường đã nhập và báo lỗi trên `register.jsp`. |
| 5 | **Mật khẩu không hợp lệ / không khớp** | `password < 6` ký tự hoặc `confirmPassword != password` | Báo lỗi rõ ràng, không tạo DB. |
| 6 | **Trùng dữ liệu (`username` / `phone` / `email`)** | Nhập `username`, `phone` hoặc `email` đã tồn tại | Báo lỗi cụ thể trường bị trùng, không tạo DB. |
| 7 | **Đã đăng nhập truy cập `/register`** | Đăng nhập với `ADMIN` / `STAFF` / `CUSTOMER` rồi vào `GET /register` | Tự động chuyển hướng về trang tương ứng với vai trò hiện tại. |
