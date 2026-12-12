# TÀI LIỆU TEST CASE — PolyCoffee (`testcase.md`)

> **Nguồn ngữ cảnh (RAG):** `BUSINESS_RULES.md` (9 nhóm quy tắc nghiệp vụ `BR-AUTH`, `BR-HOME`, `BR-CART`, `BR-VOUCH`, `BR-LOYALTY`, `BR-CHECKOUT`, `BR-POS`, `BR-CAT`, `BR-PROD`, `BR-USER`, `BR-ORD`, `BR-REV`).  
> **Kỹ thuật thiết kế:** Phân vùng tương đương (Equivalence Partitioning - EP), Phân tích giá trị biên (Boundary Value Analysis - BVA), Kiểm thử phủ định (Negative Testing), Kiểm thử chuyển đổi trạng thái (State Transition).  
> **Trạng thái:** Cập nhật `Pass` / `Fail` thực tế sau khi chạy bộ test tự động (`mvn test -Pjunit`, `mvn test -Ptestng`, `mvn test -Pselenium`).

---

## 1. Phần JUnit 5 — Unit Test (Tầng `DAO` / Logic nghiệp vụ)
*Phạm vi: `VoucherDAO` (`validateVoucher`, `calculateDiscount`), `CartDAO` & `CartItemDAO` (`addItem`, `updateItem`, `removeItem`, `clear`, `getSubtotal`, `getTotalAmount`, `getTotalQuantity`), `AuthUtil` (`isAuthenticated`, `isAdmin`, `isStaffOrAdmin`), và logic tính điểm tích lũy (`10.000đ = 1 điểm`).*

