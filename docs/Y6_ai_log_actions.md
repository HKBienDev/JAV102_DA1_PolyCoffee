# Y6 — NHẬT KÝ SỬ DỤNG AI & MINH CHỨNG QUÁ TRÌNH THỰC HIỆN (`Y6_ai_log_actions.md`)

> **Dự án:** PolyCoffee (Java JDK 25, Jakarta Servlet 6.1, JSP/JSTL 3.0, PostgreSQL Supabase, Maven)  
> **Công cụ AI sử dụng:** Google Antigravity  
> **Phạm vi ghi nhận:** Toàn bộ 5 giai đoạn bắt buộc theo Yêu cầu Y6 của Assignment + Lịch sử tương tác thực tế.

---

## 1. Giai đoạn 1: Thiết kế Business Rules, Test Plan & Test Case (Gen AI + RAG)

* **Prompt gửi AI:**
  1. *"Dựa vào file mẫu `BUSINESS_RULES.md`, hãy viết file tương tự cho project PolyCoffee hiện tại để làm đầu vào cho Gen AI + RAG ở Yêu cầu Y2."*
  2. *"Dựa vào `BUSINESS_RULES.md` và mẫu `testcase.md`, hãy sinh bộ Test Case bao quát 100% các trường hợp (EP, BVA, Negative, State Transition), chia rõ JUnit 5, TestNG (có group smoke) và Selenium."*
* **Kết quả AI sinh ra:**
  * File `BUSINESS_RULES.md` gồm 9 nhóm quy tắc nghiệp vụ (`BR-AUTH`, `BR-HOME`, `BR-CART`, `BR-VOUCH`, `BR-LOYALTY`, `BR-CHECKOUT`, `BR-POS`, `BR-CAT`, `BR-PROD`, `BR-USER`, `BR-ORD`, `BR-REV`).
  * File `testcase.md` gồm **82 Test Cases** (30 JUnit 5 + 32 TestNG + 20 Selenium) và `docs/Y2_test_plan_and_ai_prompt.md`.
* **Bản sinh viên rà soát & chỉnh sửa:**
  * Rà soát lại danh sách JSP thực tế trong `src/main/webapp/views/` (chưa có `checkout.jsp`, `pos-checkout.jsp`) để tập trung kịch bản Selenium vào các trang đã hoạt động (`register.jsp`, `login.jsp`, `product-manage.jsp`, `home.jsp`).

---

## 2. Giai đoạn 2: Viết Unit Test (JUnit 5), TestNG & Selenium Page Object Model

* **Prompt gửi AI:**
  * *"Hướng dẫn tôi viết 4 file JUnit 5 (`VoucherDAOTest`, `CartDAOTest`, `LoyaltyPointTest`, `AuthUtilTest`) có dùng `@ParameterizedTest` và Mockito."*
  * *"Tạo các file thuộc Selenium theo mô hình POM vào folder `Selenium` và các file TestNG kèm `testng.xml`."*
  * *"Bổ sung Y4 với `@DataProvider`, `groups`, `dependsOnMethods` và tự động chụp screenshot khi fail/pass."*
* **Code AI sinh ra vs Code cuối cùng:**
  * **JUnit 5 (`src/test/java/junit/`):** 4 file (`VoucherDAOTest.java`, `CartDAOTest.java`, `LoyaltyPointTest.java`, `AuthUtilTest.java`) — chạy thực tế **41/41 Pass** (`mvn test -Pjunit`).
  * **TestNG (`src/test/java/TestNG/` + `testng.xml`):** 3 file (`AuthServletTestNG.java`, `AuthFilterTestNG.java`, `ProductAndOrderServletTestNG.java`) — chạy thực tế **7/7 smoke tests Pass** (`mvn test -Ptestng`).
  * **Selenium POM (`src/test/java/Selenium/`):**
    * `pages/`: `BasePage.java`, `RegisterPage.java`, `LoginPage.java`, `ProductManagePage.java` (khớp đúng ID/CSS thực tế trong JSP: `#fullName`, `#username`, `#phone`, `#submitBtn`, `#clientError`, `#categoryId`, `#price`, ...).
    * `tests/`: `BaseSeleniumTest.java`, `AuthSeleniumTest.java`, `ProductCrudSeleniumTest.java`, `SeleniumDataDrivenTestNG.java` (có `@DataProvider`, `groups`, `dependsOnMethods`, tự động chụp screenshot vào `docs/test/fail/selenium/` hoặc `docs/test/success/selenium/`).

---

## 3. Giai đoạn 3: Xử lý lỗi & Debug (Đưa Stack Trace cho AI phân tích)

