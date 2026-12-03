<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<fmt:setLocale value="vi_VN" />

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng &amp; Thanh toán — PolyCoffee</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cart.css">
</head>
<body>

    <!-- Thanh thông báo trên cùng -->
    <div class="top-promo-bar">
        <div class="container top-promo-inner">
            <span>🚚 MIỄN PHÍ GIAO HÀNG CHO ĐƠN TỪ 150.000Đ</span>
            <div class="top-promo-right">
                <span>📞 HOTLINE: 1900 8899</span>
                <span class="dot-sep">•</span>
                <span>🕒 07:00 - 22:30 HÀNG NGÀY</span>
            </div>
        </div>
    </div>

    <!-- Header / Navbar -->
    <header class="cart-header">
        <div class="container header-inner">
            <a href="${pageContext.request.contextPath}/home" class="brand">
                <span class="brand-logo" aria-hidden="true">☕</span>
                <span class="brand-name">POLY COFFEE</span>
            </a>

            <nav class="main-nav" aria-label="Điều hướng chính">
                <a href="${pageContext.request.contextPath}/home" class="nav-item">Trang chủ</a>
                <a href="${pageContext.request.contextPath}/home#menu-section" class="nav-item">Thực đơn</a>
                <c:if test="${sessionScope.currentRole == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-item">Quản trị</a>
                </c:if>
                <c:if test="${sessionScope.currentRole == 'STAFF'}">
                    <a href="${pageContext.request.contextPath}/pos" class="nav-item">Bán hàng POS</a>
                </c:if>
            </nav>

            <!-- Ô tìm kiếm liên kết thẳng về HomeServlet -->
            <form action="${pageContext.request.contextPath}/home" method="get" class="header-search">
                <span class="search-icon" aria-hidden="true">🔍</span>
                <input type="text" name="keyword" placeholder="Tìm cà phê, thức uống..." autocomplete="off">
            </form>

            <div class="header-actions">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <span class="user-pill" title="<c:out value='${sessionScope.currentUser.fullName}'/>">
                            👤 <c:out value="${not empty sessionScope.currentUser.fullName ? sessionScope.currentUser.fullName : sessionScope.currentUser.username}" />
                        </span>
                        <a href="${pageContext.request.contextPath}/logout" class="logout-btn">Đăng xuất</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="auth-link">
                            👤 Đăng nhập / Đăng ký
                        </a>
                    </c:otherwise>
                </c:choose>

                <a href="${pageContext.request.contextPath}/cart" class="cart-icon-link is-active" title="Giỏ hàng của bạn">
                    🛒
                    <span class="cart-count-badge">${not empty cart ? cart.totalQuantity : 0}</span>
                </a>
            </div>
        </div>
    </header>

    <!-- Phần tiêu đề trang + Thanh 3 bước -->
    <section class="cart-hero">
        <div class="container">
            <div class="cart-hero-top">
                <div>
                    <span class="eyebrow">POLY COFFEE CART EXPERIENCE</span>
                    <h1 class="page-title">Giỏ hàng &amp; Thanh toán</h1>
                </div>
                <div class="ssl-badge">
                    <span aria-hidden="true">🛡️</span>
                    <span>Bảo mật giao dịch thanh toán 100% mã hóa SSL</span>
                </div>
            </div>

            <!-- 3 bước đặt hàng -->
            <div class="checkout-steps">
                <div class="step-card ${not empty cart.items || not empty message ? 'is-done' : 'is-current'}">
                    <span class="step-circle">${not empty cart.items || not empty message ? '✓' : '1'}</span>
                    <div class="step-info">
                        <small>BƯỚC 1</small>
                        <strong>Giỏ hàng tinh hoa</strong>
                    </div>
                </div>

                <div class="step-card ${not empty message ? 'is-done' : (not empty cart.items ? 'is-current' : '')}">
                    <span class="step-circle">${not empty message ? '✓' : '2'}</span>
                    <div class="step-info">
                        <small>BƯỚC 2 ${empty message && not empty cart.items ? '• HIỆN TẠI' : ''}</small>
                        <strong>Thông tin &amp; Thanh toán</strong>
                    </div>
                </div>

                <div class="step-card ${not empty message ? 'is-current' : ''}">
                    <span class="step-circle">3</span>
                    <div class="step-info">
                        <small>BƯỚC 3 ${not empty message ? '• HOÀN TẤT' : ''}</small>
                        <strong>Hoàn tất &amp; Thưởng thức</strong>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Nội dung chính 2 cột -->
    <main class="cart-main">
        <div class="container">

            <!-- Thông báo thành công / lỗi từ CartController -->
            <c:if test="${not empty message}">
                <div class="alert alert-success">
                    <div>
                        <strong>🎉 <c:out value="${message}" /></strong>
                        <p>Đơn hàng của bạn đã được ghi nhận vào hệ thống PolyCoffee.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/home#menu-section" class="btn-outline-dark">
                        Tiếp tục chọn món
                    </a>
                </div>
            </c:if>

            <c:if test="${not empty error}">
                <div class="alert alert-error">
                    <span>⚠️ <c:out value="${error}" /></span>
                </div>
            </c:if>

            <div class="cart-layout">
                <!-- CỘT TRÁI: Danh sách món trong giỏ -->
                <section class="cart-items-panel">
                    <div class="panel-header">
                        <div class="panel-title-wrap">
                            <span class="title-bar"></span>
                            <h2>Món đã chọn trong giỏ (${not empty cart ? cart.totalQuantity : 0})</h2>
                        </div>
                        <div class="panel-header-actions">
                            <a href="${pageContext.request.contextPath}/home#menu-section" class="back-menu-link">
                                ← Chọn thêm thức uống
                            </a>
                            <c:if test="${not empty cart.items}">
                                <form action="${pageContext.request.contextPath}/cart" method="post"
                                      onsubmit="return confirm('Bạn có chắc muốn xóa toàn bộ giỏ hàng?');">
                                    <input type="hidden" name="action" value="clear">
                                    <button type="submit" class="clear-cart-btn">Xóa tất cả</button>
                                </form>
                            </c:if>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty cart.items}">
                            <div class="empty-cart-box">
                                <div class="empty-cart-icon" aria-hidden="true">☕</div>
                                <h3>Giỏ hàng của bạn đang trống</h3>
                                <p>Hãy ghé thực đơn PolyCoffee để chọn cho mình ly cà phê hoặc trà trái cây yêu thích nhé.</p>
                                <a href="${pageContext.request.contextPath}/home#menu-section" class="btn-espresso">
                                    Khám phá thực đơn ngay →
                                </a>
                            </div>
                        </c:when>

                        <c:otherwise>
                            <div class="cart-item-list">
                                <c:forEach var="item" items="${cart.items}">
                                    <!-- Xử lý đường dẫn ảnh giống product-card.jsp -->
                                    <c:set var="imgSrc" value="" />
                                    <c:if test="${not empty item.imageUrl}">
                                        <c:set var="ctxPrefix" value="${pageContext.request.contextPath}/" />
                                        <c:choose>
                                            <c:when test="${fn:startsWith(item.imageUrl, 'http://') || fn:startsWith(item.imageUrl, 'https://') || fn:startsWith(item.imageUrl, ctxPrefix)}">
                                                <c:set var="imgSrc" value="${item.imageUrl}" />
                                            </c:when>
                                            <c:when test="${fn:startsWith(item.imageUrl, '/')}">
                                                <c:set var="imgSrc" value="${pageContext.request.contextPath}${item.imageUrl}" />
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="imgSrc" value="${pageContext.request.contextPath}/${item.imageUrl}" />
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>

                                    <div class="cart-item-card">
                                        <!-- Ảnh sản phẩm -->
                                        <div class="item-thumb">
                                            <c:choose>
                                                <c:when test="${not empty imgSrc}">
                                                    <img src="${fn:escapeXml(imgSrc)}"
                                                         alt="${fn:escapeXml(item.productName)}"
                                                         onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                                                    <div class="item-thumb-fallback" style="display:none;">☕</div>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="item-thumb-fallback">☕</div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>

                                        <!-- Thông tin món -->
                                        <div class="item-details">
                                            <div class="item-name-row">
                                                <span class="item-tag">SIZE ${fn:escapeXml(item.size)}</span>
                                                <h3 class="item-name">
                                                    <c:out value="${item.productName}" />
                                                </h3>
                                            </div>
                                            <p class="item-options">
                                                Size <c:out value="${item.size}" />
                                                • <c:out value="${item.sugarLevel}" /> Đường
                                                • <c:out value="${item.iceLevel}" /> Đá
                                            </p>
                                            <span class="item-unit-price">
                                                <fmt:formatNumber value="${item.unitPrice}" type="number" maxFractionDigits="0" groupingUsed="true" />đ
                                            </span>
                                        </div>

                                        <!-- Bộ tăng giảm số lượng (Action: update) -->
                                        <div class="item-qty-control">
                                            <form action="${pageContext.request.contextPath}/cart" method="post" class="inline-form">
                                                <input type="hidden" name="action" value="update">
                                                <input type="hidden" name="productSizeId" value="${item.productSizeId}">
                                                <input type="hidden" name="sugarLevel" value="${fn:escapeXml(item.sugarLevel)}">
                                                <input type="hidden" name="iceLevel" value="${fn:escapeXml(item.iceLevel)}">
                                                <input type="hidden" name="quantity" value="${item.quantity - 1}">
                                                <button type="submit" class="qty-btn" title="Giảm số lượng">−</button>
                                            </form>

                                            <span class="qty-value">${item.quantity}</span>

                                            <form action="${pageContext.request.contextPath}/cart" method="post" class="inline-form">
                                                <input type="hidden" name="action" value="update">
                                                <input type="hidden" name="productSizeId" value="${item.productSizeId}">
                                                <input type="hidden" name="sugarLevel" value="${fn:escapeXml(item.sugarLevel)}">
                                                <input type="hidden" name="iceLevel" value="${fn:escapeXml(item.iceLevel)}">
                                                <input type="hidden" name="quantity" value="${item.quantity + 1}">
                                                <button type="submit" class="qty-btn" title="Tăng số lượng">+</button>
                                            </form>
                                        </div>

                                        <!-- Thành tiền -->
                                        <div class="item-subtotal">
                                            <fmt:formatNumber value="${item.subtotal}" type="number" maxFractionDigits="0" groupingUsed="true" />đ
                                        </div>

                                        <!-- Nút xóa dòng (Action: delete) -->
                                        <form action="${pageContext.request.contextPath}/cart" method="post" class="inline-form">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="productSizeId" value="${item.productSizeId}">
                                            <input type="hidden" name="sugarLevel" value="${fn:escapeXml(item.sugarLevel)}">
                                            <input type="hidden" name="iceLevel" value="${fn:escapeXml(item.iceLevel)}">
                                            <button type="submit" class="remove-item-btn" title="Xóa món này" aria-label="Xóa món">🗑</button>
                                        </form>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>

                <!-- CỘT PHẢI: Tóm tắt đơn hàng & Form đặt hàng -->
                <aside class="order-summary-panel">
                    <div class="summary-header">
                        <h2>Tóm tắt đơn hàng</h2>
                        <span class="poly-cart-pill">Poly Cart</span>
                    </div>

                    <form action="${pageContext.request.contextPath}/cart" method="post" class="checkout-form">
                        <input type="hidden" name="action" value="checkout">

                        <!-- Thông tin người nhận (gửi lên CartController.doCheckout) -->
                        <div class="form-section">
                            <label class="form-label" for="customerName">Họ tên người nhận *</label>
                            <input type="text" id="customerName" name="customerName" class="form-input"
                                   value="${fn:escapeXml(not empty sessionScope.currentUser ? sessionScope.currentUser.fullName : '')}"
                                   placeholder="Nhập họ tên của bạn" required>

                            <label class="form-label" for="customerPhone">Số điện thoại *</label>
                            <input type="tel" id="customerPhone" name="customerPhone" class="form-input"
                                   value="${fn:escapeXml(not empty sessionScope.currentUser ? sessionScope.currentUser.phone : '')}"
                                   placeholder="Ví dụ: 0901234567" required>

                            <label class="form-label" for="paymentMethod">Phương thức thanh toán</label>
                            <select id="paymentMethod" name="paymentMethod" class="form-input">
                                <option value="CASH">Tiền mặt khi nhận hàng (COD)</option>
                                <option value="BANK_TRANSFER">Chuyển khoản / QR Banking</option>
                            </select>

                            <label class="form-label" for="note">Địa chỉ giao hàng / Ghi chú</label>
                            <textarea id="note" name="note" rows="2" class="form-input form-textarea"
                                      placeholder="Ví dụ: Tòa nhà FPoly, ít đá giúp mình..."></textarea>
                        </div>

                        <div class="summary-divider"></div>

                        <!-- Bảng tính tiền -->
                        <c:set var="totalAmt" value="${not empty cart ? cart.totalAmount : 0}" />
                        <div class="summary-rows">
                            <div class="summary-row">
                                <span>Tạm tính đồ uống</span>
                                <strong>
                                    <fmt:formatNumber value="${totalAmt}" type="number" maxFractionDigits="0" groupingUsed="true" />đ
                                </strong>
                            </div>
                            <div class="summary-row">
                                <span>
                                    Phí giao hàng
                                    <small class="sub-hint">Miễn phí đơn từ 150k</small>
                                </span>
                                <strong>
                                    <c:choose>
                                        <c:when test="${totalAmt >= 150000 || empty cart.items}">0đ</c:when>
                                        <c:otherwise>Tính khi giao</c:otherwise>
                                    </c:choose>
                                </strong>
                            </div>
                        </div>

                        <div class="summary-divider"></div>

                        <div class="summary-total-block">
                            <div class="total-top-line">
                                <span class="total-label">TỔNG THANH TOÁN</span>
                                <span class="vat-note">(Đã gồm 8% VAT)</span>
                            </div>
                            <div class="total-amount-text">
                                <fmt:formatNumber value="${totalAmt}" type="number" maxFractionDigits="0" groupingUsed="true" />đ
                            </div>
                        </div>

                        <button type="submit" class="confirm-order-btn" ${empty cart.items ? 'disabled' : ''}>
                            XÁC NHẬN ĐẶT HÀNG NGAY →
                        </button>
                    </form>
                </aside>
            </div>
        </div>
    </main>

    <!-- Footer -->
    <footer class="cart-footer">
        <div class="container footer-inner">
            <div>
                <strong>PolyCoffee</strong>
                <p>Hệ thống đặt món &amp; phục vụ cà phê nguyên bản JAV102.</p>
            </div>
            <div class="footer-links">
                <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
                <a href="${pageContext.request.contextPath}/home#menu-section">Thực đơn</a>
                <a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
            </div>
        </div>
    </footer>

</body>
</html>