| Mã TC | Tên Test Case | Class / Method đích | Input | Expected Result | Trạng thái (Pass/Fail) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| TC_JU_01 | Validate voucher null (Negative) | `VoucherDAO.validateVoucher` | `v = null, totalAmount = 100000, member = null` | Trả về `"Mã voucher không tồn tại."` | Chưa chạy |
| TC_JU_02 | Validate voucher đã tạm ngưng (`active = false`) | `VoucherDAO.validateVoucher` | `v.active = false, totalAmount = 100000` | Trả về `"Mã voucher này đã tạm ngưng áp dụng."` | Chưa chạy |
| TC_JU_03 | Validate voucher chưa đến ngày bắt đầu (BVA: `startDate = today + 1`) | `VoucherDAO.validateVoucher` | `v.active = true, startDate = today + 1` | Trả về `"Mã voucher chưa đến ngày bắt đầu sử dụng."` | Chưa chạy |
| TC_JU_04 | Validate voucher đã hết hạn (BVA: `expiryDate = today - 1`) | `VoucherDAO.validateVoucher` | `v.active = true, expiryDate = today - 1` | Trả về `"Mã voucher đã hết hạn sử dụng."` | Chưa chạy |
| TC_JU_05 | Validate voucher đúng ngày biên bắt đầu & hết hạn (BVA: `startDate = expiryDate = today`) | `VoucherDAO.validateVoucher` | `v.active = true, startDate = today, expiryDate = today, minOrderValue = 0` | Trả về `null` (hợp lệ) | Chưa chạy |
| TC_JU_06 | Validate voucher đã hết lượt sử dụng (BVA: `usedCount == usageLimit`) | `VoucherDAO.validateVoucher` | `usageLimit = 10, usedCount = 10` | Trả về `"Mã voucher đã hết lượt sử dụng."` | Chưa chạy |
| TC_JU_07 | Validate voucher còn đúng 1 lượt sử dụng (BVA: `usedCount = usageLimit - 1`) | `VoucherDAO.validateVoucher` | `usageLimit = 10, usedCount = 9, totalAmount = 100000` | Trả về `null` (hợp lệ) | Chưa chạy |
| TC_JU_08 | Validate voucher chưa đạt giá trị đơn tối thiểu (BVA: `totalAmount = minOrderValue - 1`) | `VoucherDAO.validateVoucher` | `minOrderValue = 50000, totalAmount = 49999` | Trả về thông báo chưa đạt giá trị tối thiểu `50000đ` | Chưa chạy |
| TC_JU_09 | Validate voucher đạt đúng giá trị đơn tối thiểu (BVA: `totalAmount == minOrderValue`) | `VoucherDAO.validateVoucher` | `minOrderValue = 50000, totalAmount = 50000` | Trả về `null` (hợp lệ) | Chưa chạy |
| TC_JU_10 | Validate voucher đổi điểm nhưng khách là Guest (`member = null`) | `VoucherDAO.validateVoucher` | `pointsRequired = 10, member = null` | Trả về `"Mã voucher đổi điểm chỉ áp dụng cho Khách hàng thành viên."` | Chưa chạy |
| TC_JU_11 | Validate voucher đổi điểm nhưng thành viên thiếu điểm (BVA: `loyaltyPoints = pointsRequired - 1`) | `VoucherDAO.validateVoucher` | `pointsRequired = 10, member.loyaltyPoints = 9` | Trả về thông báo chưa đủ điểm tích lũy `(cần 10 điểm)` | Chưa chạy |
| TC_JU_12 | Validate voucher đổi điểm khi thành viên đủ đúng điểm (BVA: `loyaltyPoints == pointsRequired`) | `VoucherDAO.validateVoucher` | `pointsRequired = 10, member.loyaltyPoints = 10` | Trả về `null` (hợp lệ) | Chưa chạy |
| TC_JU_13 | Tính giảm giá khi voucher `null` hoặc `totalAmount <= 0` | `VoucherDAO.calculateDiscount` | `v = null` hoặc `totalAmount = 0` / `-10000` | Trả về `0` (`BigDecimal.ZERO`) | Chưa chạy |
| TC_JU_14 | Tính giảm giá theo phần trăm (`PERCENT`) không vượt trần `maxDiscountAmount` | `VoucherDAO.calculateDiscount` | `type = "PERCENT", value = 10, maxDiscount = 50000, totalAmount = 100000` | Trả về `10000` | Chưa chạy |
| TC_JU_15 | Tính giảm giá theo phần trăm (`PERCENT`) vượt trần `maxDiscountAmount` (BVA) | `VoucherDAO.calculateDiscount` | `type = "PERCENT", value = 20, maxDiscount = 30000, totalAmount = 200000` | Trả về `30000` (bị chặn bởi trần) | Chưa chạy |
| TC_JU_16 | Tính giảm giá theo phần trăm (`PERCENT`) làm tròn xuống (`RoundingMode.DOWN`) | `VoucherDAO.calculateDiscount` | `type = "PERCENT", value = 15, totalAmount = 33333` | Trả về `4999` (`floor(4999.95)`) | Chưa chạy |
| TC_JU_17 | Tính giảm giá cố định (`FIXED`) nhỏ hơn `totalAmount` | `VoucherDAO.calculateDiscount` | `type = "FIXED", value = 25000, totalAmount = 80000` | Trả về `25000` | Chưa chạy |
| TC_JU_18 | Tính giảm giá cố định (`FIXED`) lớn hơn `totalAmount` (BVA: không vượt quá tổng đơn) | `VoucherDAO.calculateDiscount` | `type = "FIXED", value = 50000, totalAmount = 35000` | Trả về `35000` (`finalAmount = 0`) | Chưa chạy |
| TC_JU_19 | Tính thành tiền 1 dòng giỏ hàng (`getSubtotal`) hợp lệ | `CartItemDAO.getSubtotal` | `unitPrice = 35000, quantity = 3` | Trả về `105000` | Chưa chạy |
| TC_JU_20 | Tính thành tiền 1 dòng giỏ hàng khi `unitPrice = null` | `CartItemDAO.getSubtotal` | `unitPrice = null, quantity = 2` | Trả về `0` (`BigDecimal.ZERO`) | Chưa chạy |
| TC_JU_21 | Thêm món mới vào giỏ hàng rỗng | `CartDAO.addItem` | `item(sizeId=1, qty=2, price=35000, sugar="100%", ice="100%")` | `items.size() == 1`, `totalQuantity == 2`, `totalAmount == 70000` | Chưa chạy |
| TC_JU_22 | Thêm món trùng `productSizeId + sugarLevel + iceLevel` -> cộng dồn số lượng | `CartDAO.addItem` | Thêm 2 lần `(sizeId=1, sugar="50%", ice="100%", qty=1)` và `(qty=2)` | `items.size() == 1`, `quantity == 3` | Chưa chạy |
| TC_JU_23 | Thêm món cùng `productSizeId` nhưng khác mức đường hoặc đá -> tách dòng mới | `CartDAO.addItem` | `(sizeId=1, sugar="100%", ice="100%")` và `(sizeId=1, sugar="50%", ice="100%")` | `items.size() == 2`, `totalQuantity == 2` | Chưa chạy |
| TC_JU_24 | Cập nhật số lượng món trong giỏ (`newQuantity > 0`) | `CartDAO.updateItem` | `sizeId=1, sugar="100%", ice="100%", newQuantity=5` | Dòng cập nhật `quantity == 5`, `totalAmount` tính lại đúng | Chưa chạy |
| TC_JU_25 | Cập nhật số lượng món trong giỏ về `0` hoặc âm (BVA: `newQuantity <= 0`) | `CartDAO.updateItem` | `sizeId=1, sugar="100%", ice="100%", newQuantity=0` (và `-1`) | Tự động xóa dòng khỏi giỏ (`isEmpty() == true`) | Chưa chạy |
| TC_JU_26 | Xóa đúng 1 dòng trong giỏ (`removeItem`) và xóa toàn bộ (`clear`) | `CartDAO.removeItem` / `clear` | Giỏ có 2 món -> `removeItem(món 1)` -> `clear()` | Sau `removeItem`: còn 1 món; sau `clear`: `isEmpty() == true`, `totalAmount == 0` | Chưa chạy |
| TC_JU_27 | Tính điểm tích lũy theo tỷ lệ `10.000đ = 1 điểm` (BVA: `9999`, `10000`, `49999`, `50000`) | Logic `calculateEarnedPoints` | `finalAmount = 9999 / 10000 / 49999 / 50000` | Điểm cộng tương ứng: `0 / 1 / 4 / 5` (làm tròn xuống) | Chưa chạy |
| TC_JU_28 | Kiểm tra xác thực `AuthUtil.isAuthenticated` khi user hợp lệ vs bị khóa vs chưa login | `AuthUtil.isAuthenticated` | Session `null` / `user.active=false` / `user.active=true` | Trả về `false` / `false` / `true` | Chưa chạy |
| TC_JU_29 | Kiểm tra phân quyền `AuthUtil.isAdmin` | `AuthUtil.isAdmin` | `role = "ADMIN"` vs `"STAFF"` vs `"CUSTOMER"` (đều `active=true`) | Trả về `true` / `false` / `false` | Chưa chạy |
| TC_JU_30 | Kiểm tra phân quyền `AuthUtil.isStaffOrAdmin` | `AuthUtil.isStaffOrAdmin` | `role = "ADMIN"` / `"STAFF"` / `"CUSTOMER"` | Trả về `true` / `true` / `false` | Chưa chạy |

