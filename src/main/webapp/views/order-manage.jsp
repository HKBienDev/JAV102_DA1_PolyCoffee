<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Quản Lý Hóa Đơn — PolyCoffee</title>
                <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/admin-dashboard.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/product-manage.css">
            </head>

            <body style="padding: 0;">
                <div class="admin-layout">
                    <jsp:include page="/views/components/admin-sidebar.jsp">
                        <jsp:param name="activePage" value="orders" />
                    </jsp:include>

                    <div class="main-wrapper" style="padding: 24px;">
                        <div class="container">
                            <div class="page-header">
                                <div>
                                    <h1>Danh Sách Hóa Đơn</h1>
                                    <p class="subtitle">Theo dõi, tìm kiếm và lọc toàn bộ hóa đơn bán hàng (Entity:
                                        Order)</p>
                                </div>
                                <a href="${pageContext.request.contextPath}/admin/order-manage"
                                    class="btn btn-reset">Tải lại</a>
                            </div>

                            <c:if test="${not empty error}">
                                <div class="alert alert-error">${error}</div>
                            </c:if>

                            <!-- Thống kê nhanh -->
                            <div class="card"
                                style="display: flex; gap: 24px; flex-wrap: wrap; justify-content: space-between;">
                                <div><strong>Tổng hóa đơn:</strong> ${totalOrders}</div>
                                <div><strong>Hoàn thành:</strong> <span
                                        style="color: #2e7d32;">${completedOrders}</span></div>
                                <div><strong>Đã hủy:</strong> <span style="color: #c62828;">${cancelledOrders}</span>
                                </div>
                                <div>
                                    <strong>Doanh thu (Hoàn thành):</strong>
                                    <span style="color: #4b2e2b;">
                                        <fmt:formatNumber value="${totalRevenue}" type="number" maxFractionDigits="0" />
                                        đ
                                    </span>
                                </div>
                            </div>

                            <!-- Bảng danh sách hóa đơn -->
                            <div class="card">
                                <div class="toolbar">
                                    <h2 style="margin: 0;">Danh sách hóa đơn (${orders.size()})</h2>
                                    <form action="${pageContext.request.contextPath}/admin/order-manage" method="get"
                                        class="search-form">
                                        <input type="text" name="keyword" value="${keyword}"
                                            placeholder="Tìm mã đơn, tên KH, SĐT...">
                                        <select name="status"
                                            style="padding: 8px 10px; border: 1px solid #d5c8be; border-radius: 6px;">
                                            <option value="all" ${selectedStatus=='all' ? 'selected' : '' }>Tất cả trạng
                                                thái</option>
                                            <option value="PENDING" ${selectedStatus=='PENDING' ? 'selected' : '' }>Chờ
                                                xử lý (PENDING)</option>
                                            <option value="PREPARING" ${selectedStatus=='PREPARING' ? 'selected' : '' }>
                                                Đang pha (PREPARING)</option>
                                            <option value="COMPLETED" ${selectedStatus=='COMPLETED' ? 'selected' : '' }>
                                                Hoàn thành (COMPLETED)</option>
                                            <option value="CANCELLED" ${selectedStatus=='CANCELLED' ? 'selected' : '' }>
                                                Đã hủy (CANCELLED)</option>
                                        </select>
                                        <button type="submit" class="btn btn-update btn-sm">Lọc</button>
                                    </form>
                                </div>

                                <div class="table-wrapper">
                                    <table>
                                        <thead>
                                            <tr>
                                                <th>Mã đơn</th>
                                                <th>Ngày giờ</th>
                                                <th>Khách hàng</th>
                                                <th>Nhân viên</th>
                                                <th>Loại đơn</th>
                                                <th>Thanh toán</th>
                                                <th>Thành tiền</th>
                                                <th>Trạng thái</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="o" items="${orders}">
                                                <tr>
                                                    <td><strong>#${o.id}</strong></td>
                                                    <td>
                                                        <fmt:formatDate value="${o.orderDate}"
                                                            pattern="dd/MM/yyyy HH:mm" />
                                                    </td>
                                                    <td>
                                                        <strong>
                                                            <c:out
                                                                value="${not empty o.customerName ? o.customerName : 'Khách lẻ'}" />
                                                        </strong>
                                                        <c:if test="${not empty o.customerPhone}">
                                                            <br><small
                                                                style="color: #7c6a63;">${o.customerPhone}</small>
                                                        </c:if>
                                                    </td>
                                                    <td>
                                                        ${not empty o.staffId and not empty staffMap[o.staffId] ?
                                                        staffMap[o.staffId] : '—'}
                                                    </td>
                                                    <td>${not empty o.orderType ? o.orderType : '—'}</td>
                                                    <td>${not empty o.paymentMethod ? o.paymentMethod : '—'}</td>
                                                    <td>
                                                        <strong>
                                                            <fmt:formatNumber value="${o.finalAmount}" type="number"
                                                                maxFractionDigits="0" /> đ
                                                        </strong>
                                                        <c:if
                                                            test="${not empty o.discountAmount and o.discountAmount > 0}">
                                                            <br><small style="color: #2e7d32;">
                                                                Giảm:
                                                                <fmt:formatNumber value="${o.discountAmount}"
                                                                    type="number" maxFractionDigits="0" /> đ
                                                            </small>
                                                        </c:if>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${o.status == 'COMPLETED'}">
                                                                <span class="badge badge-active">Hoàn thành</span>
                                                            </c:when>
                                                            <c:when test="${o.status == 'CANCELLED'}">
                                                                <span class="badge badge-inactive">Đã hủy</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge"
                                                                    style="background: #fff3e0; color: #e65100;">
                                                                    ${o.status}
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            <c:if test="${empty orders}">
                                                <tr>
                                                    <td colspan="8" class="empty-row">Chưa có hóa đơn nào phù hợp.</td>
                                                </tr>
                                            </c:if>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </body>

            </html>