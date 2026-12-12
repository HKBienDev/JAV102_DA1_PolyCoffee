# BUSINESS RULES — PolyCoffee (Servlet - JSP)

Tài liệu này mô tả các quy tắc nghiệp vụ của ứng dụng **PolyCoffee** (dùng làm đầu vào cho Gen AI + RAG ở Yêu cầu Y2).

---

## 1. Xác thực, Tài khoản & Phân quyền (`LoginServlet` / `RegisterServlet` / `LogoutServlet` / `AuthFilter` / `AuthUtil`)

### BR-AUTH-01: Đăng nhập (`POST /login`)
* `username` và `password` không được rỗng/null.
* Tài khoản phải tồn tại trong cơ sở dữ liệu (`UserDAO.findByUsername`).
* Mật khẩu phải khớp chính xác (phân biệt hoa/thường).
* Tài khoản phải ở trạng thái hoạt động (`active == true`). Tài khoản bị khóa (`active == false`) không được phép đăng nhập.
* Đăng nhập thành công:
  * Đổi session ID (`req.changeSessionId()`) để chống Session Fixation, lưu `currentUser` và `currentRole` (viết hoa) vào `HttpSession`.
  * Đồng bộ giỏ hàng tạm của khách vãng lai (`customerCart`) vào giỏ hàng riêng của tài khoản (`CartController.syncCartOnLogin`).
  * Điều hướng theo vai trò:
    * `ADMIN` -> `/admin/dashboard`
    * `STAFF` -> `/home`
    * `CUSTOMER` (hoặc vai trò mặc định) -> `/`

### BR-AUTH-02: Đăng ký tài khoản khách hàng (`POST /register`)
* Các trường bắt buộc: `fullName`, `username`, `phone`, `password` không được để trống.
* `username`: từ **4 đến 30 ký tự**, không chứa khoảng trắng (`^\S{4,30}$`), không được trùng với tài khoản đã tồn tại.
* `phone`: bắt đầu bằng số `0`, gồm **10 đến 11 chữ số** (`^0[0-9]{9,10}$`), không được trùng với SĐT đã đăng ký.
* `email`: không bắt buộc; nếu có nhập thì phải đúng định dạng email (`^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$`) và không được trùng với email đã tồn tại.
* `password`: tối thiểu **6 ký tự**.
* `confirmPassword`: phải khớp chính xác với `password`.
* Đăng ký thành công: tạo user mới với vai trò mặc định `CUSTOMER`, `active = true`, `loyaltyPoints = 0`, chuyển hướng về `/login?register=success`.

### BR-AUTH-03: Đăng xuất (`GET/POST /logout`)
* Hủy toàn bộ `HttpSession` hiện tại (`session.invalidate()`) và chuyển hướng về `/login?logout=success`.

### BR-AUTH-04: Phân quyền truy cập (`AuthFilter`)
* Trạng thái đã xác thực (`isAuthenticated`): `currentUser != null` và `currentUser.isActive() == true`.
* Các đường dẫn được bảo vệ: `/admin/*`, `/staff/*`, `/pos/*`, `/bills/*`:
  * Nếu chưa đăng nhập -> chuyển hướng về `/login`.
  * `/admin/*`: chỉ vai trò `ADMIN` được phép truy cập; vai trò khác trả về lỗi HTTP `403 Forbidden`.
  * `/staff/*`, `/pos/*`, `/bills/*`: chỉ vai trò `STAFF` hoặc `ADMIN` được phép truy cập; vai trò khác trả về lỗi HTTP `403 Forbidden`.
* Đường dẫn `/my-orders`: yêu cầu đã đăng nhập; nếu chưa đăng nhập -> chuyển hướng về `/login`.
* Các đường dẫn công khai (`/`, `/home`, `/trang-chu`, `/cart`, `/checkout`): khách chưa đăng nhập vẫn có thể xem menu, thêm giỏ hàng và đặt hàng online.

---

## 2. Trang chủ & Tìm kiếm sản phẩm (`HomeServlet`)

### BR-HOME-01: Hiển thị & Lọc sản phẩm (`GET /`, `/home`, `/trang-chu`)
* Chỉ hiển thị các danh mục đang hoạt động (`CategoryDAO.findAllActive`) và các size sản phẩm đang mở bán (`ProductSizeDAO.findAllAvailable`).
* Hỗ trợ lọc theo `categoryId` và tìm kiếm theo từ khóa `keyword`.
* Hỗ trợ trả về dữ liệu JSON khi có tham số `format=json`.

