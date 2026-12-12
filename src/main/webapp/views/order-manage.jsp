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
                                <div class="alert alert-error">
                                    <c:out value="${error}" />
                                </div>
                            </c:if>

                            <c:if test="${not empty message}">
                                <div class="alert alert-success"
                                    style="background:#e8f5e9;color:#2e7d32;padding:12px 16px;border-radius:8px;margin-bottom:16px;">
                                    <c:out value="${message}" />
                                </div>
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
                                    <h2 style="margin: 0;">
                                        Danh sách hóa đơn (${not empty totalFiltered ? totalFiltered : orders.size()})
                                    </h2>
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
                                                <th>Thao tác</th>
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
                                                            <br><small style="color: #7c6a63;">
                                                                <c:out value="${o.customerPhone}" />
                                                            </small>
                                                        </c:if>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when
                                                                test="${not empty o.staffId and not empty staffMap[o.staffId]}">
                                                                <c:out value="${staffMap[o.staffId]}" />
                                                            </c:when>
                                                            <c:otherwise>—</c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <c:out value="${not empty o.orderType ? o.orderType : '—'}" />
                                                    </td>
                                                    <td>
                                                        <c:out
                                                            value="${not empty o.paymentMethod ? o.paymentMethod : '—'}" />
                                                    </td>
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
                                                                    <c:out value="${o.status}" />
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <c:url var="detailUrl" value="/admin/order-manage">
                                                            <c:param name="page"
                                                                value="${not empty currentPage ? currentPage : 1}" />
                                                            <c:param name="keyword" value="${keyword}" />
                                                            <c:param name="status" value="${selectedStatus}" />
                                                            <c:param name="detailId" value="${o.id}" />
                                                        </c:url>
                                                        <a href="${detailUrl}" class="btn btn-update btn-sm">Chi
                                                            tiết</a>

                                                        <c:if
                                                            test="${o.status != 'COMPLETED' && o.status != 'CANCELLED'}">
                                                            <form
                                                                action="${pageContext.request.contextPath}/admin/order-manage"
                                                                method="post"
                                                                style="display:inline-flex; gap:4px; align-items:center; margin-left:4px;">
                                                                <input type="hidden" name="orderId" value="${o.id}">
                                                                <select name="status"
                                                                    style="padding: 4px 6px; border: 1px solid #d5c8be; border-radius: 6px; font-size: 12px;">
                                                                    <option value="PENDING" ${o.status=='PENDING'
                                                                        ? 'selected' : '' }>Chờ xử lý</option>
                                                                    <option value="PREPARING" ${o.status=='PREPARING'
                                                                        ? 'selected' : '' }>Đang pha</option>
                                                                    <option value="COMPLETED" ${o.status=='COMPLETED'
                                                                        ? 'selected' : '' }>Hoàn thành</option>
                                                                </select>
                                                                <button type="submit" class="btn btn-update btn-sm">Cập
                                                                    nhật</button>
                                                            </form>

                                                            <form
                                                                action="${pageContext.request.contextPath}/admin/order-manage"
                                                                method="post" style="display:inline; margin-left:4px;"
                                                                onsubmit="return confirm('Bạn chắc chắn muốn hủy đơn #${o.id}?');">
                                                                <input type="hidden" name="orderId" value="${o.id}">
                                                                <input type="hidden" name="status" value="CANCELLED">
                                                                <button type="submit" class="btn btn-delete btn-sm">Hủy
                                                                    đơn</button>
                                                            </form>
                                                        </c:if>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            <c:if test="${empty orders}">
                                                <tr>
                                                    <td colspan="9" class="empty-row">Chưa có hóa đơn nào phù hợp.</td>
                                                </tr>
                                            </c:if>
                                        </tbody>
                                    </table>
                                </div>

                                <!-- Phân trang -->
                                <c:if test="${totalPages > 1}">
                                    <div style="display:flex; justify-content:center; gap:8px; margin-top:16px;">
                                        <c:if test="${currentPage > 1}">
                                            <c:url var="prevUrl" value="/admin/order-manage">
                                                <c:param name="page" value="${currentPage - 1}" />
                                                <c:param name="keyword" value="${keyword}" />
                                                <c:param name="status" value="${selectedStatus}" />
                                            </c:url>
                                            <a class="btn btn-reset btn-sm" href="${prevUrl}">&laquo; Trước</a>
                                        </c:if>

                                        <c:forEach begin="1" end="${totalPages}" var="p">
                                            <c:url var="pageUrl" value="/admin/order-manage">
                                                <c:param name="page" value="${p}" />
                                                <c:param name="keyword" value="${keyword}" />
                                                <c:param name="status" value="${selectedStatus}" />
                                            </c:url>
                                            <a class="btn btn-sm ${p == currentPage ? 'btn-update' : 'btn-reset'}"
                                                href="${pageUrl}">${p}</a>
                                        </c:forEach>

                                        <c:if test="${currentPage < totalPages}">
                                            <c:url var="nextUrl" value="/admin/order-manage">
                                                <c:param name="page" value="${currentPage + 1}" />
                                                <c:param name="keyword" value="${keyword}" />
                                                <c:param name="status" value="${selectedStatus}" />
                                            </c:url>
                                            <a class="btn btn-reset btn-sm" href="${nextUrl}">Sau &raquo;</a>
                                        </c:if>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal chi tiết hóa đơn -->
                <c:if test="${not empty detailOrder}">
                    <c:url var="closeModalUrl" value="/admin/order-manage">
                        <c:param name="page" value="${not empty currentPage ? currentPage : 1}" />
                        <c:param name="keyword" value="${keyword}" />
                        <c:param name="status" value="${selectedStatus}" />
                    </c:url>
                    <div
                        style="position:fixed; inset:0; background:rgba(0,0,0,0.45); display:flex; align-items:center; justify-content:center; z-index:999;">
                        <div class="card"
                            style="width:92%; max-width:680px; max-height:85vh; overflow-y:auto; margin:0;">
                            <div
                                style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                                <h2 style="margin:0;">Chi tiết hóa đơn #${detailOrder.id}</h2>
                                <a href="${closeModalUrl}" class="btn btn-reset btn-sm">Đóng ✕</a>
                            </div>

                            <div
                                style="display:grid; grid-template-columns:1fr 1fr; gap:8px; margin-bottom:16px; font-size:14px;">
                                <div>
                                    <strong>Khách hàng:</strong>
                                    <c:out
                                        value="${not empty detailOrder.customerName ? detailOrder.customerName : 'Khách lẻ'}" />
                                </div>
                                <div>
                                    <strong>Nhân viên tạo đơn:</strong>
                                    <c:choose>
                                        <c:when
                                            test="${not empty detailOrder.staffId and not empty staffMap[detailOrder.staffId]}">
                                            <c:out value="${staffMap[detailOrder.staffId]}" />
                                        </c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </div>
                                <div>
                                    <strong>Ngày tạo đơn:</strong>
                                    <fmt:formatDate value="${detailOrder.orderDate}" pattern="dd/MM/yyyy HH:mm" />
                                </div>
                                <div>
                                    <strong>Trạng thái:</strong>
                                    <c:out value="${detailOrder.status}" />
                                </div>
                            </div>

                            <table>
                                <thead>
                                    <tr>
                                        <th>Sản phẩm</th>
                                        <th>Size</th>
                                        <th style="text-align:right;">SL</th>
                                        <th style="text-align:right;">Đơn giá</th>
                                        <th style="text-align:right;">Thành tiền</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${detailItems}">
                                        <tr>
                                            <td>
                                                <c:out value="${item.productName}" />
                                            </td>
                                            <td>
                                                <c:out value="${item.size}" />
                                            </td>
                                            <td style="text-align:right;">${item.quantity}</td>
                                            <td style="text-align:right;">
                                                <fmt:formatNumber value="${item.unitPrice}" type="number"
                                                    maxFractionDigits="0" /> đ
                                            </td>
                                            <td style="text-align:right;">
                                                <fmt:formatNumber value="${item.subtotal}" type="number"
                                                    maxFractionDigits="0" /> đ
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty detailItems}">
                                        <tr>
                                            <td colspan="5" class="empty-row">Không có sản phẩm nào trong đơn hàng này.
                                            </td>
                                        </tr>
                                    </c:if>
                                </tbody>
                            </table>

                            <div style="text-align:right; margin-top:14px; font-size:15px;">
                                <div>
                                    Tạm tính:
                                    <fmt:formatNumber value="${detailOrder.totalAmount}" type="number"
                                        maxFractionDigits="0" /> đ
                                </div>
                                <c:if test="${not empty detailOrder.discountAmount and detailOrder.discountAmount > 0}">
                                    <div style="color:#2e7d32;">
                                        Giảm giá: -
                                        <fmt:formatNumber value="${detailOrder.discountAmount}" type="number"
                                            maxFractionDigits="0" /> đ
                                    </div>
                                </c:if>
                                <div style="font-size:17px; margin-top:4px;">
                                    <strong>
                                        Tổng tiền:
                                        <fmt:formatNumber value="${detailOrder.finalAmount}" type="number"
                                            maxFractionDigits="0" /> đ
                                    </strong>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:if>
            </body>

            </html>