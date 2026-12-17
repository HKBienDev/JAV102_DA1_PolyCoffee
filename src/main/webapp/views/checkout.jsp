<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh toán &amp; Voucher — PolyCoffee</title>
    <link rel="stylesheet" href="${ctx}/assets/cart.css">
</head>
<body>
    <header class="topbar">
        <div class="container topbar-inner">
            <a href="${ctx}/home" class="brand">
                <span class="brand-mark">P</span>
                <span>PolyCoffee</span>
            </a>
            <a href="${ctx}/cart" class="link-back">&larr; Quay lại giỏ hàng</a>
        </div>
    </header>

    <main class="container page">
        <div class="page-head">
            <h1>Thanh toán đơn hàng</h1>
        </div>

        <c:if test="${not empty requestScope.error or not empty param.err}">
            <div class="alert alert-error"><c:out value="${not empty requestScope.error ? requestScope.error : param.err}" /></div>
        </c:if>
        <c:if test="${not empty requestScope.message or not empty param.msg}">
            <div class="alert alert-success"><c:out value="${not empty requestScope.message ? requestScope.message : param.msg}" /></div>
        </c:if>

        <div class="layout">
            <section class="card" aria-label="Chi tiết đơn hàng và Voucher">
                <h2>Món đã chọn</h2>
                <c:forEach var="item" items="${cart.items}">
                    <div class="cart-item" style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid #eee;">
                        <div>
                            <strong><c:out value="${item.productName}" /></strong>
                            <span> (<c:out value="${item.size}" />) &times; ${item.quantity}</span>
                        </div>
                        <div><fmt:formatNumber value="${item.subtotal}" type="number" maxFractionDigits="0" />đ</div>
                    </div>
                </c:forEach>

                <hr style="margin:16px 0;">
                <h2>Mã giảm giá (Voucher)</h2>

                <c:choose>
                    <c:when test="${not empty appliedVoucher}">
                        <div class="alert alert-success" style="display:flex;justify-content:space-between;align-items:center;">
                            <span>Đang áp dụng: <strong><c:out value="${appliedVoucher.code}" /></strong>
                                (Giảm <fmt:formatNumber value="${discountAmount}" type="number" maxFractionDigits="0" />đ)</span>
                            <form action="${ctx}/checkout" method="post" style="margin:0;">
                                <input type="hidden" name="action" value="remove-voucher">
                                <button type="submit" class="btn">Gỡ bỏ</button>
                            </form>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <form action="${ctx}/checkout" method="post" style="display:flex;gap:8px;margin-bottom:12px;">
                            <input type="hidden" name="action" value="apply-voucher">
                            <input type="text" name="voucherCode" placeholder="Nhập mã voucher..." required style="flex:1;padding:8px;">
                            <button type="submit" class="btn btn-primary">Áp dụng</button>
                        </form>
                    </c:otherwise>
                </c:choose>

                <c:if test="${not empty availableVouchers}">
                    <p style="margin:8px 0 4px;font-weight:600;">Voucher khả dụng:</p>
                    <div style="display:flex;flex-direction:column;gap:6px;">
                        <c:forEach var="v" items="${availableVouchers}">
                            <form action="${ctx}/checkout" method="post" style="display:flex;justify-content:space-between;align-items:center;padding:8px;border:1px solid #ddd;border-radius:6px;">
                                <input type="hidden" name="action" value="apply-voucher">
                                <input type="hidden" name="voucherCode" value="${v.code}">
                                <div>
                                    <strong><c:out value="${v.code}" /></strong>
                                    <c:if test="${not empty v.description}"> — <c:out value="${v.description}" /></c:if>
                                </div>
                                <button type="submit" class="btn">Chọn</button>
                            </form>
                        </c:forEach>
                    </div>
                </c:if>
            </section>

            <aside class="summary" aria-label="Thông tin giao hàng">
                <h2>Tóm tắt thanh toán</h2>
                <div style="margin-bottom:12px;">
                    <div style="display:flex;justify-content:space-between;"><span>Tạm tính:</span><span><fmt:formatNumber value="${totalAmount}" type="number" maxFractionDigits="0" />đ</span></div>
                    <div style="display:flex;justify-content:space-between;color:#15803d;"><span>Giảm giá:</span><span>-<fmt:formatNumber value="${discountAmount}" type="number" maxFractionDigits="0" />đ</span></div>
                    <div style="display:flex;justify-content:space-between;font-weight:700;font-size:1.1em;margin-top:6px;"><span>Thành tiền:</span><span><fmt:formatNumber value="${finalAmount}" type="number" maxFractionDigits="0" />đ</span></div>
                    <c:if test="${earnedPoints > 0}">
                        <div style="display:flex;justify-content:space-between;color:#b45309;margin-top:4px;"><span>Điểm tích lũy dự kiến:</span><span>+${earnedPoints} điểm</span></div>
                    </c:if>
                </div>

                <form action="${ctx}/checkout" method="post">
                    <input type="hidden" name="action" value="place-order">
                    <div class="field">
                        <label for="customerName">Họ và tên</label>
                        <input type="text" id="customerName" name="customerName" required value="<c:out value='${member.fullName}'/>">
                    </div>
                    <div class="field">
                        <label for="customerPhone">Số điện thoại</label>
                        <input type="tel" id="customerPhone" name="customerPhone" required pattern="^0[0-9]{9,10}$" value="<c:out value='${member.phone}'/>">
                    </div>
                    <div class="field">
                        <label for="customerAddress">Địa chỉ giao hàng</label>
                        <input type="text" id="customerAddress" name="customerAddress" required maxlength="255" value="<c:out value='${member.address}'/>">
                    </div>
                    <div class="field">
                        <label for="note">Ghi chú</label>
                        <textarea id="note" name="note" rows="2" maxlength="255"></textarea>
                    </div>
                    <fieldset class="pay">
                        <legend>Thanh toán</legend>
                        <label class="pay-option"><input type="radio" name="paymentMethod" value="CASH" checked> <span>Tiền mặt khi nhận</span></label>
                        <label class="pay-option"><input type="radio" name="paymentMethod" value="BANK_TRANSFER"> <span>Chuyển khoản</span></label>
                    </fieldset>
                    <button type="submit" class="btn btn-primary" style="width:100%;margin-top:12px;">Xác nhận đặt hàng</button>
                </form>
            </aside>
        </div>
    </main>
</body>
</html>
