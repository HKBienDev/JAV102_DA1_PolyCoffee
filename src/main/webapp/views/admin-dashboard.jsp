<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Tổng Quan Quản Trị — PolyCoffee</title>

                    <!-- Google Fonts hỗ trợ tiếng Việt (font-display: swap) -->
                    <link rel="preconnect" href="https://fonts.googleapis.com">
                    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                    <link
                        href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@600;700&display=swap"
                        rel="stylesheet">

                    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/admin-dashboard.css">
                </head>

                <body>
                    <a href="#main-content" class="skip-link">Chuyển đến nội dung chính</a>

                    <c:set var="displayName"
                        value="${not empty sessionScope.currentUser.fullName ? sessionScope.currentUser.fullName : (not empty sessionScope.currentUser.username ? sessionScope.currentUser.username : 'Quản trị viên')}" />
                    <c:set var="avatarChar" value="${fn:toUpperCase(fn:substring(displayName, 0, 1))}" />
                    <c:set var="roleLabel"
                        value="${not empty sessionScope.currentRole ? sessionScope.currentRole : 'ADMIN'}" />

                    <div class="admin-layout">
                        <jsp:include page="/views/components/admin-sidebar.jsp">
                            <jsp:param name="activePage" value="dashboard" />
                        </jsp:include>

                        <!-- ===== KHU VỰC NỘI DUNG BÊN PHẢI ===== -->
                        <div class="main-wrapper">
                            <header class="topbar">
                                <div class="topbar-left">
                                    <button type="button" class="btn-menu-toggle" id="btnOpenSidebar"
                                        aria-label="Mở thanh điều hướng" aria-controls="adminSidebar"
                                        aria-expanded="false">
                                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round" aria-hidden="true">
                                            <line x1="3" y1="6" x2="21" y2="6" />
                                            <line x1="3" y1="12" x2="21" y2="12" />
                                            <line x1="3" y1="18" x2="21" y2="18" />
                                        </svg>
                                    </button>
                                    <div class="topbar-title">
                                        <h1>Tổng Quan Kinh Doanh</h1>
                                        <p>Theo dõi doanh thu, đơn hàng, thực đơn và nhân sự PolyCoffee theo thời gian
                                            thực</p>
                                    </div>
                                </div>

                                <div class="topbar-user">
                                    <div class="user-chip">
                                        <div class="user-avatar" aria-hidden="true">${avatarChar}</div>
                                        <div class="user-meta">
                                            <span class="user-name">
                                                <c:out value="${displayName}" />
                                            </span>
                                            <span class="role-badge">
                                                <c:out value="${roleLabel}" />
                                            </span>
                                        </div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/logout" class="btn-top-logout"
                                        aria-label="Đăng xuất khỏi hệ thống">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round" aria-hidden="true">
                                            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                                            <polyline points="16 17 21 12 16 7" />
                                            <line x1="21" y1="12" x2="9" y2="12" />
                                        </svg>
                                        <span>Đăng xuất</span>
                                    </a>
                                </div>
                            </header>

                            <main class="content" id="main-content">
                                <!-- Thông báo lỗi (nếu có) -->
                                <c:if test="${not empty error}">
                                    <div class="alert-error" role="alert">
                                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round" aria-hidden="true">
                                            <circle cx="12" cy="12" r="10" />
                                            <line x1="12" y1="8" x2="12" y2="12" />
                                            <line x1="12" y1="16" x2="12.01" y2="16" />
                                        </svg>
                                        <span>
                                            <c:out value="${error}" />
                                        </span>
                                    </div>
                                </c:if>

                                <!-- ===== 4 THẺ KPI ===== -->
                                <section class="kpi-grid" aria-label="Chỉ số thống kê chính">
                                    <article class="kpi-card">
                                        <div class="kpi-top">
                                            <span class="kpi-label">Tổng doanh thu hoàn thành</span>
                                            <div class="kpi-icon icon-revenue" aria-hidden="true">
                                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                    stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                    stroke-linejoin="round">
                                                    <line x1="12" y1="1" x2="12" y2="23" />
                                                    <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6" />
                                                </svg>
                                            </div>
                                        </div>
                                        <div class="kpi-value tabular-nums">
                                            <fmt:formatNumber value="${not empty totalRevenue ? totalRevenue : 0}"
                                                type="number" maxFractionDigits="0" /> đ
                                        </div>
                                        <div class="kpi-sub">
                                            <span>7 ngày gần nhất:</span>
                                            <strong class="tabular-nums">
                                                <fmt:formatNumber
                                                    value="${not empty last7DaysRevenue ? last7DaysRevenue : 0}"
                                                    type="number" maxFractionDigits="0" /> đ
                                            </strong>
                                        </div>
                                    </article>

                                    <article class="kpi-card">
                                        <div class="kpi-top">
                                            <span class="kpi-label">Tổng số đơn hàng</span>
                                            <div class="kpi-icon icon-orders" aria-hidden="true">
                                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                    stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                    stroke-linejoin="round">
                                                    <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z" />
                                                    <path d="M3 6h18" />
                                                    <path d="M16 10a4 4 0 0 1-8 0" />
                                                </svg>
                                            </div>
                                        </div>
                                        <div class="kpi-value tabular-nums">
                                            <fmt:formatNumber value="${not empty totalOrders ? totalOrders : 0}"
                                                type="number" />
                                        </div>
                                        <div class="kpi-sub">
                                            <c:choose>
                                                <c:when test="${pendingOrders > 0}">
                                                    <span class="kpi-pill kpi-pill-warn tabular-nums">${pendingOrders}
                                                        đơn chờ xử lý</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="kpi-pill kpi-pill-ok">Không có đơn tồn đọng</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </article>

                                    <article class="kpi-card">
                                        <div class="kpi-top">
                                            <span class="kpi-label">Thực đơn &amp; Danh mục</span>
                                            <div class="kpi-icon icon-menu" aria-hidden="true">
                                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                    stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                    stroke-linejoin="round">
                                                    <path d="M17 8h1a4 4 0 1 1 0 8h-1" />
                                                    <path d="M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4Z" />
                                                </svg>
                                            </div>
                                        </div>
                                        <div class="kpi-value tabular-nums">
                                            <fmt:formatNumber value="${not empty totalProducts ? totalProducts : 0}"
                                                type="number" /> món
                                        </div>
                                        <div class="kpi-sub">
                                            <strong class="tabular-nums">${not empty availableProducts ?
                                                availableProducts : 0}</strong> đang bán
                                            &middot;
                                            <strong class="tabular-nums">${not empty totalCategories ? totalCategories :
                                                0}</strong> danh mục
                                        </div>
                                    </article>

                                    <article class="kpi-card">
                                        <div class="kpi-top">
                                            <span class="kpi-label">Đội ngũ nhân sự</span>
                                            <div class="kpi-icon icon-staff" aria-hidden="true">
                                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                    stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                    stroke-linejoin="round">
                                                    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                                                    <circle cx="9" cy="7" r="4" />
                                                    <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
                                                    <path d="M16 3.13a4 4 0 0 1 0 7.75" />
                                                </svg>
                                            </div>
                                        </div>
                                        <div class="kpi-value tabular-nums">
                                            <fmt:formatNumber value="${not empty totalStaff ? totalStaff : 0}"
                                                type="number" />
                                        </div>
                                        <div class="kpi-sub">
                                            <span>Tài khoản nhân viên &amp; quản trị</span>
                                        </div>
                                    </article>
                                </section>

                                <!-- ===== BENTO 2 CỘT: BIỂU ĐỒ 7 NGÀY + LỐI TẮT NHANH ===== -->
                                <section class="bento-grid" aria-label="Biểu đồ doanh thu và lối tắt quản lý">
                                    <div class="panel">
                                        <div class="panel-header">
                                            <div>
                                                <h2>Doanh thu 7 ngày gần nhất</h2>
                                                <p class="panel-sub">Chỉ thống kê các đơn hàng ở trạng thái hoàn thành
                                                    (COMPLETED)</p>
                                            </div>
                                            <span class="metric-chip tabular-nums">
                                                <fmt:formatNumber
                                                    value="${not empty last7DaysRevenue ? last7DaysRevenue : 0}"
                                                    type="number" maxFractionDigits="0" /> đ
                                            </span>
                                        </div>
                                        <div class="chart-container">
                                            <canvas id="revenueChart" aria-label="Biểu đồ cột doanh thu 7 ngày gần nhất"
                                                role="img"></canvas>
                                        </div>
                                    </div>

                                    <div class="panel">
                                        <div class="panel-header">
                                            <div>
                                                <h2>Lối tắt quản lý</h2>
                                                <p class="panel-sub">Truy cập nhanh các phân hệ nghiệp vụ</p>
                                            </div>
                                        </div>

                                        <div class="quick-list">
                                            <a href="${pageContext.request.contextPath}/admin/product-manage"
                                                class="quick-card">
                                                <div class="quick-icon" aria-hidden="true">
                                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                        stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                        stroke-linejoin="round">
                                                        <path d="M17 8h1a4 4 0 1 1 0 8h-1" />
                                                        <path d="M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4Z" />
                                                    </svg>
                                                </div>
                                                <div class="quick-info">
                                                    <h3>Quản lý thực đơn</h3>
                                                    <p>Thêm, sửa giá, ảnh và trạng thái ${not empty totalProducts ?
                                                        totalProducts : 0} sản phẩm</p>
                                                </div>
                                                <svg class="quick-arrow" width="18" height="18" viewBox="0 0 24 24"
                                                    fill="none" stroke="currentColor" stroke-width="2"
                                                    stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                    <polyline points="9 18 15 12 9 6" />
                                                </svg>
                                            </a>

                                            <a href="${pageContext.request.contextPath}/admin/category-manage"
                                                class="quick-card">
                                                <div class="quick-icon" aria-hidden="true">
                                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                        stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                        stroke-linejoin="round">
                                                        <path d="M4 6h16" />
                                                        <path d="M4 12h16" />
                                                        <path d="M4 18h10" />
                                                    </svg>
                                                </div>
                                                <div class="quick-info">
                                                    <h3>Quản lý danh mục</h3>
                                                    <p>Thêm, sửa, ẩn/hiện ${not empty totalCategories ?
                                                        totalCategories : 0} danh mục sản phẩm</p>
                                                </div>
                                                <svg class="quick-arrow" width="18" height="18" viewBox="0 0 24 24"
                                                    fill="none" stroke="currentColor" stroke-width="2"
                                                    stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                    <polyline points="9 18 15 12 9 6" />
                                                </svg>
                                            </a>

                                            <a href="${pageContext.request.contextPath}/admin/user-manage"
                                                class="quick-card">
                                                <div class="quick-icon" aria-hidden="true">
                                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                        stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                        stroke-linejoin="round">
                                                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                                                        <circle cx="9" cy="7" r="4" />
                                                        <line x1="19" y1="8" x2="19" y2="14" />
                                                        <line x1="22" y1="11" x2="16" y2="11" />
                                                    </svg>
                                                </div>
                                                <div class="quick-info">
                                                    <h3>Quản lý nhân sự</h3>
                                                    <p>Phân quyền và quản lý ${not empty totalStaff ? totalStaff : 0}
                                                        tài khoản nhân viên</p>
                                                </div>
                                                <svg class="quick-arrow" width="18" height="18" viewBox="0 0 24 24"
                                                    fill="none" stroke="currentColor" stroke-width="2"
                                                    stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                    <polyline points="9 18 15 12 9 6" />
                                                </svg>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/admin/order-manage"
                                                class="quick-card">
                                                <div class="quick-icon" aria-hidden="true">
                                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                        stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                        stroke-linejoin="round">
                                                        <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z" />
                                                        <path d="M3 6h18" />
                                                        <path d="M16 10a4 4 0 0 1-8 0" />
                                                    </svg>
                                                </div>
                                                <div class="quick-info">
                                                    <h3>Quản lý hóa đơn</h3>
                                                    <p>Tra cứu và lọc ${not empty totalOrders ? totalOrders : 0}
                                                        hóa đơn bán hàng</p>
                                                </div>
                                                <svg class="quick-arrow" width="18" height="18" viewBox="0 0 24 24"
                                                    fill="none" stroke="currentColor" stroke-width="2"
                                                    stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                    <polyline points="9 18 15 12 9 6" />
                                                </svg>
                                            </a>

                                        </div>

                                        <div class="quick-note">
                                            <strong>Mẹo vận hành:</strong> Kiểm tra thường xuyên các đơn hàng ở trạng
                                            thái <em>Chờ xử lý</em> để đảm bảo tốc độ phục vụ tại quầy.
                                        </div>
                                    </div>
                                </section>

                                <div class="panel-header">
                                    <div>
                                        <h2>5 đơn hàng gần nhất</h2>
                                        <p class="panel-sub">Cập nhật tự động theo thời gian tạo đơn mới nhất</p>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/order-manage" class="metric-chip"
                                        style="text-decoration: none;">
                                        Xem tất cả &rarr;
                                    </a>
                                </div>

                                <div class="table-wrapper">
                                    <table class="orders-table">
                                        <thead>
                                            <tr>
                                                <th>Mã đơn</th>
                                                <th>Khách hàng</th>
                                                <th>Loại đơn</th>
                                                <th>Thanh toán</th>
                                                <th class="text-right">Thành tiền</th>
                                                <th>Trạng thái</th>
                                                <th class="text-right">Thời gian</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:choose>
                                                <c:when test="${empty recentOrders}">
                                                    <tr>
                                                        <td colspan="7" class="empty-state">
                                                            <svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                                                stroke="currentColor" stroke-width="1.6"
                                                                stroke-linecap="round" stroke-linejoin="round"
                                                                aria-hidden="true">
                                                                <path
                                                                    d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z" />
                                                                <path d="M3 6h18" />
                                                            </svg>
                                                            <p>Chưa có đơn hàng nào trong hệ thống.</p>
                                                        </td>
                                                    </tr>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach var="o" items="${recentOrders}">
                                                        <tr>
                                                            <td class="order-id tabular-nums">#${o.id}</td>
                                                            <td>
                                                                <c:out
                                                                    value="${not empty o.customerName ? o.customerName : 'Khách lẻ'}" />
                                                            </td>
                                                            <td>
                                                                <c:out
                                                                    value="${not empty o.orderType ? o.orderType : 'Tại quầy'}" />
                                                            </td>
                                                            <td>
                                                                <c:out
                                                                    value="${not empty o.paymentMethod ? o.paymentMethod : '—'}" />
                                                            </td>
                                                            <td class="order-amount text-right tabular-nums">
                                                                <fmt:formatNumber
                                                                    value="${not empty o.finalAmount ? o.finalAmount : 0}"
                                                                    type="number" maxFractionDigits="0" /> đ
                                                            </td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${o.status == 'COMPLETED'}">
                                                                        <span class="badge badge-completed">Hoàn
                                                                            thành</span>
                                                                    </c:when>
                                                                    <c:when test="${o.status == 'PENDING'}">
                                                                        <span class="badge badge-pending">Chờ xử
                                                                            lý</span>
                                                                    </c:when>
                                                                    <c:when test="${o.status == 'CANCELLED'}">
                                                                        <span class="badge badge-cancelled">Đã
                                                                            hủy</span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <span class="badge badge-other">
                                                                            <c:out value="${o.status}" />
                                                                        </span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                            <td class="text-right tabular-nums">
                                                                <c:if test="${not empty o.orderDate}">
                                                                    <fmt:formatDate value="${o.orderDate}"
                                                                        pattern="dd/MM/yyyy HH:mm" />
                                                                </c:if>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                </c:otherwise>
                                            </c:choose>
                                        </tbody>
                                    </table>
                                </div>
                                </section>
                            </main>
                        </div>
                    </div>

                    <!-- Chart.js 4.x CDN -->
                    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js" defer></script>
                    <script>
                        document.addEventListener("DOMContentLoaded", function () {
                            // Vẽ biểu đồ cột Doanh thu 7 ngày gần nhất
                            const canvas = document.getElementById("revenueChart");
                            if (canvas && typeof Chart !== "undefined") {
                                const labels = ${ not empty chartLabelsJson ?chartLabelsJson: '[]'};
                                const values = ${ not empty chartValuesJson ?chartValuesJson: '[]'};
                                const ctx = canvas.getContext("2d");

                                const barGradient = ctx.createLinearGradient(0, 0, 0, 280);
                                barGradient.addColorStop(0, "#6f4e37");
                                barGradient.addColorStop(1, "#b68452");

                                const vndFmt = new Intl.NumberFormat("vi-VN");

                                new Chart(ctx, {
                                    type: "bar",
                                    data: {
                                        labels: labels,
                                        datasets: [{
                                            label: "Doanh thu (VNĐ)",
                                            data: values,
                                            backgroundColor: barGradient,
                                            hoverBackgroundColor: "#583c29",
                                            borderRadius: 8,
                                            borderSkipped: false,
                                            maxBarThickness: 44
                                        }]
                                    },
                                    options: {
                                        responsive: true,
                                        maintainAspectRatio: false,
                                        plugins: {
                                            legend: { display: false },
                                            tooltip: {
                                                backgroundColor: "#2c1a16",
                                                titleColor: "#ffffff",
                                                bodyColor: "#f3ebe4",
                                                padding: 12,
                                                cornerRadius: 8,
                                                callbacks: {
                                                    label: (item) => " " + vndFmt.format(item.parsed.y || 0) + " đ"
                                                }
                                            }
                                        },
                                        scales: {
                                            x: {
                                                grid: { display: false },
                                                ticks: { color: "#64534c", font: { family: "Inter, sans-serif", size: 12 } }
                                            },
                                            y: {
                                                beginAtZero: true,
                                                border: { display: false },
                                                grid: { color: "#f0e7df" },
                                                ticks: {
                                                    color: "#78665e",
                                                    font: { family: "Inter, sans-serif", size: 12 },
                                                    callback: (val) => vndFmt.format(val) + " đ"
                                                }
                                            }
                                        }
                                    }
                                });
                            }
                        });
                    </script>
                </body>

                </html>