### BR-HOME-02: Lịch sử tìm kiếm
* Chỉ lưu lịch sử tìm kiếm khi người dùng đã đăng nhập và `keyword` không rỗng.
* Hiển thị tối đa **8 từ khóa tìm kiếm gần nhất** của người dùng.
* Người dùng đã đăng nhập có thể xóa từng từ khóa (`action=deleteHistory`) hoặc xóa toàn bộ lịch sử tìm kiếm (`action=clearHistory`).

---

## 3. Giỏ hàng khách hàng (`CartController` / `CartDAO` / `CartItemDAO`)

### BR-CART-01: Thêm món vào giỏ (`POST /cart`, `action=add`)
* `productSizeId` phải **> 0** và `quantity` phải **> 0**.
* Sản phẩm (`Product`) và kích cỡ (`ProductSize`) phải tồn tại và đang ở trạng thái mở bán (`available == true`). Nếu không hợp lệ: trả về HTTP `400 Bad Request` (nếu là AJAX) hoặc thông báo lỗi.
* Mức đường (`sugarLevel`) và mức đá (`iceLevel`) mặc định là `"100%"` (hỗ trợ `"100%"`, `"70%"`, `"50%"`, `"0%"`).
* Đơn giá (`unitPrice`) được lấy trực tiếp từ `ProductSize` trong cơ sở dữ liệu tại thời điểm thêm vào giỏ.
* Quy tắc gộp dòng trong giỏ (`CartDAO.addItem`): hai món được coi là giống nhau khi trùng cả 3 yếu tố `productSizeId`, `sugarLevel`, `iceLevel`. Nếu trùng thì cộng dồn `quantity`; nếu khác thì thêm dòng mới.

### BR-CART-02: Cập nhật, Xóa món & Tính tiền giỏ hàng
* Thành tiền mỗi dòng (`CartItemDAO.getSubtotal`): `unitPrice * quantity` (dùng `BigDecimal`).
* Tổng tiền giỏ hàng (`CartDAO.getTotalAmount`): tổng thành tiền của tất cả các dòng trong giỏ.
* Cập nhật số lượng (`action=update`): xác định dòng theo `productSizeId + sugarLevel + iceLevel`. Nếu `quantity <= 0` thì tự động xóa dòng đó khỏi giỏ.
* Xóa món (`action=delete`) hoặc xóa toàn bộ giỏ (`action=clear`).

---

## 4. Voucher, Tích điểm & Thanh toán Online (`CheckoutController` / `VoucherDAO`)

### BR-VOUCH-01: Kiểm tra điều kiện áp dụng Voucher (`VoucherDAO.validateVoucher`)
* Mã voucher được tìm không phân biệt hoa/thường và bỏ khoảng trắng đầu/cuối.
* Voucher hợp lệ khi thỏa mãn đồng thời tất cả điều kiện sau:
  1. Voucher tồn tại trong hệ thống.
  2. Trạng thái đang kích hoạt (`isActive == true`).
  3. Ngày hiện tại nằm trong khoảng hiệu lực (`startDate <= today <= expiryDate`, nếu có thiết lập).
  4. Còn lượt sử dụng (`usageLimit == null` hoặc `usedCount < usageLimit`).
  5. Tổng tiền đơn hàng (`totalAmount`) phải **>= `minOrderValue`** (nếu có).
  6. Nếu voucher yêu cầu đổi điểm (`pointsRequired > 0`): khách hàng phải là thành viên đã đăng nhập (`member != null`) và có `loyaltyPoints >= pointsRequired`.

### BR-VOUCH-02: Công thức tính tiền giảm giá (`VoucherDAO.calculateDiscount`)
* Nếu voucher `null` hoặc `totalAmount <= 0`: tiền giảm = `0`.
* Loại `PERCENT`:
  * `discount = floor(totalAmount * discountValue / 100)` (`RoundingMode.DOWN`).
  * Nếu `maxDiscountAmount > 0` và `discount > maxDiscountAmount` thì giới hạn `discount = maxDiscountAmount`.
* Loại cố định (không phải `PERCENT`): `discount = discountValue`.
* Tiền giảm không bao giờ vượt quá `totalAmount` và không âm (`0 <= discount <= totalAmount`).
* Tổng thanh toán cuối cùng: `finalAmount = max(0, totalAmount - discountAmount)`.

### BR-LOYALTY-01: Quy đổi & Tích điểm thành viên
* Tỷ lệ quy đổi: **10.000đ = 1 điểm** (`POINT_RATE = 10000`), làm tròn xuống (`RoundingMode.DOWN`).
* Điểm cộng được tính trên `finalAmount` (số tiền thực trả sau khi trừ voucher): `earnedPoints = floor(finalAmount / 10000)`.
* Chỉ áp dụng cho khách hàng thành viên (`member != null`).
* Nếu sử dụng voucher có `pointsRequired > 0`: hệ thống trừ `pointsRequired` điểm của thành viên khi đặt hàng thành công, đồng thời vẫn cộng `earnedPoints` từ `finalAmount`.

