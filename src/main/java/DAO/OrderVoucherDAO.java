package DAO;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import entity.OrderVoucher;
import utils.JdbcUtil;

public class OrderVoucherDAO implements CrudDAO<OrderVoucher, Integer> {

    private OrderVoucher mapRow(ResultSet rs) throws SQLException {
        return OrderVoucher.builder()
                .id(rs.getInt("id"))
                .voucherId(rs.getInt("voucher_id"))
                .orderId(rs.getInt("order_id"))
                .discountApplied(rs.getBigDecimal("discount_applied"))
                .appliedAt(rs.getTimestamp("applied_at"))
                .build();
    }

    @Override
    public int create(OrderVoucher e) {
        String sql = "INSERT INTO order_vouchers (voucher_id, order_id, discount_applied, applied_at) "
                + "VALUES (?, ?, ?, NOW())";
        try {
            return JdbcUtil.executeUpdate(sql, e.getVoucherId(), e.getOrderId(), e.getDiscountApplied());
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi lưu OrderVoucher", ex);
        }
    }

    @Override
    public int update(OrderVoucher e) {
        String sql = "UPDATE order_vouchers SET voucher_id = ?, order_id = ?, discount_applied = ? WHERE id = ?";
        try {
            return JdbcUtil.executeUpdate(sql, e.getVoucherId(), e.getOrderId(), e.getDiscountApplied(), e.getId());
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi cập nhật OrderVoucher", ex);
        }
    }

    @Override
    public int delete(Integer id) {
        try {
            return JdbcUtil.executeUpdate("DELETE FROM order_vouchers WHERE id = ?", id);
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi xóa OrderVoucher", ex);
        }
    }

    @Override
    public int count() {
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery("SELECT COUNT(*) FROM order_vouchers");
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi đếm OrderVoucher", ex);
        } finally {
            closeResultSet(rs);
        }
    }

    @Override
    public List<OrderVoucher> findAll() {
        return findBySql("SELECT * FROM order_vouchers ORDER BY id DESC");
    }

    @Override
    public OrderVoucher findById(Integer id) {
        List<OrderVoucher> list = findBySql("SELECT * FROM order_vouchers WHERE id = ?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<OrderVoucher> findBySql(String sql, Object... value) {
        List<OrderVoucher> list = new ArrayList<>();
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, value);
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi truy vấn OrderVoucher", ex);
        } finally {
            closeResultSet(rs);
        }
    }

    public List<OrderVoucher> findByOrderId(int orderId) {
        return findBySql("SELECT * FROM order_vouchers WHERE order_id = ?", orderId);
    }

    private void closeResultSet(ResultSet rs) {
        if (rs == null)
            return;
        Statement stmt = null;
        Connection conn = null;
        try {
            stmt = rs.getStatement();
        } catch (SQLException ignored) {
        }
        try {
            if (stmt != null)
                conn = stmt.getConnection();
        } catch (SQLException ignored) {
        }
        try {
            rs.close();
        } catch (SQLException ignored) {
        }
        try {
            if (stmt != null)
                stmt.close();
        } catch (SQLException ignored) {
        }
        try {
            if (conn != null)
                conn.close();
        } catch (SQLException ignored) {
        }
    }
}