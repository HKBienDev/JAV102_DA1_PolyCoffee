package DAO;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

import entity.User;
import entity.Voucher;
import utils.JdbcUtil;

public class VoucherDAO implements CrudDAO<Voucher, Integer> {

    private Voucher mapRow(ResultSet rs) throws SQLException {
        int limitVal = rs.getInt("usage_limit");
        Integer usageLimit = rs.wasNull() ? null : limitVal;

        return Voucher.builder()
                .id(rs.getInt("id"))
                .code(rs.getString("code"))
                .discountType(rs.getString("discount_type"))
                .discountValue(rs.getBigDecimal("discount_value"))
                .maxDiscountAmount(rs.getBigDecimal("max_discount_amount"))
                .minOrderValue(rs.getBigDecimal("min_order_value"))
                .pointsRequired(rs.getInt("points_required"))
                .usageLimit(usageLimit)
                .usedCount(rs.getInt("used_count"))
                .startDate(rs.getDate("start_date"))
                .expiryDate(rs.getDate("expiry_date"))
                .active(rs.getBoolean("is_active"))
                .build();
    }

    @Override
    public int create(Voucher e) {
        String sql = "INSERT INTO vouchers (code, discount_type, discount_value, max_discount_amount, "
                + "min_order_value, points_required, usage_limit, used_count, start_date, expiry_date, is_active) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            return JdbcUtil.executeUpdate(sql, e.getCode(), e.getDiscountType(), e.getDiscountValue(),
                    e.getMaxDiscountAmount(), e.getMinOrderValue(), e.getPointsRequired(),
                    e.getUsageLimit(), e.getUsedCount(), e.getStartDate(), e.getExpiryDate(), e.isActive());
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi thêm Voucher", ex);
        }
    }

    @Override
    public int update(Voucher e) {
        String sql = "UPDATE vouchers SET code=?, discount_type=?, discount_value=?, max_discount_amount=?, "
                + "min_order_value=?, points_required=?, usage_limit=?, used_count=?, start_date=?, expiry_date=?, is_active=? "
                + "WHERE id=?";
        try {
            return JdbcUtil.executeUpdate(sql, e.getCode(), e.getDiscountType(), e.getDiscountValue(),
                    e.getMaxDiscountAmount(), e.getMinOrderValue(), e.getPointsRequired(),
                    e.getUsageLimit(), e.getUsedCount(), e.getStartDate(), e.getExpiryDate(), e.isActive(), e.getId());
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi cập nhật Voucher", ex);
        }
    }

    @Override
    public int delete(Integer id) {
        try {
            return JdbcUtil.executeUpdate("DELETE FROM vouchers WHERE id = ?", id);
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi xóa Voucher", ex);
        }
    }

    @Override
    public int count() {
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery("SELECT COUNT(*) FROM vouchers");
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi đếm Voucher", ex);
        } finally {
            closeResultSet(rs);
        }
    }

    @Override
    public List<Voucher> findAll() {
        return findBySql("SELECT * FROM vouchers ORDER BY id DESC");
    }

    @Override
    public Voucher findById(Integer id) {
        List<Voucher> list = findBySql("SELECT * FROM vouchers WHERE id = ?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<Voucher> findBySql(String sql, Object... value) {
        List<Voucher> list = new ArrayList<>();
        ResultSet rs = null;
        try {
            rs = JdbcUtil.executeQuery(sql, value);
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi truy vấn Voucher", ex);
        } finally {
            closeResultSet(rs);
        }
    }

    /** Tìm voucher theo mã (không phân biệt hoa/thường) */
    public Voucher findByCode(String code) {
        if (code == null || code.isBlank()) {
            return null;
        }
        List<Voucher> list = findBySql("SELECT * FROM vouchers WHERE UPPER(TRIM(code)) = UPPER(TRIM(?)) LIMIT 1", code);
        return list.isEmpty() ? null : list.get(0);
    }

    /** Lấy danh sách voucher còn hoạt động & còn lượt để gợi ý trên giao diện */
    public List<Voucher> findAllAvailable() {
        String sql = "SELECT * FROM vouchers "
                + "WHERE is_active = TRUE "
                + "AND (start_date IS NULL OR start_date <= CURRENT_DATE) "
                + "AND (expiry_date IS NULL OR expiry_date >= CURRENT_DATE) "
                + "AND (usage_limit IS NULL OR used_count < usage_limit) "
                + "ORDER BY id DESC";
        return findBySql(sql);
    }

    /** Tăng số lượt đã dùng sau khi đặt hàng thành công */
    public int incrementUsedCount(int voucherId) {
        try {
            return JdbcUtil.executeUpdate("UPDATE vouchers SET used_count = used_count + 1 WHERE id = ?", voucherId);
        } catch (SQLException ex) {
            throw new RuntimeException("Lỗi tăng lượt sử dụng Voucher", ex);
        }
    }

    /**
     * Kiểm tra điều kiện áp dụng Voucher.
     * Trả về null nếu hợp lệ, hoặc trả về câu thông báo lỗi nếu không hợp lệ.
     */
    public String validateVoucher(Voucher v, BigDecimal totalAmount, User member) {
        if (v == null) {
            return "Mã voucher không tồn tại.";
        }
        if (!v.isActive()) {
            return "Mã voucher này đã tạm ngưng áp dụng.";
        }
        LocalDate today = LocalDate.now();
        if (v.getStartDate() != null && today.isBefore(v.getStartDate().toLocalDate())) {
            return "Mã voucher chưa đến ngày bắt đầu sử dụng.";
        }
        if (v.getExpiryDate() != null && today.isAfter(v.getExpiryDate().toLocalDate())) {
            return "Mã voucher đã hết hạn sử dụng.";
        }
        if (v.getUsageLimit() != null && v.getUsedCount() >= v.getUsageLimit()) {
            return "Mã voucher đã hết lượt sử dụng.";
        }
        if (v.getMinOrderValue() != null && totalAmount.compareTo(v.getMinOrderValue()) < 0) {
            return "Đơn hàng chưa đạt giá trị tối thiểu (" + v.getMinOrderValue().longValue() + "đ) để dùng mã này.";
        }
        if (v.getPointsRequired() > 0) {
            if (member == null) {
                return "Mã voucher đổi điểm chỉ áp dụng cho Khách hàng thành viên.";
            }
            if (member.getLoyaltyPoints() < v.getPointsRequired()) {
                return "Khách hàng chưa đủ điểm tích lũy (cần " + v.getPointsRequired() + " điểm).";
            }
        }
        return null;
    }

    /** Tính số tiền được giảm (không vượt quá totalAmount) */
    public BigDecimal calculateDiscount(Voucher v, BigDecimal totalAmount) {
        if (v == null || totalAmount == null || totalAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal discount = BigDecimal.ZERO;
        if ("PERCENT".equalsIgnoreCase(v.getDiscountType())) {
            discount = totalAmount
                    .multiply(v.getDiscountValue())
                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.DOWN);
            if (v.getMaxDiscountAmount() != null && v.getMaxDiscountAmount().compareTo(BigDecimal.ZERO) > 0
                    && discount.compareTo(v.getMaxDiscountAmount()) > 0) {
                discount = v.getMaxDiscountAmount();
            }
        } else {
            discount = v.getDiscountValue() != null ? v.getDiscountValue() : BigDecimal.ZERO;
        }
        if (discount.compareTo(totalAmount) > 0) {
            discount = totalAmount;
        }
        return discount.max(BigDecimal.ZERO);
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