---

## 2. Phần TestNG — Servlet / Integration & Group Test (Tầng `Servlet` & `Filter`)
*Phạm vi: `LoginServlet`, `RegisterServlet`, `LogoutServlet`, `AuthFilter`, `CategoryManageServlet`, `ProductManageServlet`, `UserManageServlet`, `OrderManageServlet`, `CartController`, `CheckoutController`, `PosCheckoutController`, `RevenueManageServlet` (gắn `groups = {"smoke", "regression"}`).*

| Mã TC | Tên Test Case | Class / Method đích | Group | Input | Expected Result | Trạng thái (Pass/Fail) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| TC_TN_01 | Đăng nhập `ADMIN` hợp lệ chuyển hướng `/admin/dashboard` | `LoginServlet.doPost` | `smoke` | `username="admin", password="<valid>", active=true, role="ADMIN"` | Lưu `currentUser`, `currentRole="ADMIN"` vào session, `sendRedirect("/admin/dashboard")` | Chưa chạy |
| TC_TN_02 | Đăng nhập `STAFF` hợp lệ chuyển hướng `/home` | `LoginServlet.doPost` | `smoke` | `username="staff", password="<valid>", active=true, role="STAFF"` | Lưu session, `sendRedirect("/home")` | Chưa chạy |
| TC_TN_03 | Đăng nhập `CUSTOMER` hợp lệ chuyển hướng `/` | `LoginServlet.doPost` | `smoke` | `username="customer", password="<valid>", active=true, role="CUSTOMER"` | Lưu session, `sendRedirect("/")` | Chưa chạy |
| TC_TN_04 | Đăng nhập để trống username hoặc password (Negative) | `LoginServlet.doPost` | `regression` | `username="", password=""` | Forward `/views/login.jsp`, `error = "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu!"` | Chưa chạy |
| TC_TN_05 | Đăng nhập sai mật khẩu hoặc tài khoản không tồn tại | `LoginServlet.doPost` | `regression` | `username="admin", password="wrong"` | Forward `/views/login.jsp`, `error = "Tên đăng nhập hoặc mật khẩu không chính xác!"` | Chưa chạy |
| TC_TN_06 | Đăng nhập tài khoản bị khóa (`active = false`) | `LoginServlet.doPost` | `regression` | `username="locked", password="<valid>", active=false` | Forward `/views/login.jsp`, `error` báo tài khoản đã bị khóa | Chưa chạy |
| TC_TN_07 | Đăng ký tài khoản khách hàng hợp lệ | `RegisterServlet.doPost` | `smoke` | `fullName="Nguyen Van A", username="user01", phone="0912345678", email="a@gmail.com", pass="123456", confirm="123456"` | Tạo user với `role=CUSTOMER, active=true, loyaltyPoints=0`, `sendRedirect("/login?register=success")` | Chưa chạy |
| TC_TN_08 | Đăng ký thất bại khi `username` < 4 ký tự hoặc chứa khoảng trắng (BVA) | `RegisterServlet.doPost` | `regression` | `username="abc"` hoặc `"user 01"` | Forward `/views/register.jsp`, `error` báo username 4–30 ký tự không khoảng trắng | Chưa chạy |
| TC_TN_09 | Đăng ký thất bại khi `phone` sai định dạng (không bắt đầu bằng 0 hoặc < 10 số) | `RegisterServlet.doPost` | `regression` | `phone="1234567890"` hoặc `"091234567"` | Forward `/views/register.jsp`, `error` báo SĐT không hợp lệ | Chưa chạy |
| TC_TN_10 | Đăng ký thất bại khi `email` sai định dạng | `RegisterServlet.doPost` | `regression` | `email="abc@invalid"` | Forward `/views/register.jsp`, `error = "Định dạng email không hợp lệ!"` | Chưa chạy |
| TC_TN_11 | Đăng ký thất bại khi `password` < 6 ký tự hoặc `confirmPassword` không khớp (BVA) | `RegisterServlet.doPost` | `regression` | `password="12345"` hoặc `password="123456", confirm="654321"` | Forward `/views/register.jsp`, `error` tương ứng | Chưa chạy |
| TC_TN_12 | Đăng ký thất bại khi trùng `username`, `phone` hoặc `email` | `RegisterServlet.doPost` | `regression` | `existsByUsername=true` / `existsByPhone=true` / `existsByEmail=true` | Forward `/views/register.jsp`, `error` báo đã tồn tại | Chưa chạy |
| TC_TN_13 | Đăng xuất hủy session và redirect `/login?logout=success` | `LogoutServlet.doGet` | `smoke` | Request có session đang đăng nhập | Gọi `session.invalidate()`, `sendRedirect("/login?logout=success")` | Chưa chạy |
| TC_TN_14 | `AuthFilter` chặn chưa đăng nhập vào `/admin/*` hoặc `/pos/*` | `AuthFilter.doFilter` | `smoke` | URI `/admin/product-manage`, chưa có session | `sendRedirect("/login")`, không gọi `chain.doFilter` | Chưa chạy |
| TC_TN_15 | `AuthFilter` trả về `403` khi `STAFF` truy cập `/admin/*` | `AuthFilter.doFilter` | `regression` | URI `/admin/dashboard`, `role="STAFF"` | `sendError(403, ...)` | Chưa chạy |
| TC_TN_16 | `AuthFilter` trả về `403` khi `CUSTOMER` truy cập `/pos/*` | `AuthFilter.doFilter` | `regression` | URI `/pos/checkout`, `role="CUSTOMER"` | `sendError(403, ...)` | Chưa chạy |
| TC_TN_17 | Thêm danh mục hợp lệ & chặn trùng tên | `CategoryManageServlet.doPost` | `smoke` | `action="create", name="Cà phê"` (hợp lệ vs `existsByName=true`) | Hợp lệ -> `create()` + redirect; Trùng tên -> forward kèm `error` | Chưa chạy |
| TC_TN_18 | Xóa danh mục đang chứa sản phẩm (lỗi khóa ngoại) | `CategoryManageServlet.doPost` | `regression` | `action="delete", id=1` (`categoryDAO.delete` ném `RuntimeException`) | Set `flashError` yêu cầu dùng nút Ẩn danh mục, redirect `/admin/category-manage` | Chưa chạy |
| TC_TN_19 | Thêm sản phẩm hợp lệ (`name`, `categoryId > 0`, `price > 0`) | `ProductManageServlet.doPost` | `smoke` | `action="create", name="Bạc Xỉu", categoryId=1, price=35000` | Gọi `createReturningId` & `savePrice`, set `flashMessage`, redirect `/admin/product-manage` | Chưa chạy |
| TC_TN_20 | Thêm sản phẩm thất bại khi tên rỗng, chưa chọn danh mục hoặc `price <= 0` (BVA) | `ProductManageServlet.doPost` | `regression` | `name=""` hoặc `categoryId=0` hoặc `price=0` | Forward `/views/product-manage.jsp`, set `error` tương ứng | Chưa chạy |
| TC_TN_21 | Xóa sản phẩm đã có trong hóa đơn (lỗi khóa ngoại) | `ProductManageServlet.doPost` | `regression` | `action="delete", id=1` (`productDAO.delete` ném `RuntimeException`) | Set `flashError` yêu cầu chuyển sang Ngừng bán, redirect | Chưa chạy |
| TC_TN_22 | Quản lý nhân viên: Admin không được tự khóa hoặc tự xóa chính mình | `UserManageServlet.doPost` | `regression` | `action="toggle-active"` / `"delete"`, `id == currentUser.id` | Set `flashError` không thể tự khóa/xóa, không gọi DAO | Chưa chạy |
| TC_TN_23 | Quản lý nhân viên: tạo mới thất bại khi `username`/`phone`/`email`/`password` sai định dạng | `UserManageServlet.doPost` | `regression` | `username="a b"`, `phone="09123"`, `password="123"` | Forward `/views/user-manage.jsp` kèm `error` validation | Chưa chạy |
| TC_TN_24 | Thêm món vào giỏ hàng AJAX thất bại khi `productSizeId <= 0` hoặc `quantity <= 0` | `CartController.doPost` | `regression` | Header `X-Requested-With: XMLHttpRequest`, `action="add", productSizeId=0, quantity=0` | Trả về HTTP `400` kèm JSON `{"error":"Dữ liệu không hợp lệ."}` | Chưa chạy |
| TC_TN_25 | Thêm món vào giỏ hàng thất bại khi sản phẩm/size ngừng bán (`available=false`) | `CartController.doPost` | `regression` | `action="add", productSizeId=5`, `product.available=false` | Set `flashError` (hoặc HTTP 400 nếu AJAX) báo sản phẩm không tồn tại hoặc đã ngừng bán | Chưa chạy |
| TC_TN_26 | Đặt hàng Online thành công kèm Voucher & Tích điểm | `CheckoutController.doPost` | `smoke` | `action="place-order"`, giỏ có hàng, đủ tên/SĐT/địa chỉ, `paymentMethod="BANK_TRANSFER"` | Tạo `Order(DELIVERY, PENDING)`, lưu `OrderItem`, lưu `OrderVoucher`, cộng điểm, clear cart, redirect `/checkout?successId=...` | Chưa chạy |
| TC_TN_27 | Đặt hàng Online thất bại khi giỏ trống hoặc thiếu thông tin giao hàng | `CheckoutController.doPost` | `regression` | `action="place-order"`, `address=""` | Set `flashError` yêu cầu nhập đủ Họ tên, SĐT, Địa chỉ; redirect `/checkout` | Chưa chạy |
| TC_TN_28 | POS Checkout tìm thành viên theo SĐT & xác nhận tạo hóa đơn `COMPLETED` | `PosCheckoutController.doPost` | `smoke` | `action="find-member"` -> `action="confirm-order", orderType="TAKEAWAY", paymentMethod="CASH"` | Tạo `Order(TAKEAWAY, COMPLETED, staffId=staff.id)`, cộng điểm cho member, redirect `/pos/checkout?successId=...` | Chưa chạy |
| TC_TN_29 | Cập nhật trạng thái hóa đơn hợp lệ (`PENDING` -> `PREPARING` -> `COMPLETED`) | `OrderManageServlet.doPost` | `smoke` | `orderId=1, status="COMPLETED"` (đơn đang `PREPARING`) | Gọi `orderDAO.updateStatus(1, "COMPLETED")`, set `flashMessage`, redirect `/admin/order-manage` | Chưa chạy |
| TC_TN_30 | Chặn hủy đơn hàng đang ở trạng thái `COMPLETED` hoặc `CANCELLED` (State Transition) | `OrderManageServlet.doPost` | `regression` | `orderId=1, status="CANCELLED"` (đơn đang `COMPLETED`) | Set `flashError` không thể hủy đơn, không gọi `updateStatus` | Chưa chạy |
| TC_TN_31 | Chặn cập nhật trạng thái hóa đơn không hợp lệ (Negative) | `OrderManageServlet.doPost` | `regression` | `orderId=1, status="INVALID_STATUS"` | Set `flashError = "Dữ liệu cập nhật trạng thái không hợp lệ."` | Chưa chạy |
| TC_TN_32 | Thống kê doanh thu tự động hoán đổi khi `fromDate > toDate` | `RevenueManageServlet.doGet` | `regression` | `fromDate="2026-12-10", toDate="2026-12-01"` | Hoán đổi thành `fromDate="2026-12-01", toDate="2026-12-10"`, set `error` cảnh báo, forward `/views/revenue-manage.jsp` | Chưa chạy |

