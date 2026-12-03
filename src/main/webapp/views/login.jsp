<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập — PolyCoffee</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/login.css">
</head>

<body>
    <main class="login-wrapper">
        <div class="login-card">
            <div class="brand-header">
                <div class="brand-icon" aria-hidden="true">&#9749;</div>
                <h1>PolyCoffee</h1>
                <p>Đăng nhập hệ thống quản lý quán cà phê</p>
            </div>

            <%-- Thanh chuyển qua lại đồng bộ với trang Đăng ký --%>
            <nav class="auth-tabs" aria-label="Chuyển đổi đăng nhập và đăng ký">
                <a href="${pageContext.request.contextPath}/login" class="auth-tab active" aria-current="page">Đăng nhập</a>
                <a href="${pageContext.request.contextPath}/register" class="auth-tab">Đăng ký</a>
            </nav>

            <%-- Thông báo lỗi từ LoginServlet --%>
            <c:if test="${not empty error}">
                <div class="alert alert-error" role="alert">
                    <c:out value="${error}" />
                </div>
            </c:if>

            <%-- Thông báo khi vừa đăng xuất (?logout=success) --%>
            <c:if test="${param.logout == 'success'}">
                <div class="alert alert-success" role="status">
                    Bạn đã đăng xuất khỏi hệ thống.
                </div>
            </c:if>

            <%-- Thông báo khi vừa đăng ký thành công (?register=success) --%>
            <c:if test="${param.register == 'success'}">
                <div class="alert alert-success" role="status">
                    Đăng ký tài khoản thành công! Vui lòng đăng nhập.
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="post" id="loginForm">
                <div class="form-group">
                    <label for="username">Tên đăng nhập <span aria-hidden="true">*</span></label>
                    <input type="text" id="username" name="username" class="input-control"
                        value="<c:out value='${username}'/>" placeholder="Nhập tên đăng nhập..."
                        autocomplete="username" required autofocus>
                </div>

                <div class="form-group">
                    <label for="password">Mật khẩu <span aria-hidden="true">*</span></label>
                    <div class="password-box">
                        <input type="password" id="password" name="password" class="input-control"
                            placeholder="Nhập mật khẩu..." autocomplete="current-password" required>
                        <button type="button" class="btn-toggle-pw" id="togglePwBtn"
                            onclick="togglePassword()" aria-label="Hiện hoặc ẩn mật khẩu">Hiện</button>
                    </div>
                </div>

                <button type="submit" class="btn-submit" id="submitBtn">Đăng nhập</button>
            </form>

            <div class="login-footer">
                <a href="${pageContext.request.contextPath}/">&larr; Quay về trang chủ</a>
            </div>
        </div>
    </main>

    <script>
        function togglePassword() {
            const pwInput = document.getElementById("password");
            const toggleBtn = document.getElementById("togglePwBtn");
            const show = pwInput.type === "password";
            pwInput.type = show ? "text" : "password";
            toggleBtn.textContent = show ? "Ẩn" : "Hiện";
        }

        document.getElementById("loginForm").addEventListener("submit", function () {
            const btn = document.getElementById("submitBtn");
            btn.disabled = true;
            btn.textContent = "Đang kiểm tra...";
        });
    </script>
</body>

</html>
