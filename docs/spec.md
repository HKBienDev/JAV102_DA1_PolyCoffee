# Feature Spec: Đồng bộ Giỏ hàng theo Session & Tài khoản (`cart-sync`)

## 1. Bối cảnh & Vấn đề hiện tại
- `home.jsp` trước đây dùng `localStorage` (`polycoffee_cart`) nên số lượng không đồng bộ với `HttpSession` (`customerCart`) của `CartController` và không reset khi đóng trình duyệt/đổi phiên.
- Khi người dùng thêm món lúc chưa đăng nhập rồi mới đăng nhập, giỏ hàng chưa được gắn/lưu theo tài khoản.

## 2. User Flows
1. **Khách chưa đăng nhập thêm món ở `/home`**:
   - Bấm "Thêm vào giỏ" $\rightarrow$ gửi `POST /cart` (`action=add`) lên `CartController` $\rightarrow$ lưu vào `sessionScope.customerCart`.
   - Badge `#navCartBadge` hiển thị `sessionScope.customerCart.totalQuantity`.
   - Truy cập `/cart` hiển thị đầy đủ các món vừa thêm.
   - Đóng trình duyệt / hết phiên (hoặc mở trình duyệt khác) $\rightarrow$ session mới $\rightarrow$ badge về `0`.
2. **Khách chưa đăng nhập đã thêm món, sau đó đăng nhập (`/login`)**:
   - `LoginServlet` gọi `req.changeSessionId()` (giữ nguyên `customerCart` trong session) và gắn/gộp giỏ hàng vào tài khoản đang đăng nhập (`userId`), để khi đăng nhập lại ở phiên khác vẫn giữ giỏ hàng của tài khoản đó.

## 3. Edge Cases & Ràng buộc
- **Chống sai dữ liệu**: `productSizeId <= 0` hoặc `quantity <= 0` $\rightarrow$ không cộng badge, trả lỗi rõ ràng.
- **Bảo mật (`hardened-backend-security`)**: Chỉ lưu/đọc giỏ hàng gắn với `currentUser.getId()` từ session đã xác thực; không nhận `userId` từ client.
- **Ponytail**: Tái sử dụng `CartDAO` / `CartItemDAO` và `CartController` hiện có, không cài thêm thư viện ngoài.

## 4. Tiêu chí nghiệm thu (Acceptance Criteria)
- **AC-01**: Chưa đăng nhập, bấm thêm 1 món ở `/home` $\rightarrow$ `#navCartBadge` tăng lên 1; vào `/cart` thấy đúng món đó.
- **AC-02**: Mở trình duyệt khác (hoặc xóa cookie/session) $\rightarrow$ `#navCartBadge` là `0`.
- **AC-03**: Chưa đăng nhập thêm món A $\rightarrow$ đăng nhập tài khoản X $\rightarrow$ giỏ hàng vẫn có món A và được lưu gắn với tài khoản X.
- **AC-04**: Đăng xuất rồi đăng nhập lại tài khoản X $\rightarrow$ giỏ hàng khôi phục đúng các món của tài khoản X.
