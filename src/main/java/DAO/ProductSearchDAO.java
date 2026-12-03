package DAO;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import entity.Product;
import utils.JdbcUtil;

public class ProductSearchDAO {

    // Chuyển 1 dòng ResultSet thành đối tượng Product
    private Product mapProduct(ResultSet rs) throws SQLException {
        return Product.builder()
                .id(rs.getInt("id"))
                .categoryId(rs.getInt("category_id"))
                .name(rs.getString("name"))
                .description(rs.getString("description"))
                .imageUrl(rs.getString("image_url"))
                .available(rs.getBoolean("is_available"))
                .createdAt(rs.getTimestamp("created_at"))
                .build();
    }

    // Đóng kết nối an toàn sau khi truy vấn
    private void closeResultSet(ResultSet rs) {
        if (rs == null) return;
        Statement stmt = null;
        Connection conn = null;
        try { stmt = rs.getStatement(); } catch (SQLException ignored) {}
        try { if (stmt != null) conn = stmt.getConnection(); } catch (SQLException ignored) {}
        try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
        try { if (stmt != null) stmt.close(); } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }

    /**
     * Tìm kiếm sản phẩm theo tên (từng chữ, tên hoàn chỉnh hoặc các từ tương ứng)
     * kết hợp lọc theo phân loại danh mục (categoryId).
     */
    public List<Product> searchAndFilter(String keyword, int categoryId) {
        StringBuilder sql = new StringBuilder(
                "SELECT p.* FROM products p "
              + "LEFT JOIN categories c ON p.category_id = c.id "
              + "WHERE COALESCE(p.is_available, TRUE) = TRUE "
              + "AND (c.id IS NULL OR COALESCE(c.is_active, TRUE) = TRUE) ");

        List<Object> params = new ArrayList<>();

        // Lọc theo danh mục nếu có chọn
        if (categoryId > 0) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
        }

        // Tìm kiếm từng chữ / nhiều từ rời rạc / tên hoàn chỉnh (ILIKE không phân biệt hoa thường)
        if (keyword != null && !keyword.trim().isEmpty()) {
            String[] tokens = keyword.trim().split("\\s+");
            for (String token : tokens) {
                sql.append("AND (p.name ILIKE ? OR COALESCE(p.description, '') ILIKE ?) ");
                String pattern = "%" + token + "%";
                params.add(pattern);
                params.add(pattern);
            }
        }

        sql.append("ORDER BY p.id ASC");

        List<Product> list = new ArrayList<>();
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql.toString(), params.toArray());
            while (rs.next()) {
                list.add(mapProduct(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi tìm kiếm và lọc sản phẩm", e);
        } finally {
            closeResultSet(rs);
        }
    }

    // Lọc nhanh sản phẩm theo danh mục
    public List<Product> filterByCategory(int categoryId) {
        return searchAndFilter(null, categoryId);
    }

    // Lưu lịch sử tìm kiếm cho tài khoản đã đăng nhập
    public void saveSearchHistory(int userId, String keyword) {
        if (userId <= 0 || keyword == null || keyword.trim().isEmpty()) return;
        String cleanKeyword = keyword.trim();
        try {
            JdbcUtil.executeUpdate(
                    "DELETE FROM search_history WHERE user_id = ? AND LOWER(keyword) = LOWER(?)",
                    userId, cleanKeyword);
            JdbcUtil.executeUpdate(
                    "INSERT INTO search_history (user_id, keyword, searched_at) VALUES (?, ?, CURRENT_TIMESTAMP)",
                    userId, cleanKeyword);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // Lấy danh sách lịch sử tìm kiếm gần nhất của từng tài khoản
    public List<String> getSearchHistoryByUser(int userId, int limit) {
        List<String> history = new ArrayList<>();
        if (userId <= 0) return history;

        String sql = "SELECT keyword FROM search_history WHERE user_id = ? ORDER BY searched_at DESC LIMIT ?";
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, userId, limit);
            while (rs.next()) {
                history.add(rs.getString("keyword"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResultSet(rs);
        }
        return history;
    }

    // Xóa 1 từ khóa trong lịch sử của tài khoản
    public void deleteSearchHistoryItem(int userId, String keyword) {
        if (userId <= 0 || keyword == null || keyword.isBlank()) return;
        try {
            JdbcUtil.executeUpdate(
                    "DELETE FROM search_history WHERE user_id = ? AND LOWER(keyword) = LOWER(?)",
                    userId, keyword.trim());
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // Xóa toàn bộ lịch sử của tài khoản
    public void clearSearchHistory(int userId) {
        if (userId <= 0) return;
        try {
            JdbcUtil.executeUpdate("DELETE FROM search_history WHERE user_id = ?", userId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}