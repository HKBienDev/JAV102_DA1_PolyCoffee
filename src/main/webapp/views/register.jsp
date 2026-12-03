<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Đăng ký tài khoản — PolyCoffee</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/login.css">
        </head>

        <body>
            <main class="login-wrapper register-wrapper">
                <div class="login-card">
                    <div class="brand-header">
                        <div class="brand-icon" aria-hidden="true">&#9749;</div>
                        <h1>PolyCoffee</h1>
                        <p>Tạo tài khoản khách hàng mới</p>
                    </div>

                    <%-- Thanh chuyển qua lại giữa Đăng nhập & Đăng ký --%>
                        <nav class="auth-tabs" aria-label="Chuyển đổi đăng nhập và đăng ký">
                            <a href="${pageContext.request.contextPath}/login" class="auth-tab">Đăng nhập</a>
                            <a href="${pageContext.request.contextPath}/register" class="auth-tab active"
                                aria-current="page">Đăng ký</a>
                        </nav>

                        <%-- Trạng thái lỗi từ RegisterServlet hoặc kiểm tra client --%>
                            <c:if test="${not empty error}">
                                <div class="alert alert-error" role="alert">
                                    <c:out value="${error}" />
                                </div>
                            </c:if>
                            <div id="clientError" class="alert alert-error" role="alert" style="display: none;"></div>

                            <form action="${pageContext.request.contextPath}/register" method="post" id="registerForm">
                                <div class="form-group">
                                    <label for="fullName">Họ và tên <span aria-hidden="true">*</span></label>
                                    <input type="text" id="fullName" name="fullName" class="input-control"
                                        value="<c:out value='${param.fullName}'/>" placeholder="Nguyễn Văn A"
                                        autocomplete="name" required autofocus>
                                </div>

                                <div class="form-row">
                                    <div class="form-group">
                                        <label for="username">Tên đăng nhập <span aria-hidden="true">*</span></label>
                                        <input type="text" id="username" name="username" class="input-control"
                                            value="<c:out value='${param.username}'/>"
                                            placeholder="4–30 ký tự, không dấu cách" autocomplete="username"
                                            minlength="4" maxlength="30" required>
                                    </div>

                                    <div class="form-group">
                                        <label for="phone">Số điện thoại <span aria-hidden="true">*</span></label>
                                        <input type="tel" id="phone" name="phone" class="input-control"
                                            value="<c:out value='${param.phone}'/>" placeholder="09xxxxxxxx"
                                            autocomplete="tel" pattern="^0[0-9]{9,10}$" required>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label for="email">Email (tùy chọn)</label>
                                    <input type="email" id="email" name="email" class="input-control"
                                        value="<c:out value='${param.email}'/>" placeholder="example@email.com"
                                        autocomplete="email">
                                </div>

                                <div class="form-row">
                                    <div class="form-group">
                                        <label for="password">Mật khẩu <span aria-hidden="true">*</span></label>
                                        <div class="password-box">
                                            <input type="password" id="password" name="password" class="input-control"
                                                placeholder="Tối thiểu 6 ký tự" autocomplete="new-password"
                                                minlength="6" required>
                                            <button type="button" class="btn-toggle-pw"
                                                onclick="togglePw('password', this)"
                                                aria-label="Hiện hoặc ẩn mật khẩu">Hiện</button>
                                        </div>
                                    </div>

                                    <div class="form-group">
                                        <label for="confirmPassword">Xác nhận mật khẩu <span
                                                aria-hidden="true">*</span></label>
                                        <div class="password-box">
                                            <input type="password" id="confirmPassword" name="confirmPassword"
                                                class="input-control" placeholder="Nhập lại mật khẩu"
                                                autocomplete="new-password" minlength="6" required>
                                            <button type="button" class="btn-toggle-pw"
                                                onclick="togglePw('confirmPassword', this)"
                                                aria-label="Hiện hoặc ẩn xác nhận mật khẩu">Hiện</button>
                                        </div>
                                    </div>
                                </div>

                                <button type="submit" class="btn-submit" id="submitBtn">Đăng ký tài khoản</button>
                            </form>

                            <div class="login-footer">
                                <a href="${pageContext.request.contextPath}/">&larr; Quay về trang chủ</a>
                            </div>
                </div>
            </main>

            <script>
                function togglePw(inputId, btn) {
                    const input = document.getElementById(inputId);
                    const show = input.type === "password";
                    input.type = show ? "text" : "password";
                    btn.textContent = show ? "Ẩn" : "Hiện";
                }

                document.getElementById("registerForm").addEventListener("submit", function (e) {
                    const pw = document.getElementById("password").value;
                    const confirmPw = document.getElementById("confirmPassword").value;
                    const errBox = document.getElementById("clientError");

                    if (pw !== confirmPw) {
                        e.preventDefault();
                        errBox.textContent = "Mật khẩu xác nhận không khớp!";
                        errBox.style.display = "block";
                        document.getElementById("confirmPassword").focus();
                        return;
                    }

                    errBox.style.display = "none";
                    const btn = document.getElementById("submitBtn");
                    btn.disabled = true;
                    btn.textContent = "Đang tạo tài khoản...";
                });
            </script>
        </body>

        </html>