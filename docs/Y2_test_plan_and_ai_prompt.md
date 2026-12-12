# Y2 — TEST PLAN & MINH CHỨNG PROMPT GEN AI + RAG (`PolyCoffee`)

## 1. Test Plan ngắn gọn (PolyCoffee — Servlet / JSP)

### 1.1. Mục tiêu & Phạm vi kiểm thử
* **Sản phẩm kiểm thử:** Ứng dụng web quản lý quán cà phê **PolyCoffee** (Java JDK 25, Jakarta Servlet 6.1, JSP/JSTL 3.0, PostgreSQL Supabase, Apache Tomcat 11).
* **Nguồn đặc tả nghiệp vụ (RAG Context):** `BUSINESS_RULES.md` (9 nhóm quy tắc `BR-AUTH`, `BR-HOME`, `BR-CART`, `BR-VOUCH`, `BR-LOYALTY`, `BR-CHECKOUT`, `BR-POS`, `BR-CAT`, `BR-PROD`, `BR-USER`, `BR-ORD`, `BR-REV`).
* **Phạm vi 3 tầng kiểm thử:**
  1. **Unit Test (JUnit 5 — Y3):** Kiểm thử logic độc lập tầng DAO/Util (`VoucherDAO`, `CartDAO`, `CartItemDAO`, `AuthUtil`, quy đổi điểm tích lũy) — không phụ thuộc giao diện và DB.
  2. **Servlet / Integration & Group Test (TestNG — Y4/Y5):** Kiểm thử các Servlet/Filter (`LoginServlet`, `RegisterServlet`, `LogoutServlet`, `AuthFilter`, `ProductManageServlet`, `OrderManageServlet`) bằng Mockito, phân nhóm `smoke` và `regression`.
  3. **E2E UI Automation Test (Selenium WebDriver + POM — Y4):** Kiểm thử luồng giao diện thật trên Chrome (Đăng ký, Đăng nhập/Đăng xuất, CRUD + Tìm kiếm Sản phẩm, Data-Driven với `@DataProvider`, tự động chụp screenshot khi fail/pass).

### 1.2. Kỹ thuật thiết kế Test Case áp dụng
* **Phân vùng tương đương (Equivalence Partitioning - EP):** Phân tách input hợp lệ / không hợp lệ cho `username`, `phone`, `email`, `price`, `voucher`.
* **Phân tích giá trị biên (Boundary Value Analysis - BVA):** Kiểm tra các mốc biên `username` (3, 4, 30 ký tự), `password` (5, 6 ký tự), `minOrderValue - 1` / `== minOrderValue`, `loyaltyPoints` (`9999đ` -> 0 điểm, `10000đ` -> 1 điểm), `quantity <= 0`.
* **Kiểm thử phủ định (Negative Testing):** Voucher null/hết hạn/hết lượt/tạm ngưng, tài khoản bị khóa, sai mật khẩu, thiếu trường bắt buộc, `price <= 0`.
* **Chuyển đổi trạng thái (State Transition):** Đơn hàng `PENDING -> PREPARING -> COMPLETED`, chặn chuyển `COMPLETED -> CANCELLED`.

### 1.3. Tiêu chí hoàn thành (Exit Criteria)
* 100% Test Case JUnit 5 (41 test executions) và TestNG `smoke` (7 test methods) **Pass** trên local và GitHub Actions CI.
* Selenium POM chạy tự động đầy đủ luồng Register, Login, CRUD Sản phẩm, có `@DataProvider` và tự động lưu screenshot vào `docs/test/success/selenium/` hoặc `docs/test/fail/selenium/`.

---

## 2. Minh chứng sử dụng Gen AI + RAG (Prompt -> Bản AI sinh ra -> Bản chỉnh sửa)

### 2.1. Prompt gốc gửi cho Gen AI (nạp `BUSINESS_RULES.md` làm ngữ cảnh)
> *"Dựa vào file `BUSINESS_RULES.md` của dự án PolyCoffee và mẫu `testcase.md`, hãy thiết kế bộ Test Case bao quát 100% các trường hợp chức năng, áp dụng phân vùng tương đương (EP), giá trị biên (BVA), negative test và state transition. Chia rõ 3 phần: JUnit 5 (>= 12 TC), TestNG (>= 8 TC, có group smoke/regression), Selenium E2E (>= 8 TC)."*

### 2.2. Phiên bản AI sinh ra ban đầu (Draft)
* AI sinh ra **82 Test Cases** trong `testcase.md` (30 JUnit + 32 TestNG + 20 Selenium), bao phủ cả các chức năng `checkout.jsp` và `pos-checkout.jsp`.
* Tên package đề xuất ban đầu là `com.polycoffee.junit`, `com.polycoffee.testng`, `com.polycoffee.selenium`.

### 2.3. Phiên bản sinh viên rà soát & chỉnh sửa (Final)
Sau khi đối chiếu lại mã nguồn thực tế của project PolyCoffee, sinh viên đã điều chỉnh các điểm sau:
1. **Điều chỉnh phạm vi UI Selenium theo JSP có thật:** Trong `src/main/webapp/views/` hiện chưa có `checkout.jsp` và `pos-checkout.jsp`, nên tập trung viết kịch bản Selenium cho các trang đã hoàn thiện (`register.jsp`, `login.jsp`, `product-manage.jsp`, `home.jsp`).
2. **Đồng bộ cấu trúc package & Maven:** Giữ package ngắn gọn (`junit`, `TestNG`, `Selenium.pages`, `Selenium.tests`) khớp với cấu trúc package phẳng (`controller`, `DAO`, `entity`, `utils`) của dự án.
3. **Bổ sung kỹ thuật Y4 cho Selenium:** Bổ sung thêm kịch bản Data-Driven Testing với `@DataProvider`, phân nhóm `groups` + ràng buộc `dependsOnMethods`, và cơ chế tự động chụp ảnh màn hình khi test thất bại (`docs/test/fail/selenium/`) hoặc thành công (`docs/test/success/selenium/`).