---

## 3. Phần Selenium — E2E UI Automation Test (Các trang `JSP` theo mô hình POM)
*Phạm vi: Đăng ký (`/register`), Đăng nhập & Đăng xuất (`/login`, `/logout`), Quản lý Danh mục & Sản phẩm (`/admin/category-manage`, `/admin/product-manage`), Giỏ hàng & Thanh toán Online (`/home`, `/cart`, `/checkout`), Bán hàng tại quầy POS (`/pos`, `/pos/checkout`), Quản lý Hóa đơn (`/admin/order-manage`).*

| Mã TC | Tên Test Case | Trang / Page Object | Các bước thực hiện | Expected Result | Trạng thái (Pass/Fail) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| TC_SE_01 | Đăng ký tài khoản khách hàng mới thành công | `RegisterPage` | Mở `/register` -> nhập đầy đủ Họ tên, Username mới, SĐT hợp lệ (`09...`), Email hợp lệ, Mật khẩu ≥ 6 ký tự, Xác nhận mật khẩu khớp -> bấm Đăng ký | Chuyển hướng sang `/login?register=success`, hiển thị thông báo đăng ký thành công | Chưa chạy |
| TC_SE_02 | Đăng ký thất bại khi mật khẩu xác nhận không khớp | `RegisterPage` | Mở `/register` -> nhập thông tin hợp lệ nhưng `confirmPassword != password` -> bấm Đăng ký | Ở lại `/register`, hiển thị thông báo lỗi `"Mật khẩu xác nhận không khớp!"` | Chưa chạy |
| TC_SE_03 | Đăng ký thất bại khi trùng username đã tồn tại | `RegisterPage` | Mở `/register` -> nhập `username` đã có trong DB -> bấm Đăng ký | Ở lại `/register`, hiển thị thông báo lỗi `"Tên đăng nhập đã tồn tại!"` | Chưa chạy |
| TC_SE_04 | Đăng nhập tài khoản `ADMIN` thành công | `LoginPage` | Mở `/login` -> nhập tài khoản `ADMIN` hợp lệ -> bấm Đăng nhập | Chuyển hướng sang `/admin/dashboard`, hiển thị giao diện quản trị | Chưa chạy |
| TC_SE_05 | Đăng nhập thất bại khi nhập sai mật khẩu | `LoginPage` | Mở `/login` -> nhập username đúng, password sai -> bấm Đăng nhập | Ở lại `/login`, hiển thị lỗi `"Tên đăng nhập hoặc mật khẩu không chính xác!"` | Chưa chạy |
| TC_SE_06 | Đăng nhập thất bại khi tài khoản bị khóa | `LoginPage` | Mở `/login` -> nhập tài khoản có `active = false` -> bấm Đăng nhập | Ở lại `/login`, hiển thị lỗi tài khoản đã bị khóa | Chưa chạy |
| TC_SE_07 | Đăng xuất thành công khỏi hệ thống | `LoginPage` / `DashboardPage` | Đang đăng nhập -> bấm nút Đăng xuất (`/logout`) | Chuyển hướng về `/login?logout=success`, truy cập lại `/admin/dashboard` bị chuyển về `/login` | Chưa chạy |
| TC_SE_08 | Admin thêm sản phẩm mới thành công | `ProductManagePage` | Đăng nhập `ADMIN` -> mở `/admin/product-manage` -> nhập Tên sản phẩm, chọn Danh mục, nhập Giá > 0, chọn Mở bán -> bấm Thêm | Hiển thị thông báo thêm thành công, sản phẩm mới xuất hiện trong bảng danh sách | Chưa chạy |
| TC_SE_09 | Admin thêm sản phẩm thất bại khi để giá <= 0 | `ProductManagePage` | Mở `/admin/product-manage` -> nhập Tên, chọn Danh mục, nhập `price = 0` -> bấm Thêm | Ở lại trang, hiển thị thông báo lỗi `"Giá sản phẩm phải lớn hơn 0!"` | Chưa chạy |
| TC_SE_10 | Admin sửa thông tin & giá sản phẩm thành công | `ProductManagePage` | Mở `/admin/product-manage` -> bấm Sửa trên 1 sản phẩm -> đổi tên và giá mới -> bấm Cập nhật | Hiển thị thông báo cập nhật thành công, bảng hiển thị tên và giá mới | Chưa chạy |
| TC_SE_11 | Admin tìm kiếm sản phẩm theo từ khóa | `ProductManagePage` | Mở `/admin/product-manage` -> nhập từ khóa vào ô tìm kiếm -> bấm Tìm kiếm | Bảng chỉ hiển thị các sản phẩm có tên khớp từ khóa | Chưa chạy |
| TC_SE_12 | Admin xóa sản phẩm chưa phát sinh hóa đơn | `ProductManagePage` | Mở `/admin/product-manage` -> bấm Xóa trên sản phẩm vừa tạo ở `TC_SE_08` -> xác nhận | Hiển thị thông báo xóa thành công, sản phẩm biến mất khỏi bảng | Chưa chạy |
| TC_SE_13 | Admin thêm, sửa và ẩn/hiện danh mục | `CategoryManagePage` | Mở `/admin/category-manage` -> thêm danh mục mới -> bấm nút Ẩn/Hiện (`toggle-active`) | Danh mục được tạo mới và đổi trạng thái hoạt động thành công | Chưa chạy |
| TC_SE_14 | Khách hàng lọc sản phẩm theo danh mục & tìm kiếm trên Trang chủ | `HomePage` | Mở `/home` -> chọn 1 danh mục -> nhập từ khóa tìm kiếm | Danh sách thẻ sản phẩm lọc đúng theo danh mục và từ khóa | Chưa chạy |
| TC_SE_15 | Khách hàng thêm món vào giỏ, tăng số lượng và xóa món | `HomePage` / `CartPage` | Từ `/home` chọn size, mức đường/đá -> Thêm vào giỏ -> mở `/cart` -> tăng số lượng -> bấm Xóa món | Tổng tiền cập nhật chính xác theo số lượng, xóa món thành công | Chưa chạy |
| TC_SE_16 | Khách hàng áp Voucher hợp lệ & đặt hàng Online (COD) thành công | `CheckoutPage` | Có món trong giỏ -> mở `/checkout` -> nhập mã voucher hợp lệ -> Áp dụng -> điền Tên, SĐT, Địa chỉ -> chọn COD -> Đặt hàng | Giảm giá tính đúng, chuyển hướng `/checkout?successId=...`, hiển thị mã đơn hàng | Chưa chạy |
| TC_SE_17 | Khách hàng đặt hàng Online chọn VietQR hiển thị mã QR thanh toán | `CheckoutPage` | Có món trong giỏ -> mở `/checkout` -> điền thông tin -> chọn Chuyển khoản (`BANK_TRANSFER`) -> Đặt hàng | Trang hoàn tất hiển thị ảnh mã VietQR đúng số tiền và nội dung chuyển khoản | Chưa chạy |
| TC_SE_18 | Nhân viên POS tạo bill tại quầy cho khách thành viên & tích điểm | `PosPage` / `PosCheckoutPage` | Đăng nhập `STAFF` -> mở `/pos` -> thêm món -> sang `/pos/checkout` -> tìm thành viên theo SĐT -> chọn `DINE_IN` & `CASH` -> Xác nhận | Tạo hóa đơn `COMPLETED`, hiển thị thông báo cộng điểm tích lũy cho thành viên | Chưa chạy |
| TC_SE_19 | Admin chuyển trạng thái đơn hàng từ `PENDING` sang `COMPLETED` | `OrderManagePage` | Đăng nhập `ADMIN` -> mở `/admin/order-manage` -> chọn đơn `PENDING` -> chuyển sang `COMPLETED` | Hiển thị thông báo chuyển trạng thái thành công, đơn hiển thị badge `COMPLETED` | Chưa chạy |
| TC_SE_20 | Phân quyền UI: `CUSTOMER` truy cập `/admin/dashboard` bị chặn (403) | `LoginPage` / `Auth` | Đăng nhập tài khoản `CUSTOMER` -> truy cập trực tiếp URL `/admin/dashboard` | Trình duyệt nhận trang lỗi `403 Forbidden` | Chưa chạy |

