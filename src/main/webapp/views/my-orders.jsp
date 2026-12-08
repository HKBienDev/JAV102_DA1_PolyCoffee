<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <c:set var="ctx" value="${pageContext.request.contextPath}" />
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Lịch sử đơn hàng — PolyCoffee</title>
                <style>
                    body {
                        font-family: system-ui, -apple-system, sans-serif;
                        background: #faf6f2;
                        color: #3e2723;
                        margin: 0;
                    }

                    .wrap {
                        max-width: 880px;
                        margin: 32px auto;
                        padding: 0 16px;
                    }

                    .top {
                        display: flex;
                        justify-content: space-between;
                        align-items: center;
                        margin-bottom: 20px;
                    }

                    .btn-back {
                        text-decoration: none;
                        background: #4b2e2b;
                        color: #fff;
                        padding: 8px 16px;
                        border-radius: 8px;
                        font-weight: 600;
                    }

                    .order-card {
                        background: #fff;
                        border-radius: 12px;
                        padding: 18px 20px;
                        margin-bottom: 16px;
                        box-shadow: 0 2px 10px rgba(0, 0, 0, .05);
                        border: 1px solid #eee2d9;
                    }

                    .order-head {
                        display: flex;
                        justify-content: space-between;
                        align-items: center;
                        flex-wrap: wrap;
                        gap: 8px;
                        border-bottom: 1px solid #f0e6de;
                        padding-bottom: 10px;
                        margin-bottom: 12px;
                    }

                    .badge {
                        padding: 4px 10px;
                        border-radius: 999px;
                        font-size: 13px;
                        font-weight: 600;
                    }

                    .b-pending {
                        background: #fff3e0;
                        color: #e65100;
                    }

                    .b-preparing {
                        background: #e3f2fd;
                        color: #1565c0;
                    }

                    .b-completed {
                        background: #e8f5e9;
                        color: #2e7d32;
                    }

                    .b-cancelled {
                        background: #ffebee;
                        color: #c62828;
                    }

                    .steps {
                        display: flex;
                        gap: 8px;
                        margin: 12px 0;
                        font-size: 13px;
                    }

                    .step {
                        flex: 1;
                        text-align: center;
                        padding: 6px;
                        border-radius: 6px;
                        background: #f3ece7;
                        color: #8d6e63;
                    }

                    .step.done {
                        background: #4b2e2b;
                        color: #fff;
                        font-weight: 600;
                    }

                    .meta {
                        font-size: 14px;
                        color: #5d4037;
                        line-height: 1.6;
                    }

                    .price {
                        font-size: 17px;
                        font-weight: 700;
                        color: #4b2e2b;
                    }

                    .empty {
                        text-align: center;
                        background: #fff;
                        padding: 48px 20px;
                        border-radius: 12px;
                        color: #795548;
                    }
                </style>
            </head>

            <body>
                <div class="wrap">
                    <div class="top">
                        <h1 style="margin:0;">Lịch sử đơn hàng</h1>
                        <a href="${ctx}/home" class="btn-back">← Quay lại thực đơn</a>
                    </div>

                    <c:choose>
                        <c:when test="${empty orders}">
                            <div class="empty">
                                <p>Bạn chưa có đơn hàng nào.</p>
                                <a href="${ctx}/home" class="btn-back">Đặt món ngay</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="o" items="${orders}">
                                <div class="order-card">
                                    <div class="order-head">
                                        <div>
                                            <strong>Đơn hàng #${o.id}</strong>
                                            <span style="color:#8d6e63;margin-left:8px;font-size:13px;">
                                                <fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm" />
                                            </span>
                                        </div>
                                        <c:choose>
                                            <c:when test="${o.status == 'PENDING'}"><span class="badge b-pending">Chờ
                                                    xác nhận</span></c:when>
                                            <c:when test="${o.status == 'PREPARING'}"><span
                                                    class="badge b-preparing">Đang pha chế</span></c:when>
                                            <c:when test="${o.status == 'COMPLETED'}"><span
                                                    class="badge b-completed">Hoàn thành</span></c:when>
                                            <c:when test="${o.status == 'CANCELLED'}"><span class="badge b-cancelled">Đã
                                                    hủy</span></c:when>
                                            <c:otherwise><span class="badge">${o.status}</span></c:otherwise>
                                        </c:choose>
                                    </div>

                                    <c:if test="${o.status != 'CANCELLED'}">
                                        <div class="steps">
                                            <div class="step done">1. Chờ xác nhận</div>
                                            <div
                                                class="step ${o.status == 'PREPARING' || o.status == 'COMPLETED' ? 'done' : ''}">
                                                2. Đang pha chế</div>
                                            <div class="step ${o.status == 'COMPLETED' ? 'done' : ''}">3. Hoàn thành
                                            </div>
                                        </div>
                                    </c:if>

                                    <div class="meta">
                                        <div><strong>Thanh toán:</strong> ${o.paymentMethod == 'BANK_TRANSFER' ? 'Chuyển
                                            khoản' : 'Tiền mặt khi nhận'}</div>
                                        <c:if test="${not empty o.note}">
                                            <div><strong>Chi tiết:</strong>
                                                <c:out value="${o.note}" />
                                            </div>
                                        </c:if>
                                        <div style="margin-top:8px;">
                                            Tổng tiền: <span class="price">
                                                <fmt:formatNumber value="${o.finalAmount}" type="number"
                                                    maxFractionDigits="0" />đ
                                            </span>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
            </body>

            </html>