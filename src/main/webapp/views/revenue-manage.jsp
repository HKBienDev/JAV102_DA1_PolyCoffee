<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Doanh Thu — PolyCoffee</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/admin-dashboard.css">
    <style>
        .filter-bar { display: flex; flex-wrap: wrap; gap: 12px; align-items: flex-end; background: #fff; padding: 16px 20px; border-radius: 14px; border: 1px solid #ede5dc; margin-bottom: 20px; }
        .filter-group { display: flex; flex-direction: column; gap: 4px; }
        .filter-group label { font-size: 12px; font-weight: 600; color: #64534c; }
        .filter-group input[type="date"] { padding: 8px 12px; border: 1px solid #d9cdc2; border-radius: 8px; font-family: inherit; }
        .btn-primary { padding: 9px 18px; background: #6f4e37; color: #fff; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; }
        .btn-primary:hover { background: #583c29; }
        .quick-ranges { display: flex; gap: 8px; margin-left: auto; flex-wrap: wrap; }
        .btn-range { padding: 8px 12px; border-radius: 8px; border: 1px solid #e2d6ca; background: #faf6f2; color: #4a352c; text-decoration: none; font-size: 13px; font-weight: 500; }
        .btn-range.active, .btn-range:hover { background: #6f4e37; color: #fff; border-color: #6f4e37; }
        .chart-toggle { display: flex; gap: 6px; }
        .btn-chart-type { padding: 6px 12px; border-radius: 8px; border: 1px solid #e2d6ca; background: #fff; cursor: pointer; font-size: 13px; }
        .btn-chart-type.active { background: #6f4e37; color: #fff; border-color: #6f4e37; }
    </style>
</head>
<body>
<div class="admin-layout">
    <jsp:include page="/views/components/admin-sidebar.jsp">
        <jsp:param name="activePage" value="revenue" />
    </jsp:include>

    <div class="main-wrapper">
        <header class="topbar">
            <div class="topbar-left">
                <button type="button" class="btn-menu-toggle" id="btnOpenSidebar" aria-label="Mở menu">☰</button>
                <div class="topbar-title">
                    <h1>Thống Kê Doanh Thu</h1>
                    <p>Báo cáo doanh thu thực thu và sản phẩm bán chạy theo khoảng thời gian</p>
                </div>
            </div>
        </header>

        <main class="content">
            <c:if test="${not empty error}">
                <div class="alert-error" role="alert"><c:out value="${error}" /></div>
            </c:if>

            <!-- 1. Bộ lọc khoảng thời gian -->
            <form method="get" action="${pageContext.request.contextPath}/admin/revenue" class="filter-bar">
                <div class="filter-group">
                    <label for="fromDate">Từ ngày</label>
                    <input type="date" id="fromDate" name="fromDate" value="${fromDate}" required>
                </div>
                <div class="filter-group">
                    <label for="toDate">Đến ngày</label>
                    <input type="date" id="toDate" name="toDate" value="${toDate}" required>
                </div>
                <button type="submit" class="btn-primary">Xem báo cáo</button>

                <div class="quick-ranges">
                    <a href="?range=today" class="btn-range ${activeRange == 'today' ? 'active' : ''}">Hôm nay</a>
                    <a href="?range=7d" class="btn-range ${activeRange == '7d' ? 'active' : ''}">7 ngày</a>
                    <a href="?range=30d" class="btn-range ${activeRange == '30d' ? 'active' : ''}">30 ngày</a>
                    <a href="?range=month" class="btn-range ${activeRange == 'month' ? 'active' : ''}">Tháng này</a>
                </div>
            </form>

            <!-- 2. 4 Thẻ KPI -->
            <section class="kpi-grid">
                <article class="kpi-card">
                    <div class="kpi-top"><span class="kpi-label">Doanh thu thực thu</span></div>
                    <div class="kpi-value tabular-nums">
                        <fmt:formatNumber value="${totalRevenue}" type="number" maxFractionDigits="0" /> đ
                    </div>
                    <div class="kpi-sub">Chỉ tính đơn COMPLETED</div>
                </article>

                <article class="kpi-card">
                    <div class="kpi-top"><span class="kpi-label">Đơn hàng hoàn thành</span></div>
                    <div class="kpi-value tabular-nums">${completedOrders}</div>
                    <div class="kpi-sub">Đã hủy: <strong>${cancelledOrders}</strong> đơn</div>
                </article>

                <article class="kpi-card">
                    <div class="kpi-top"><span class="kpi-label">Giá trị đơn trung bình</span></div>
                    <div class="kpi-value tabular-nums">
                        <fmt:formatNumber value="${avgOrderValue}" type="number" maxFractionDigits="0" /> đ
                    </div>
                    <div class="kpi-sub">Doanh thu / đơn hoàn thành</div>
                </article>

                <article class="kpi-card">
                    <div class="kpi-top"><span class="kpi-label">Tổng giảm giá / Voucher</span></div>
                    <div class="kpi-value tabular-nums">
                        <fmt:formatNumber value="${totalDiscount}" type="number" maxFractionDigits="0" /> đ
                    </div>
                    <div class="kpi-sub">Trong kỳ lọc đã chọn</div>
                </article>
            </section>

            <!-- 3. Biểu đồ doanh thu -->
            <section class="panel" style="margin-bottom: 20px;">
                <div class="panel-header">
                    <div>
                        <h2>Biểu đồ doanh thu (${fromDate} &rarr; ${toDate})</h2>
                        <p class="panel-sub">Đơn vị tính: VNĐ</p>
                    </div>
                    <div class="chart-toggle">
                        <button type="button" class="btn-chart-type active" data-type="bar">Biểu đồ cột</button>
                        <button type="button" class="btn-chart-type" data-type="line">Biểu đồ đường</button>
                    </div>
                </div>
                <div class="chart-container" style="height: 320px;">
                    <canvas id="revenueChart"></canvas>
                </div>
            </section>

            <!-- 4. Top 5 thức uống bán chạy -->
            <section class="panel" style="margin-bottom: 20px;">
                <div class="panel-header">
                    <div>
                        <h2>Top 5 thức uống bán chạy</h2>
                        <p class="panel-sub">Xếp hạng theo số lượng ly bán ra trong khoảng thời gian đã chọn</p>
                    </div>
                </div>
                <div class="table-wrapper">
                    <table class="orders-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Tên thức uống</th>
                                <th class="text-right">Số lượng bán</th>
                                <th class="text-right">Doanh thu mang lại</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty topProducts}">
                                    <tr><td colspan="4" class="empty-state">Chưa có dữ liệu bán hàng trong khoảng thời gian này.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="p" items="${topProducts}" varStatus="st">
                                        <tr>
                                            <td><strong>#${st.index + 1}</strong></td>
                                            <td><c:out value="${p.productName}" /></td>
                                            <td class="text-right tabular-nums">${p.totalQuantity} ly</td>
                                            <td class="text-right tabular-nums">
                                                <fmt:formatNumber value="${p.totalRevenue}" type="number" maxFractionDigits="0" /> đ
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </section>

            <!-- 5. Bảng chi tiết doanh thu theo từng ngày -->
            <section class="panel">
                <div class="panel-header">
                    <div><h2>Chi tiết doanh thu theo ngày</h2></div>
                </div>
                <div class="table-wrapper">
                    <table class="orders-table">
                        <thead>
                            <tr>
                                <th>Ngày</th>
                                <th class="text-right">Số đơn hoàn thành</th>
                                <th class="text-right">Giảm giá</th>
                                <th class="text-right">Doanh thu thực thu</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="d" items="${dailyRevenues}">
                                <tr>
                                    <td class="tabular-nums">${d.date}</td>
                                    <td class="text-right tabular-nums">${d.orderCount}</td>
                                    <td class="text-right tabular-nums">
                                        <fmt:formatNumber value="${d.discount}" type="number" maxFractionDigits="0" /> đ
                                    </td>
                                    <td class="text-right tabular-nums">
                                        <strong><fmt:formatNumber value="${d.revenue}" type="number" maxFractionDigits="0" /> đ</strong>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js" defer></script>
<script>
    document.addEventListener("DOMContentLoaded", function () {
        const canvas = document.getElementById("revenueChart");
        if (!canvas || typeof Chart === "undefined") return;

        const labels = ${not empty chartLabelsJson ? chartLabelsJson : '[]'};
        const values = ${not empty chartValuesJson ? chartValuesJson : '[]'};
        const vndFmt = new Intl.NumberFormat("vi-VN");
        let chartInstance = null;

        function renderChart(type) {
            if (chartInstance) chartInstance.destroy();
            chartInstance = new Chart(canvas.getContext("2d"), {
                type: type,
                data: {
                    labels: labels,
                    datasets: [{
                        label: "Doanh thu (VNĐ)",
                        data: values,
                        backgroundColor: type === "bar" ? "#6f4e37" : "rgba(111, 78, 55, 0.15)",
                        borderColor: "#6f4e37",
                        borderWidth: 2,
                        borderRadius: type === "bar" ? 6 : 0,
                        fill: type === "line",
                        tension: 0.3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            callbacks: {
                                label: (item) => " " + vndFmt.format(item.parsed.y || 0) + " đ"
                            }
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: { callback: (val) => vndFmt.format(val) + " đ" }
                        }
                    }
                }
            });
        }

        renderChart("bar");

        document.querySelectorAll(".btn-chart-type").forEach(btn => {
            btn.addEventListener("click", function () {
                document.querySelectorAll(".btn-chart-type").forEach(b => b.classList.remove("active"));
                this.classList.add("active");
                renderChart(this.dataset.type);
            });
        });
    });
</script>
</body>
</html>