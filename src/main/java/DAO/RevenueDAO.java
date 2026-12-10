package DAO;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import dto.DailyRevenue;
import dto.TopProduct;
import utils.JdbcUtil;

public class RevenueDAO {

    /** 1. Doanh thu theo từng ngày (chỉ tính đơn COMPLETED) */
    public List<DailyRevenue> getDailyRevenue(Timestamp start, Timestamp end) {
        String sql = """
                SELECT
                    CAST(order_date AS DATE) AS report_date,
                    COUNT(*) AS order_count,
                    COALESCE(SUM(final_amount), 0) AS total_revenue,
                    COALESCE(SUM(discount_amount), 0) AS total_discount
                FROM orders
                WHERE status = 'COMPLETED'
                  AND order_date >= ?
                  AND order_date < ?
                GROUP BY CAST(order_date AS DATE)
                ORDER BY report_date ASC
                """;
        List<DailyRevenue> list = new ArrayList<>();
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, start, end);
            while (rs.next()) {
                LocalDate date = rs.getDate("report_date").toLocalDate();
                list.add(DailyRevenue.builder()
                        .date(date)
                        .orderCount(rs.getInt("order_count"))
                        .revenue(rs.getBigDecimal("total_revenue"))
                        .discount(rs.getBigDecimal("total_discount"))
                        .build());
            }
            return list;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi thống kê doanh thu theo ngày", ex);
        } finally {
            close(rs);
        }
    }

    /** 2. Tổng hợp KPI trong khoảng thời gian */
    public Map<String, Object> getSummary(Timestamp start, Timestamp end) {
        String sql = """
                SELECT
                    COUNT(*) FILTER (WHERE status = 'COMPLETED') AS completed_orders,
                    COUNT(*) FILTER (WHERE status = 'CANCELLED') AS cancelled_orders,
                    COALESCE(SUM(final_amount) FILTER (WHERE status = 'COMPLETED'), 0) AS total_revenue,
                    COALESCE(SUM(discount_amount) FILTER (WHERE status = 'COMPLETED'), 0) AS total_discount
                FROM orders
                WHERE order_date >= ?
                  AND order_date < ?
                """;
        Map<String, Object> summary = new HashMap<>();
        summary.put("completedOrders", 0);
        summary.put("cancelledOrders", 0);
        summary.put("totalRevenue", BigDecimal.ZERO);
        summary.put("totalDiscount", BigDecimal.ZERO);

        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, start, end);
            if (rs.next()) {
                summary.put("completedOrders", rs.getInt("completed_orders"));
                summary.put("cancelledOrders", rs.getInt("cancelled_orders"));
                summary.put("totalRevenue", rs.getBigDecimal("total_revenue"));
                summary.put("totalDiscount", rs.getBigDecimal("total_discount"));
            }
            return summary;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi thống kê tổng quan doanh thu", ex);
        } finally {
            close(rs);
        }
    }

    /** 3. Top thức uống bán chạy theo khoảng thời gian */
    public List<TopProduct> getTopProducts(Timestamp start, Timestamp end, int limit) {
        String sql = """
                SELECT
                    p.id,
                    p.name,
                    SUM(oi.quantity) AS total_qty,
                    COALESCE(SUM(oi.subtotal), 0) AS total_revenue
                FROM order_items oi
                JOIN orders o ON oi.order_id = o.id
                JOIN product_sizes ps ON oi.product_size_id = ps.id
                JOIN products p ON ps.product_id = p.id
                WHERE o.status = 'COMPLETED'
                  AND o.order_date >= ?
                  AND o.order_date < ?
                GROUP BY p.id, p.name
                ORDER BY total_qty DESC, total_revenue DESC
                LIMIT ?
                """;
        List<TopProduct> list = new ArrayList<>();
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, start, end, limit);
            while (rs.next()) {
                list.add(TopProduct.builder()
                        .productId(rs.getInt("id"))
                        .productName(rs.getString("name"))
                        .totalQuantity(rs.getInt("total_qty"))
                        .totalRevenue(rs.getBigDecimal("total_revenue"))
                        .build());
            }
            return list;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi thống kê top thức uống bán chạy", ex);
        } finally {
            close(rs);
        }
    }

    private void close(ResultSet rs) {
        if (rs == null) return;
        try {
            Statement st = rs.getStatement();
            try (Connection c = (st != null ? st.getConnection() : null)) {
                rs.close();
            }
        } catch (SQLException ignored) {
        }
    }
}