### BR-CHECKOUT-01: Đặt hàng Online (`POST /checkout`, `action=place-order`)
* Giỏ hàng không được rỗng.
* Bắt buộc có đủ `customerName`, `customerPhone`, `address`. Nếu đã đăng nhập mà để trống tên/SĐT, hệ thống tự động điền từ thông tin tài khoản.
* Phương thức thanh toán (`paymentMethod`): chỉ chấp nhận `BANK_TRANSFER` (VietQR) hoặc `CASH` (COD, mặc định nếu giá trị khác).
* Voucher lưu trong session được kiểm tra lại ở phía Server trước khi tạo đơn.
* Đơn hàng online được tạo với `orderType = "DELIVERY"`, `status = "PENDING"`, `staffId = null`. Địa chỉ giao hàng được ghép vào trường `note`.
* Sau khi tạo đơn thành công: lưu `OrderItem`, lưu `OrderVoucher` & tăng `used_count` (nếu có voucher), cập nhật điểm tích lũy, xóa giỏ hàng & voucher khỏi session. Nếu chọn `BANK_TRANSFER` thì tạo URL mã VietQR để khách thanh toán.

---

## 5. Bán hàng tại quầy POS (`PosController` / `PosCheckoutController`)

### BR-POS-01: Quản lý giỏ hàng POS (`/pos`)
* Sử dụng giỏ hàng riêng trong session (`posCart`), tách biệt hoàn toàn với giỏ hàng khách online (`customerCart`).
* Chỉ nhân viên (`STAFF`) hoặc quản trị viên (`ADMIN`) mới được truy cập.
* Thêm món yêu cầu `productSizeId > 0` và `quantity > 0`; hỗ trợ cập nhật số lượng (`<= 0` sẽ xóa dòng), xóa món, hủy bill (`clear`).

### BR-POS-02: Thanh toán tại quầy (`/pos/checkout`)
* Nhân viên có thể chọn chế độ **Khách vãng lai (Guest)** (mặc định tên `"Khách vãng lai (Guest)"`) hoặc tìm **Khách hàng thành viên** theo số điện thoại (`find-member`) để áp voucher đổi điểm và tích điểm.
* Loại đơn tại quầy (`orderType`): `DINE_IN` (Tại quán, mặc định) hoặc `TAKEAWAY` (Đem đi).
* Phương thức thanh toán (`paymentMethod`): `CASH` (mặc định) hoặc `BANK_TRANSFER` (VietQR).
* Áp dụng cùng quy tắc kiểm tra/tính giảm giá Voucher (`BR-VOUCH-01`, `BR-VOUCH-02`) và tích điểm (`BR-LOYALTY-01`).
* Hóa đơn POS được tạo với `staffId` là ID nhân viên đang đăng nhập và trạng thái mặc định `status = "COMPLETED"`.
* Sau khi xác nhận đơn thành công: xóa `posCart`, `posMemberId`, `posVoucherCode` khỏi session.

---

## 6. Quản lý Danh mục (`CategoryManageServlet` — `/admin/category-manage`)

### BR-CAT-01: Ràng buộc dữ liệu Danh mục (Thêm mới & Cập nhật)
* `name` (Tên danh mục): không được để trống.
* Không được trùng tên với danh mục đã có (khi cập nhật thì loại trừ chính ID đang sửa: `existsByNameExcludeId`).

### BR-CAT-02: Ẩn/Hiện & Xóa Danh mục
* Hỗ trợ ẩn/hiện nhanh danh mục (`action=toggle-active`, đảo trạng thái `active`).
* Xóa cứng (`action=delete`): nếu danh mục đang chứa sản phẩm (vi phạm khóa ngoại DB), hệ thống chặn xóa và yêu cầu dùng chức năng ẩn danh mục.
* Tìm kiếm danh mục theo `name` hoặc `description` (không phân biệt hoa/thường).

---

## 7. Quản lý Sản phẩm (`ProductManageServlet` — `/admin/product-manage`)

