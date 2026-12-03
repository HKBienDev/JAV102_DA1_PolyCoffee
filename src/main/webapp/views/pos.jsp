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
    <title>Bán hàng tại quầy (POS) — PolyCoffee</title>
    <style>
        :root {
            --bg-page: #f5f1ed;
            --bg-card: #ffffff;
            --bg-soft: #fcf8f5;
            --espresso: #4a2318;
            --espresso-dark: #2f140d;
            --caramel: #9e6b58;
            --accent: #c68b59;
            --text-main: #2d1e19;
            --text-muted: #78665f;
            --border-soft: #e7dbd3;
            --shadow-sm: 0 4px 14px rgba(74, 35, 24, 0.06);
        }

        * {
            box-sizing: border-box;
            font-family: "Segoe UI", Arial, sans-serif;
        }

        body {
            margin: 0;
            background-color: var(--bg-page);
            color: var(--text-main);
        }

        a {
            text-decoration: none;
            color: inherit;
        }

        /* Header POS */
        .pos-header {
            position: sticky;
            top: 0;
            z-index: 30;
            background-color: var(--espresso-dark);
            color: #ffffff;
            padding: 10px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.16);
        }

        .pos-brand {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 18px;
            font-weight: 700;
        }

        .pos-brand-badge {
            font-size: 11px;
            background-color: var(--accent);
            color: #24120b;
            padding: 3px 8px;
            border-radius: 999px;
            font-weight: 800;
        }

        .pos-header-right {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
        }

        .staff-badge {
            background-color: rgba(255, 255, 255, 0.12);
            padding: 6px 12px;
            border-radius: 999px;
            font-size: 13px;
        }

        .header-btn {
            font-size: 13px;
            font-weight: 600;
            padding: 7px 12px;
            border-radius: 8px;
            background-color: rgba(255, 255, 255, 0.14);
            color: #ffffff;
            transition: background-color 0.15s ease;
        }

        .header-btn:hover {
            background-color: rgba(255, 255, 255, 0.24);
        }

        .header-btn.logout {
            background-color: #b71c1c;
        }

        /* Layout 2 cột POS */
        .pos-workspace {
            display: grid;
            grid-template-columns: 1.65fr 1fr;
            gap: 20px;
            padding: 20px 24px;
            max-width: 1440px;
            margin: 0 auto;
            align-items: start;
        }

        /* Alerts */
        .alert {
            padding: 12px 16px;
            border-radius: 10px;
            margin: 14px 24px 0;
            font-size: 14px;
            font-weight: 600;
        }

        .alert-success {
            background-color: #e8f5e9;
            border: 1px solid #c8e6c9;
            color: #1b5e20;
        }

        .alert-error {
            background-color: #ffebee;
            border: 1px solid #ffcdd2;
            color: #b71c1c;
        }

        /* Cột trái: Thực đơn POS */
        .menu-panel {
            background-color: var(--bg-card);
            border: 1px solid var(--border-soft);
            border-radius: 16px;
            padding: 18px;
            box-shadow: var(--shadow-sm);
        }

        .menu-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 14px;
        }

        .menu-toolbar h2 {
            margin: 0;
            font-size: 18px;
            color: var(--espresso);
        }

        .pos-search-input {
            padding: 8px 14px;
            border: 1px solid var(--border-soft);
            border-radius: 999px;
            background-color: var(--bg-soft);
            font-size: 13.5px;
            min-width: 240px;
            outline: none;
        }

        .pos-search-input:focus {
            border-color: var(--espresso);
        }

        /* Lọc danh mục */
        .category-tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 14px;
        }

        .cat-pill {
            padding: 7px 14px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 600;
            background-color: var(--bg-soft);
            border: 1px solid var(--border-soft);
            color: var(--text-main);
        }

        .cat-pill.is-active {
            background-color: var(--espresso);
            border-color: var(--espresso);
            color: #ffffff;
        }

        /* Thanh chọn nhanh Đường / Đá */
        .quick-options-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
            align-items: center;
            background-color: var(--bg-soft);
            border: 1px solid var(--border-soft);
            border-radius: 12px;
            padding: 10px 14px;
            margin-bottom: 16px;
            font-size: 13px;
        }

        .opt-group {
            display: flex;
            align-items: center;
            gap: 6px;
            flex-wrap: wrap;
        }

        .opt-group strong {
            color: var(--espresso);
            margin-right: 4px;
        }

        .opt-btn {
            border: 1px solid var(--border-soft);
            background-color: #ffffff;
            color: var(--text-main);
            padding: 4px 10px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .opt-btn.is-active {
            background-color: var(--caramel);
            border-color: var(--caramel);
            color: #ffffff;
        }

        /* Grid sản phẩm */
        .pos-product-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(205px, 1fr));
            gap: 14px;
        }

        .pos-product-card {
            background-color: var(--bg-soft);
            border: 1px solid var(--border-soft);
            border-radius: 14px;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .pos-card-media {
            height: 120px;
            background-color: #eadcd4;
            overflow: hidden;
        }

        .pos-card-media img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .pos-card-placeholder {
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            color: var(--espresso);
        }

        .pos-card-body {
            padding: 12px;
            display: flex;
            flex-direction: column;
            gap: 8px;
            flex: 1;
        }

        .pos-card-title {
            margin: 0;
            font-size: 14.5px;
            font-weight: 700;
            color: var(--text-main);
        }

        .pos-size-actions {
            display: flex;
            flex-direction: column;
            gap: 6px;
            margin-top: auto;
        }

        .size-add-form {
            margin: 0;
        }

        .size-add-btn {
            width: 100%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 7px 10px;
            border: 1px solid #dccac0;
            border-radius: 8px;
            background-color: #ffffff;
            color: var(--espresso);
            font-size: 12.5px;
            font-weight: 700;
            cursor: pointer;
            transition: background-color 0.15s ease, color 0.15s ease;
        }

        .size-add-btn:hover {
            background-color: var(--espresso);
            color: #ffffff;
            border-color: var(--espresso);
        }

        .no-size-note {
            font-size: 12px;
            color: var(--text-muted);
            font-style: italic;
        }

        /* Cột phải: Giỏ hàng POS */
        .pos-cart-panel {
            position: sticky;
            top: 76px;
            background-color: var(--bg-card);
            border: 1px solid var(--border-soft);
            border-radius: 16px;
            padding: 18px;
            box-shadow: var(--shadow-sm);
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .cart-panel-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid var(--border-soft);
            padding-bottom: 12px;
        }

        .cart-panel-header h2 {
            margin: 0;
            font-size: 17px;
            color: var(--espresso);
        }

        .clear-btn {
            border: none;
            background-color: #ffebee;
            color: #b71c1c;
            font-size: 12px;
            font-weight: 600;
            padding: 6px 10px;
            border-radius: 8px;
            cursor: pointer;
        }

        .pos-cart-empty {
            text-align: center;
            padding: 36px 12px;
            color: var(--text-muted);
            font-size: 13.5px;
            background-color: var(--bg-soft);
            border-radius: 12px;
            border: 1px dashed var(--border-soft);
        }

        .pos-cart-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            max-height: 390px;
            overflow-y: auto;
            padding-right: 4px;
        }

        .pos-cart-item {
            background-color: var(--bg-soft);
            border: 1px solid var(--border-soft);
            border-radius: 10px;
            padding: 10px 12px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .cart-item-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 8px;
        }

        .cart-item-title {
            font-size: 14px;
            font-weight: 700;
            color: var(--text-main);
        }

        .cart-item-meta {
            font-size: 12px;
            color: var(--text-muted);
        }

        .remove-btn {
            border: none;
            background: transparent;
            color: #9b8881;
            cursor: pointer;
            font-size: 15px;
            padding: 2px 6px;
            border-radius: 6px;
        }

        .remove-btn:hover {
            background-color: #ffebee;
            color: #b71c1c;
        }

        .cart-item-bottom {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .qty-stepper {
            display: inline-flex;
            align-items: center;
            background-color: #ffffff;
            border: 1px solid var(--border-soft);
            border-radius: 8px;
            padding: 2px;
        }

        .qty-stepper form {
            margin: 0;
            display: inline-flex;
        }

        .qty-btn {
            width: 26px;
            height: 26px;
            border: none;
            background: transparent;
            font-weight: 700;
            font-size: 15px;
            color: var(--espresso);
            cursor: pointer;
            border-radius: 6px;
        }

        .qty-btn:hover {
            background-color: var(--bg-soft);
        }

        .qty-num {
            min-width: 26px;
            text-align: center;
            font-size: 13px;
            font-weight: 700;
        }

        .item-price-total {
            font-size: 14px;
            font-weight: 700;
            color: var(--espresso-dark);
        }

        /* Tổng tiền & Nút chuyển sang Đặt hàng */
        .pos-cart-summary {
            border-top: 1px solid var(--border-soft);
            padding-top: 12px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .summary-line {
            display: flex;
            justify-content: space-between;
            font-size: 14px;
            color: var(--text-muted);
        }

        .summary-line.total {
            font-size: 18px;
            font-weight: 800;
            color: var(--espresso-dark);
        }

        .checkout-go-btn {
            display: block;
            width: 100%;
            text-align: center;
            padding: 13px 16px;
            border-radius: 12px;
            background-color: var(--espresso);
            color: #ffffff;
            font-size: 14.5px;
            font-weight: 700;
            margin-top: 6px;
            transition: background-color 0.15s ease;
        }

        .checkout-go-btn:hover {
            background-color: var(--espresso-dark);
        }

        .checkout-go-btn.is-disabled {
            opacity: 0.45;
            pointer-events: none;
        }

        @media (max-width: 980px) {
            .pos-workspace {
                grid-template-columns: 1fr;
            }
            .pos-cart-panel {
                position: static;
            }
        }
    </style>
</head>
<body>

    <!-- Thanh điều hướng POS -->
    <header class="pos-header">
        <div class="pos-brand">
            <span>☕ PolyCoffee</span>
            <span class="pos-brand-badge">POS TẠI QUẦY</span>
        </div>

        <div class="pos-header-right">
            <span class="staff-badge">
                👤 Nhân viên:
                <strong>
                    <c:out value="${not empty staff ? staff.fullName : sessionScope.currentUser.fullName}" />
                </strong>
            </span>
            <a href="${pageContext.request.contextPath}/home" class="header-btn">🏠 Trang chủ</a>
            <c:if test="${sessionScope.currentRole == 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="header-btn">📊 Quản trị</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/logout" class="header-btn logout">Đăng xuất</a>
        </div>
    </header>

    <!-- Thông báo flash -->
    <c:if test="${not empty message}">
        <div class="alert alert-success">✅ <c:out value="${message}" /></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-error">⚠️ <c:out value="${error}" /></div>
    </c:if>

    <!-- Khu vực làm việc 2 cột -->
    <main class="pos-workspace">

        <!-- CỘT TRÁI: Menu chọn món nhanh cho nhân viên -->
        <section class="menu-panel">
            <div class="menu-toolbar">
                <h2>Thực đơn gọi món</h2>
                <input type="text" id="posSearchInput" class="pos-search-input"
                       placeholder="Tìm nhanh tên món..." oninput="filterPosProducts()">
            </div>

            <!-- Danh mục món -->
            <div class="category-tabs">
                <a href="${pageContext.request.contextPath}/pos"
                   class="cat-pill ${selectedCategory == 0 ? 'is-active' : ''}">
                    Tất cả
                </a>
                <c:forEach var="cat" items="${categories}">
                    <c:if test="${cat.active}">
                        <a href="${pageContext.request.contextPath}/pos?categoryId=${cat.id}"
                           class="cat-pill ${selectedCategory == cat.id ? 'is-active' : ''}">
                            <c:out value="${cat.name}" />
                        </a>
                    </c:if>
                </c:forEach>
            </div>

            <!-- Chọn nhanh mức Đường & Đá áp dụng khi bấm chọn món -->
            <div class="quick-options-bar">
                <div class="opt-group" id="sugarOptions">
                    <strong>Đường:</strong>
                    <button type="button" class="opt-btn is-active" onclick="setQuickOption('sugar', '100%', this)">100%</button>
                    <button type="button" class="opt-btn" onclick="setQuickOption('sugar', '70%', this)">70%</button>
                    <button type="button" class="opt-btn" onclick="setQuickOption('sugar', '50%', this)">50%</button>
                    <button type="button" class="opt-btn" onclick="setQuickOption('sugar', '0%', this)">0%</button>
                </div>
                <div class="opt-group" id="iceOptions">
                    <strong>Đá:</strong>
                    <button type="button" class="opt-btn is-active" onclick="setQuickOption('ice', '100%', this)">100%</button>
                    <button type="button" class="opt-btn" onclick="setQuickOption('ice', '70%', this)">70%</button>
                    <button type="button" class="opt-btn" onclick="setQuickOption('ice', '50%', this)">50%</button>
                    <button type="button" class="opt-btn" onclick="setQuickOption('ice', '0%', this)">0%</button>
                </div>
            </div>

            <!-- Danh sách món -->
            <div class="pos-product-grid" id="posProductGrid">
                <c:forEach var="p" items="${products}">
                    <c:set var="pSizes" value="${productSizesMap[p.id]}" />

                    <!-- Xử lý đường dẫn ảnh -->
                    <c:set var="imgSrc" value="" />
                    <c:if test="${not empty p.imageUrl}">
                        <c:set var="ctxPrefix" value="${pageContext.request.contextPath}/" />
                        <c:choose>
                            <c:when test="${fn:startsWith(p.imageUrl, 'http://') || fn:startsWith(p.imageUrl, 'https://') || fn:startsWith(p.imageUrl, ctxPrefix)}">
                                <c:set var="imgSrc" value="${p.imageUrl}" />
                            </c:when>
                            <c:when test="${fn:startsWith(p.imageUrl, '/')}">
                                <c:set var="imgSrc" value="${pageContext.request.contextPath}${p.imageUrl}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="imgSrc" value="${pageContext.request.contextPath}/${p.imageUrl}" />
                            </c:otherwise>
                        </c:choose>
                    </c:if>

                    <article class="pos-product-card" data-name="${fn:toLowerCase(fn:escapeXml(p.name))}">
                        <div class="pos-card-media">
                            <c:choose>
                                <c:when test="${not empty imgSrc}">
                                    <img src="${fn:escapeXml(imgSrc)}" alt="${fn:escapeXml(p.name)}"
                                         onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                                    <div class="pos-card-placeholder" style="display:none;">☕</div>
                                </c:when>
                                <c:otherwise>
                                    <div class="pos-card-placeholder">☕</div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="pos-card-body">
                            <h3 class="pos-card-title"><c:out value="${p.name}" /></h3>

                            <div class="pos-size-actions">
                                <c:choose>
                                    <c:when test="${not empty pSizes}">
                                        <c:forEach var="sz" items="${pSizes}">
                                            <form action="${pageContext.request.contextPath}/pos" method="post" class="size-add-form">
                                                <input type="hidden" name="action" value="add">
                                                <input type="hidden" name="productId" value="${p.id}">
                                                <input type="hidden" name="productSizeId" value="${sz.id}">
                                                <input type="hidden" name="productName" value="${fn:escapeXml(p.name)}">
                                                <input type="hidden" name="imageUrl" value="${fn:escapeXml(p.imageUrl)}">
                                                <input type="hidden" name="size" value="${fn:escapeXml(sz.size)}">
                                                <input type="hidden" name="unitPrice" value="${sz.price}">
                                                <input type="hidden" name="quantity" value="1">
                                                <input type="hidden" name="sugarLevel" class="sync-sugar" value="100%">
                                                <input type="hidden" name="iceLevel" class="sync-ice" value="100%">
                                                <button type="submit" class="size-add-btn">
                                                    <span>+ Size <c:out value="${sz.size}" /></span>
                                                    <span><fmt:formatNumber value="${sz.price}" type="number" maxFractionDigits="0" groupingUsed="true" />đ</span>
                                                </button>
                                            </form>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="no-size-note">Chưa có giá/size</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </section>

        <!-- CỘT PHẢI: Giỏ hàng POS của nhân viên -->
        <aside class="pos-cart-panel">
            <div class="cart-panel-header">
                <h2>🧾 Giỏ hàng tại quầy (${not empty posCart ? posCart.totalQuantity : 0})</h2>
                <c:if test="${not empty posCart.items}">
                    <form action="${pageContext.request.contextPath}/pos" method="post" style="margin:0;"
                          onsubmit="return confirm('Xóa toàn bộ đơn đang chọn?');">
                        <input type="hidden" name="action" value="clear">
                        <button type="submit" class="clear-btn">Xóa bill</button>
                    </form>
                </c:if>
            </div>

            <c:choose>
                <c:when test="${empty posCart.items}">
                    <div class="pos-cart-empty">
                        Chưa có món nào trong đơn.<br>
                        Hãy bấm chọn Size món ở thực đơn bên trái.
                    </div>
                </c:when>

                <c:otherwise>
                    <div class="pos-cart-list">
                        <c:forEach var="item" items="${posCart.items}">
                            <div class="pos-cart-item">
                                <div class="cart-item-top">
                                    <div>
                                        <div class="cart-item-title">
                                            <c:out value="${item.productName}" /> (Size <c:out value="${item.size}" />)
                                        </div>
                                        <div class="cart-item-meta">
                                            Đường <c:out value="${item.sugarLevel}" /> • Đá <c:out value="${item.iceLevel}" />
                                            • <fmt:formatNumber value="${item.unitPrice}" type="number" maxFractionDigits="0" groupingUsed="true" />đ/ly
                                        </div>
                                    </div>

                                    <form action="${pageContext.request.contextPath}/pos" method="post" style="margin:0;">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="productSizeId" value="${item.productSizeId}">
                                        <input type="hidden" name="sugarLevel" value="${fn:escapeXml(item.sugarLevel)}">
                                        <input type="hidden" name="iceLevel" value="${fn:escapeXml(item.iceLevel)}">
                                        <button type="submit" class="remove-btn" title="Xóa món">✕</button>
                                    </form>
                                </div>

                                <div class="cart-item-bottom">
                                    <div class="qty-stepper">
                                        <form action="${pageContext.request.contextPath}/pos" method="post">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="productSizeId" value="${item.productSizeId}">
                                            <input type="hidden" name="sugarLevel" value="${fn:escapeXml(item.sugarLevel)}">
                                            <input type="hidden" name="iceLevel" value="${fn:escapeXml(item.iceLevel)}">
                                            <input type="hidden" name="quantity" value="${item.quantity - 1}">
                                            <button type="submit" class="qty-btn">−</button>
                                        </form>

                                        <span class="qty-num">${item.quantity}</span>

                                        <form action="${pageContext.request.contextPath}/pos" method="post">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="productSizeId" value="${item.productSizeId}">
                                            <input type="hidden" name="sugarLevel" value="${fn:escapeXml(item.sugarLevel)}">
                                            <input type="hidden" name="iceLevel" value="${fn:escapeXml(item.iceLevel)}">
                                            <input type="hidden" name="quantity" value="${item.quantity + 1}">
                                            <button type="submit" class="qty-btn">+</button>
                                        </form>
                                    </div>

                                    <span class="item-price-total">
                                        <fmt:formatNumber value="${item.subtotal}" type="number" maxFractionDigits="0" groupingUsed="true" />đ
                                    </span>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>

            <!-- Tổng kết & Chuyển sang trang Đặt hàng / Thanh toán POS -->
            <div class="pos-cart-summary">
                <div class="summary-line">
                    <span>Tổng số lượng</span>
                    <strong>${not empty posCart ? posCart.totalQuantity : 0} ly</strong>
                </div>
                <div class="summary-line total">
                    <span>Tạm tính</span>
                    <span>
                        <fmt:formatNumber value="${not empty posCart ? posCart.totalAmount : 0}" type="number" maxFractionDigits="0" groupingUsed="true" />đ
                    </span>
                </div>

                <a href="${pageContext.request.contextPath}/pos/checkout"
                   class="checkout-go-btn ${empty posCart.items ? 'is-disabled' : ''}">
                    Chuyển sang Đặt hàng &amp; Thanh toán →
                </a>
            </div>
        </aside>

    </main>

    <script>
        function setQuickOption(type, value, btnEl) {
            const groupId = type === "sugar" ? "sugarOptions" : "iceOptions";
            const inputClass = type === "sugar" ? ".sync-sugar" : ".sync-ice";

            document.querySelectorAll("#" + groupId + " .opt-btn").forEach(b => b.classList.remove("is-active"));
            btnEl.classList.add("is-active");

            document.querySelectorAll(inputClass).forEach(input => {
                input.value = value;
            });
        }

        function filterPosProducts() {
            const kw = (document.getElementById("posSearchInput").value || "").trim().toLowerCase();
            document.querySelectorAll(".pos-product-card").forEach(card => {
                const name = card.getAttribute("data-name") || "";
                card.style.display = name.includes(kw) ? "flex" : "none";
            });
        }
    </script>
</body>
</html>