---

## 4. Bảng tổng hợp trình bày / bảo vệ (Yêu cầu 4)

| Báo cáo / Trình bày | JUnit 5 | TestNG | Selenium |
| :--- | :--- | :--- | :--- |
| **Testcase** | 30 TC (`TC_JU_01` – `TC_JU_30`: `VoucherDAO`, `CartDAO`, `CartItemDAO`, `AuthUtil`, Loyalty) | 32 TC (`TC_TN_01` – `TC_TN_32`: trong đó **12 TC thuộc group `smoke`**, 20 TC `regression`) | 20 TC (`TC_SE_01` – `TC_SE_20`: Register, Login/Logout, Product/Category CRUD, Cart/Checkout, POS, Order, Auth) |
| **Các class dự kiến code** | `VoucherDAOTest.java`, `CartDAOTest.java`, `AuthUtilTest.java`, `LoyaltyPointTest.java` | `*ServletTestNG.java`, `AuthFilterTestNG.java`, `testng.xml` | `pages/*Page.java`, `tests/*SeleniumTest.java` |
| **Kết quả & Report** | `mvn test -Pjunit` + Surefire Report (`target/surefire-reports/`) | `mvn test -Ptestng` (group `smoke`) + TestNG / Extent Report | `mvn test -Pselenium` + Extent Report & Screenshots |