| # | Log lỗi gặp phải | Phân tích của AI | Cách khắc phục đã áp dụng |
| :--- | :--- | :--- | :--- |
| 1 | `cannot find symbol: method builder() / getName()` khi chạy `mvn clean package` | Từ JDK 23+/25, `javac` tắt tự động chạy Annotation Processor nên Lombok không sinh getter/builder. | Thêm `<annotationProcessorPaths>` cho `lombok 1.18.48` vào `maven-compiler-plugin` trong `pom.xml` -> `BUILD SUCCESS`. |
| 2 | `there is no POM in this directory (D:\JAV102_PolyCoffee)` | Terminal đang đứng ở thư mục cha thay vì thư mục chứa `pom.xml`. | Chạy `cd PolyCoffee` trước khi chạy lệnh Maven. |
| 3 | `Using auto detected provider JUnitPlatformProvider` khi chạy `-Ptestng` | Có cả JUnit 5 và TestNG nên Surefire ưu tiên JUnit 5. | Thêm `<dependencies>` (`surefire-testng 3.5.2`) vào profile `testng` trong `pom.xml`. |
| 4 | `Java 25 (69) is not supported by the current version of Byte Buddy` | Mockito `5.14.2` đi kèm Byte Buddy cũ hơn Java 25. | Nâng `mockito-core` & `mockito-junit-jupiter` lên `5.20.0` (hỗ trợ chính thức Java 25) -> TestNG Pass 7/7. |
| 5 | `net::ERR_CONNECTION_REFUSED` khi chạy `mvn test -Pselenium` | ChromeDriver chạy thành công (khớp Chrome 158) nhưng Tomcat 11 chưa được Start. | Khởi động Tomcat 11 trong Eclipse rồi chạy lại `mvn test -Pselenium`. |
| 6 | `class file version 69.0 ... only recognizes up to 65.0` khi chạy bằng CMD | CMD dùng JDK 21 trong khi `target/` biên dịch bằng JDK 25. | Chạy trong PowerShell (JDK 25) hoặc trỏ `JAVA_HOME` về JDK 25. |
| 7 | `Error: EPERM: operation not permitted, rename` | Windows khóa thư mục đang mở và không cho đổi tên chỉ khác hoa/thường (`Selenium` -> `selenium`). | Giữ nguyên tên thư mục `Selenium` và cập nhật `<include>**/Selenium/**/*Test.java</include>` trong `pom.xml`. |

---

## 4. Giai đoạn 4: Viết GitHub Actions CI/CD (Yêu cầu Y5)

* **File đã tạo:** `.github/workflows/ci.yml`
* **Giải thích từng bước trong workflow:**
  1. `on: [push, pull_request, workflow_dispatch]`: Tự động kích hoạt khi đẩy code lên nhánh `main` / `test/**` hoặc tạo Pull Request.
  2. `actions/setup-java@v4` với `java-version: '25'` và `cache: 'maven'`: Đồng bộ đúng JDK 25 với `<release>25</release>` trong `pom.xml` và tăng tốc tải thư viện.
  3. `mvn test -Pjunit` + `mvn surefire-report:report-only`: Chạy toàn bộ 41 unit test JUnit 5 và sinh báo cáo HTML.
  4. `mvn test -Ptestng`: Chạy bộ `smoke` theo `testng.xml`.
  5. `actions/upload-artifact@v4` (`if: always()`): Tự động upload 3 Artifacts (`junit-surefire-report`, `testng-html-report`, `polycoffee-war`) để giảng viên kiểm tra và tải về ngay trên tab **Actions**.

---

## 5. Giai đoạn 5: Tối ưu & Review Code

| Đề xuất cải tiến từ AI | Quyết định của sinh viên | Lý do |
| :--- | :--- | :--- |
| Tách 3 công cụ test bằng Maven `<profiles>` (`-Pjunit`, `-Ptestng`, `-Pselenium`) và gắn `<scope>test</scope>`. | **Chấp nhận** | Không làm phình file `.war` deploy Tomcat, không gây xung đột JUnit 5 & TestNG, tránh Selenium lỗi trên GitHub Actions. |
| Không sửa đổi code sản phẩm gốc (`src/main/java/*`), dùng Reflection inject mock DAO trong TestNG. | **Chấp nhận** | Tuân thủ đúng quy tắc làm việc nhóm trong `README.md`, không ảnh hưởng các thành viên khác. |
| Nâng Mockito lên `5.20.0` thay vì dùng cờ `-Dnet.bytebuddy.experimental=true`. | **Chấp nhận** | Đảm bảo hỗ trợ chính thức Java 25, sạch sẽ và ổn định lâu dài. |
| Bổ sung `SeleniumDataDrivenTestNG.java` song song với các file Selenium JUnit đã có. | **Chấp nhận** | Không xóa code đang chạy tốt, đồng thời đáp ứng đủ `@DataProvider`, `groups`, `dependsOnMethods` và auto-screenshot của Y4. |
