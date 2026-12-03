package DAO;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import entity.ProductSize;
import utils.JdbcUtil;

public class ProductSizeDAO implements CrudDAO<ProductSize, Integer> {

    private ProductSize mapRow(ResultSet rs) throws SQLException {
        return ProductSize.builder()
                .id(rs.getInt("id"))
                .productId(rs.getInt("product_id"))
                .size(rs.getString("size"))
                .price(rs.getBigDecimal("price"))
                .available(rs.getBoolean("is_available"))
                .build();
    }

    private void closeResultSet(ResultSet rs) {
        if (rs == null) {
            return;
        }
        Statement stmt = null;
        Connection conn = null;
        try {
            stmt = rs.getStatement();
        } catch (SQLException ignored) {
        }
        try {
            if (stmt != null) {
                conn = stmt.getConnection();
            }
        } catch (SQLException ignored) {
        }
        try {
            rs.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (stmt != null) {
                stmt.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (conn != null) {
                conn.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public int create(ProductSize entity) {
        String sql = "INSERT INTO product_sizes (product_id, size, price, is_available) VALUES (?, ?, ?, ?)";
        try {
            return JdbcUtil.executeUpdate(
                    sql,
                    entity.getProductId(),
                    entity.getSize(),
                    entity.getPrice(),
                    entity.isAvailable());
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi thêm mới ProductSize", e);
        }
    }

    @Override
    public int update(ProductSize entity) {
        String sql = "UPDATE product_sizes SET product_id = ?, size = ?, price = ?, is_available = ? WHERE id = ?";
        try {
            return JdbcUtil.executeUpdate(
                    sql,
                    entity.getProductId(),
                    entity.getSize(),
                    entity.getPrice(),
                    entity.isAvailable(),
                    entity.getId());
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật ProductSize", e);
        }
    }

    @Override
    public int delete(Integer id) {
        String sql = "DELETE FROM product_sizes WHERE id = ?";
        try {
            return JdbcUtil.executeUpdate(sql, id);
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi xóa ProductSize", e);
        }
    }

    @Override
    public int count() {
        String sql = "SELECT COUNT(*) FROM product_sizes";
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql);
            if (rs.next()) {
                return rs.getInt(1);
            }
            return 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi đếm ProductSize", e);
        } finally {
            closeResultSet(rs);
        }
    }

    @Override
    public List<ProductSize> findAll() {
        String sql = "SELECT id, product_id, size, price, is_available FROM product_sizes ORDER BY product_id ASC, price ASC, id ASC";
        return findBySql(sql);
    }

    @Override
    public ProductSize findById(Integer id) {
        String sql = "SELECT id, product_id, size, price, is_available FROM product_sizes WHERE id = ?";
        List<ProductSize> list = findBySql(sql, id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<ProductSize> findBySql(String sql, Object... value) {
        List<ProductSize> list = new ArrayList<>();
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, value);
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn ProductSize", e);
        } finally {
            closeResultSet(rs);
        }
    }

    public List<ProductSize> findAllAvailable() {
        String sql = "SELECT id, product_id, size, price, is_available FROM product_sizes "
                + "WHERE is_available = TRUE ORDER BY product_id ASC, price ASC, id ASC";
        return findBySql(sql);
    }

    public List<ProductSize> findAvailableByProductId(int productId) {
        String sql = "SELECT id, product_id, size, price, is_available FROM product_sizes "
                + "WHERE product_id = ? AND is_available = TRUE ORDER BY price ASC, id ASC";
        return findBySql(sql, productId);
    }
}