### BR-PROD-01: Ràng buộc dữ liệu Sản phẩm (Thêm mới & Cập nhật)
* `name` (Tên sản phẩm): không được để trống.
* `categoryId`: phải **> 0** (bắt buộc chọn phân loại).
* `price` (Đơn giá): phải **> 0**.
* Hỗ trợ upload ảnh sản phẩm (giới hạn `maxFileSize = 5MB`, `maxRequestSize = 10MB`, lưu tại `/uploads/products`) hoặc nhập URL ảnh. Khi cập nhật ảnh mới, file ảnh cũ trong `uploads/products/` sẽ được tự động xóa.

### BR-PROD-02: Xóa & Tìm kiếm Sản phẩm
* Tìm kiếm theo tên sản phẩm (`searchByName`); nếu `keyword` rỗng trả về toàn bộ danh sách.
* Xóa sản phẩm (`action=delete`): nếu sản phẩm đã phát sinh trong hóa đơn (lỗi khóa ngoại), hệ thống không cho xóa cứng và hướng dẫn chuyển trạng thái sang Ngừng bán (`available = false`). Nếu xóa thành công thì xóa luôn file ảnh đã upload (nếu có).

---

## 8. Quản lý Nhân viên (`UserManageServlet` — `/admin/user-manage`)

### BR-USER-01: Ràng buộc dữ liệu Nhân viên (Thêm mới & Cập nhật)
* Khi tạo mới (`create`):
  * `username`: từ **3 đến 30 ký tự**, chỉ gồm chữ không dấu, số và ký tự `._-` (`^[a-zA-Z0-9._-]{3,30}$`), không được trùng.
  * `password`: tối thiểu **6 ký tự**.
* Khi tạo mới & cập nhật:
  * `fullName`: không được để trống.
  * `email`: không bắt buộc; nếu nhập phải đúng định dạng email (`^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$`) và không trùng với tài khoản khác.
  * `phone`: không bắt buộc; nếu nhập phải gồm đúng **10 chữ số** và bắt đầu bằng `0` (`^0\d{9}$`).
  * `roleId`: phải **> 0** (chọn từ danh sách vai trò nhân sự, loại trừ `CUSTOMER`).

### BR-USER-02: Đổi mật khẩu, Khóa/Mở khóa & Xóa Nhân viên
* Đặt lại mật khẩu (`change-password`): mật khẩu mới tối thiểu **6 ký tự** và phải khớp `confirmPassword`.
* Quản trị viên **không được tự khóa** (`update` với `active=false`, hoặc `toggle-active`) và **không được tự xóa** (`delete`) tài khoản đang đăng nhập của chính mình.
* Xóa cứng (`delete`): nếu nhân viên đã có dữ liệu ca làm/hóa đơn liên kết, hệ thống chặn xóa và yêu cầu dùng chức năng Khóa tài khoản.
* Hỗ trợ lọc danh sách nhân viên theo từ khóa `keyword`, vai trò `roleId`, và trạng thái `status` (`all` / `active` / `locked`).

---

## 9. Quản lý Hóa đơn & Doanh thu (`OrderManageServlet` / `RevenueManageServlet`)

### BR-ORD-01: Trạng thái & Quản lý Hóa đơn (`/admin/order-manage`)
* 4 trạng thái hợp lệ của đơn hàng: `PENDING`, `PREPARING`, `COMPLETED`, `CANCELLED`.
* Quy tắc chuyển trạng thái (`POST /admin/order-manage`):
  * **Không thể hủy** (`CANCELLED`) đơn hàng đang ở trạng thái `COMPLETED` hoặc đã `CANCELLED`.
* Thống kê tổng doanh thu chỉ cộng `finalAmount` của các đơn có trạng thái `COMPLETED`.
* Hỗ trợ tìm kiếm theo mã đơn (`id`), tên khách (`customerName`), SĐT (`customerPhone`), lọc theo `status`, và phân trang **10 đơn hàng/trang**.

### BR-REV-01: Thống kê Doanh thu (`/admin/revenue`)
* Hỗ trợ bộ lọc thời gian nhanh: `today` (hôm nay), `7d` (7 ngày gần nhất), `30d` (30 ngày gần nhất), `month` (từ đầu tháng đến hôm nay), hoặc khoảng ngày tùy chọn `fromDate` – `toDate` (mặc định 7 ngày gần nhất).
* Nếu `fromDate > toDate`: hệ thống tự động hoán đổi 2 mốc ngày và hiển thị cảnh báo.
* Giá trị trung bình đơn hàng (`avgOrderValue`): `totalRevenue / completedOrders` (làm tròn `HALF_UP` về số nguyên); nếu `completedOrders == 0` thì bằng `0`.
* Hiển thị Top **5** đồ uống bán chạy nhất và tự động lấp đầy giá trị `0` cho các ngày không phát sinh doanh thu trong khoảng lọc để vẽ biểu đồ liền mạch.
