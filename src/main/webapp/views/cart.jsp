<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
                <fmt:setLocale value="vi_VN" />
                <c:set var="ctx" value="${pageContext.request.contextPath}" />
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Giỏ hàng — PolyCoffee</title>
                    <link rel="stylesheet" href="${ctx}/assets/cart.css">
                </head>

                <body>
                    <header class="cart-header">
                        <div class="cart-container header-inner">
                            <a href="${ctx}/home" class="brand">
                                <span class="brand__mark" aria-hidden="true">&#9749;</span>
                                <strong>PolyCoffee</strong>
                            </a>
                            <a href="${ctx}/home" class="link-back">&larr; Tiếp tục mua sắm</a>
                        </div>
                    </header>

                    <main class="cart-container">
                        <h1 class="page-title">
                            Giỏ hàng
                            <c:if test="${not empty cart.items}"><span class="count">${cart.totalQuantity} sản
                                    phẩm</span>
                            </c:if>
                        </h1>

                        <c:if test="${not empty message}">
                            <div class="alert alert-success" role="status">
                                <c:out value="${message}" />
                            </div>
                        </c:if>
                        <c:if test="${not empty error}">
                            <div class="alert alert-error" role="alert">
                                <c:out value="${error}" />
                            </div>
                        </c:if>

                        <c:choose>
                            <%-- Trạng thái rỗng --%>
                                <c:when test="${empty cart.items}">
                                    <section class="empty-state">
                                        <div class="empty-icon" aria-hidden="true">&#128722;</div>
                                        <h2>Giỏ hàng của bạn đang trống</h2>
                                        <p>Hãy chọn vài món thức uống yêu thích để bắt đầu nhé.</p>
                                        <a href="${ctx}/home" class="btn btn-primary">Khám phá thực đơn</a>
                                    </section>
                                </c:when>

                                <c:otherwise>
                                    <div class="cart-layout">
                                        <%-- Danh sách sản phẩm --%>
                                            <section class="cart-list" aria-label="Sản phẩm trong giỏ">
                                                <c:forEach var="item" items="${cart.items}">
                                                    <%-- Chuẩn hóa đường dẫn ảnh (giống product-card.jsp) --%>
                                                        <c:choose>
                                                            <c:when test="${empty item.imageUrl}">
                                                                <c:set var="img" value="" />
                                                            </c:when>
                                                            <c:when test="${fn:startsWith(item.imageUrl, 'http')}">
                                                                <c:set var="img" value="${item.imageUrl}" />
                                                            </c:when>
                                                            <c:when test="${fn:startsWith(item.imageUrl, '/')}">
                                                                <c:set var="img" value="${ctx}${item.imageUrl}" />
                                                            </c:when>
                                                            <c:otherwise>
                                                                <c:set var="img" value="${ctx}/${item.imageUrl}" />
                                                            </c:otherwise>
                                                        </c:choose>

                                                        <article class="cart-item">
                                                            <div class="item-thumb">
                                                                <c:choose>
                                                                    <c:when test="${not empty img}">
                                                                        <img src="${fn:escapeXml(img)}"
                                                                            alt="<c:out value='${item.productName}'/>"
                                                                            loading="lazy">
                                                                    </c:when>
                                                                    <c:otherwise><span aria-hidden="true">&#9749;</span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>

                                                            <div class="item-info">
                                                                <h3 class="item-name">
                                                                    <c:out value="${item.productName}" />
                                                                </h3>
                                                                <p class="item-meta">
                                                                    <span class="tag">Size
                                                                        <c:out value="${item.size}" />
                                                                    </span>
                                                                    <span class="tag">Đường
                                                                        <c:out value="${item.sugarLevel}" />
                                                                    </span>
                                                                    <span class="tag">Đá
                                                                        <c:out value="${item.iceLevel}" />
                                                                    </span>
                                                                </p>
                                                                <p class="item-price">
                                                                    <fmt:formatNumber value="${item.unitPrice}"
                                                                        type="number" maxFractionDigits="0" />₫
                                                                </p>
                                                            </div>

                                                            <div class="item-actions">
                                                                <%-- Cập nhật số lượng: gửi form ngay khi đổi (nút +/−)
                                                                    --%>
                                                                    <form action="${ctx}/cart" method="post"
                                                                        class="qty-form">
                                                                        <input type="hidden" name="action"
                                                                            value="update">
                                                                        <input type="hidden" name="productSizeId"
                                                                            value="${item.productSizeId}">
                                                                        <input type="hidden" name="sugarLevel"
                                                                            value="${fn:escapeXml(item.sugarLevel)}">
                                                                        <input type="hidden" name="iceLevel"
                                                                            value="${fn:escapeXml(item.iceLevel)}">
                                                                        <div class="qty">
                                                                            <button type="button" class="qty-btn"
                                                                                data-step="-1"
                                                                                aria-label="Giảm số lượng">&minus;</button>
                                                                            <input type="number" name="quantity"
                                                                                value="${item.quantity}" min="1"
                                                                                max="99" aria-label="Số lượng"
                                                                                inputmode="numeric">
                                                                            <button type="button" class="qty-btn"
                                                                                data-step="1"
                                                                                aria-label="Tăng số lượng">+</button>
                                                                        </div>
                                                                    </form>

                                                                    <p class="item-subtotal">
                                                                        <fmt:formatNumber value="${item.subtotal}"
                                                                            type="number" maxFractionDigits="0" />₫
                                                                    </p>

                                                                    <form action="${ctx}/cart" method="post"
                                                                        onsubmit="return confirm('Xóa món này khỏi giỏ hàng?');">
                                                                        <input type="hidden" name="action"
                                                                            value="delete">
                                                                        <input type="hidden" name="productSizeId"
                                                                            value="${item.productSizeId}">
                                                                        <input type="hidden" name="sugarLevel"
                                                                            value="${fn:escapeXml(item.sugarLevel)}">
                                                                        <input type="hidden" name="iceLevel"
                                                                            value="${fn:escapeXml(item.iceLevel)}">
                                                                        <button type="submit" class="btn-remove"
                                                                            aria-label="Xóa ${fn:escapeXml(item.productName)}">Xóa</button>
                                                                    </form>
                                                            </div>
                                                        </article>
                                                </c:forEach>

                                                <form action="${ctx}/cart" method="post" class="clear-form"
                                                    onsubmit="return confirm('Xóa toàn bộ giỏ hàng?');">
                                                    <input type="hidden" name="action" value="clear">
                                                    <button type="submit" class="btn-text-danger">Xóa toàn bộ giỏ
                                                        hàng</button>
                                                </form>
                                            </section>

                                            <%-- Tóm tắt & thanh toán --%>
                                                <aside class="summary" aria-label="Thông tin đặt hàng">
                                                    <h2>Thông tin đặt hàng</h2>
                                                    <a href="${ctx}/checkout" class="btn btn-primary" style="display:block;text-align:center;margin-bottom:14px;text-decoration:none;">Áp dụng Voucher &amp; Thanh toán &rarr;</a>

                                                    <form action="${ctx}/cart" method="post" id="checkoutForm">
                                                        <input type="hidden" name="action" value="checkout">

                                                        <div class="field">
                                                            <label for="customerName">Họ và tên</label>
                                                            <input type="text" id="customerName" name="customerName"
                                                                required
                                                                value="<c:out value='${sessionScope.currentUser.fullName}'/>"
                                                                autocomplete="name" placeholder="Nguyễn Văn A">
                                                        </div>
                                                        <div class="field">
                                                            <label for="customerPhone">Số điện thoại</label>
                                                            <input type="tel" id="customerPhone" name="customerPhone"
                                                                required pattern="^0[0-9]{9,10}$"
                                                                value="<c:out value='${sessionScope.currentUser.phone}'/>"
                                                                autocomplete="tel" placeholder="09xxxxxxxx">
                                                        </div>
                                                        <div class="field">
                                                            <label for="customerAddress">Địa chỉ giao hàng</label>
                                                            <input type="text" id="customerAddress"
                                                                name="customerAddress" required maxlength="255"
                                                                value="<c:out value='${sessionScope.currentUser.address}'/>"
                                                                autocomplete="street-address"
                                                                placeholder="Số nhà, tên đường, phường/xã, quận/huyện...">
                                                        </div>
                                                        <div class="field">
                                                            <label for="note">Ghi chú</label>
                                                            <textarea id="note" name="note" rows="2" maxlength="255"
                                                                placeholder="Ví dụ: ít ngọt, giao giờ nghỉ trưa..."></textarea>
                                                        </div>

                                                        <fieldset class="pay">
                                                            <legend>Thanh toán</legend>
                                                            <label class="pay-option">
                                                                <input type="radio" name="paymentMethod" value="CASH"
                                                                    checked>
                                                                <span>Tiền mặt khi nhận</span>
                                                            </label>
                                                            <label class="pay-option">
                                                                <input type="radio" name="paymentMethod"
                                                                    value="BANK_TRANSFER">
                                                                <span>Chuyển khoản</span>
                                                            </label>
                                                        </fieldset>

                                                        <dl class="totals">
                                                            <div>
                                                                <dt>Tạm tính</dt>
                                                                <dd>
                                                                    <fmt:formatNumber value="${cart.totalAmount}"
                                                                        type="number" maxFractionDigits="0" />₫
                                                                </dd>
                                                            </div>
                                                            <div>
                                                                <dt>Giảm giá</dt>
                                                                <dd>0₫</dd>
                                                            </div>
                                                            <div class="grand">
                                                                <dt>Tổng cộng</dt>
                                                                <dd>
                                                                    <fmt:formatNumber value="${cart.totalAmount}"
                                                                        type="number" maxFractionDigits="0" />₫
                                                                </dd>
                                                            </div>
                                                        </dl>

                                                        <button type="submit" class="btn btn-primary btn-block"
                                                            id="checkoutBtn">Đặt hàng</button>
                                                    </form>
                                                </aside>
                                    </div>
                                </c:otherwise>
                        </c:choose>
                    </main>

                    <script>
                        // Nút +/−: đổi số lượng rồi gửi form cập nhật
                        document.querySelectorAll(".qty-form").forEach(function (form) {
                            var input = form.querySelector("input[name=quantity]");
                            form.querySelectorAll(".qty-btn").forEach(function (btn) {
                                btn.addEventListener("click", function () {
                                    var next = (parseInt(input.value, 10) || 1) + parseInt(btn.dataset.step, 10);
                                    if (next < 1 || next > 99) return;
                                    input.value = next;
                                    form.submit();
                                });
                            });
                            input.addEventListener("change", function () {
                                if (!input.value || input.value < 1) input.value = 1;
                                form.submit();
                            });
                        });

                        // Chống double-submit khi đặt hàng
                        var checkoutForm = document.getElementById("checkoutForm");
                        if (checkoutForm) {
                            checkoutForm.addEventListener("submit", function () {
                                var btn = document.getElementById("checkoutBtn");
                                btn.disabled = true;
                                btn.textContent = "Đang đặt hàng...";
                            });
                        }
                    </script>
                </body>

                </html>