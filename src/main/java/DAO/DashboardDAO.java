package DAO;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import dto.DashboardSummary;
import entity.Order;
import utils.JdbcUtil;

public class DashboardDAO {

    private static final String KPI_SQL = """
            SELECT
                (SELECT COUNT(*) FROM products) AS total_products,
                (SELECT COUNT(*) FILTER (WHERE is_available = TRUE) FROM products) AS available_products,
                (SELECT COUNT(*) FROM categories) AS total_categories,
                (SELECT COUNT(*)
                 FROM users u
                 JOIN roles r ON u.role_id = r.id
                 WHERE UPPER(TRIM(r.name)) <> 'CUSTOMER') AS total_staff,
                COUNT(*) AS total_orders,
                COUNT(*) FILTER (WHERE status = 'PENDING') AS pending_orders,
                COALESCE(SUM(final_amount) FILTER (WHERE status = 'COMPLETED'), 0) AS total_revenue
            FROM orders
            """;

    private static final String REVENUE_7_DAYS_SQL = """
            SELECT
                DATE(order_date) AS order_day,
                COALESCE(SUM(final_amount), 0) AS daily_revenue
            FROM orders
            WHERE status = 'COMPLETED'
              AND order_date >= CURRENT_DATE - INTERVAL '6 days'
            GROUP BY DATE(order_date)
            ORDER BY order_day ASC
            """;

    private static final String RECENT_ORDERS_SQL = """
            SELECT id, customer_id, staff_id, shift_id, pager_id, order_type,
                   total_amount, discount_amount, final_amount, status,
                   payment_method, customer_name, customer_phone, note, order_date
            FROM orders
            ORDER BY order_date DESC, id DESC
            LIMIT 5
            """;

    public DashboardSummary getSummary() {
        DashboardSummary summary = new DashboardSummary();

        // Khởi tạo sẵn 7 ngày gần nhất với giá trị 0 để biểu đồ không bị thiếu ngày
        Map<LocalDate, BigDecimal> dailyMap = new LinkedHashMap<>();
        LocalDate today = LocalDate.now();
        for (int i = 6; i >= 0; i--) {
            dailyMap.put(today.minusDays(i), BigDecimal.ZERO);
        }

        // Mở ĐÚNG 1 Connection cho cả 3 query
        try (Connection conn = JdbcUtil.getConnection()) {

            // 1. Lấy toàn bộ KPI trong 1 query
            try (PreparedStatement ps = conn.prepareStatement(KPI_SQL);
                    ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    summary.setTotalProducts(rs.getInt("total_products"));
                    summary.setAvailableProducts(rs.getInt("available_products"));
                    summary.setTotalCategories(rs.getInt("total_categories"));
                    summary.setTotalStaff(rs.getInt("total_staff"));
                    summary.setTotalOrders(rs.getInt("total_orders"));
                    summary.setPendingOrders(rs.getInt("pending_orders"));
                    summary.setTotalRevenue(rs.getBigDecimal("total_revenue"));
                }
            }

            // 2. Lấy doanh thu 7 ngày gần nhất bằng GROUP BY trên PostgreSQL
            BigDecimal last7Days = BigDecimal.ZERO;
            try (PreparedStatement ps = conn.prepareStatement(REVENUE_7_DAYS_SQL);
                    ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Date sqlDate = rs.getDate("order_day");
                    BigDecimal rev = rs.getBigDecimal("daily_revenue");
                    if (sqlDate != null && rev != null) {
                        LocalDate day = sqlDate.toLocalDate();
                        if (dailyMap.containsKey(day)) {
                            dailyMap.put(day, rev);
                            last7Days = last7Days.add(rev);
                        }
                    }
                }
            }
            summary.setDailyRevenueMap(dailyMap);
            summary.setLast7DaysRevenue(last7Days);

            // 3. Lấy 5 đơn hàng mới nhất
            List<Order> recentOrders = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(RECENT_ORDERS_SQL);
                    ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    recentOrders.add(Order.builder()
                            .id(rs.getInt("id"))
                            .customerId((Integer) rs.getObject("customer_id"))
                            .staffId((Integer) rs.getObject("staff_id"))
                            .shiftId((Integer) rs.getObject("shift_id"))
                            .pagerId((Integer) rs.getObject("pager_id"))
                            .orderType(rs.getString("order_type"))
                            .totalAmount(rs.getBigDecimal("total_amount"))
                            .discountAmount(rs.getBigDecimal("discount_amount"))
                            .finalAmount(rs.getBigDecimal("final_amount"))
                            .status(rs.getString("status"))
                            .paymentMethod(rs.getString("payment_method"))
                            .customerName(rs.getString("customer_name"))
                            .customerPhone(rs.getString("customer_phone"))
                            .note(rs.getString("note"))
                            .orderDate(rs.getTimestamp("order_date"))
                            .build());
                }
            }
            summary.setRecentOrders(recentOrders);

        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn dữ liệu Dashboard", e);
        }

        return summary;
    }
}