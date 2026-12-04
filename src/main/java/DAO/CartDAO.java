package DAO;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Giỏ hàng lưu trong Session.
 * Chứa danh sách CartItem và các thao tác CRUD trên giỏ hàng.
 *
 * Class này dùng chung cho cả khách hàng (session key: "customerCart")
 * và nhân viên POS (session key: "posCart").
 */
public class CartDAO implements Serializable {

    private static final long serialVersionUID = 1L;

    /** Danh sách các dòng trong giỏ hàng */
    private List<CartItemDAO> items = new ArrayList<>();

    // =========================================================
    // THÊM món vào giỏ
    // =========================================================
    /**
     * Thêm 1 CartItem vào giỏ.
     *
     * Logic nhận diện "cùng 1 món":
     * productSizeId + sugarLevel + iceLevel đều phải khớp.
     * Nếu trùng → cộng dồn quantity (không thêm dòng mới).
     * Nếu không trùng → thêm dòng mới vào cuối danh sách.
     *
     * Ví dụ: Thêm "Cà phê - M - đường 50% - đá 100%" lần 2
     * → dòng cũ quantity tăng lên, không xuất hiện dòng thứ 2.
     */
    public void addItem(CartItemDAO newItem) {
        for (CartItemDAO existing : items) {
            if (isSameItem(existing, newItem)) {
                // Trùng → cộng thêm số lượng
                existing.setQuantity(existing.getQuantity() + newItem.getQuantity());
                return;
            }
        }
        // Không trùng → thêm mới
        items.add(newItem);
    }

    // =========================================================
    // CẬP NHẬT số lượng 1 dòng trong giỏ
    // =========================================================
    /**
     * Cập nhật số lượng của 1 dòng (xác định bằng productSizeId + sugarLevel +
     * iceLevel).
     *
     * Nếu newQuantity <= 0 → tự động xóa dòng đó khỏi giỏ.
     */
    public void updateItem(int productSizeId, String sugarLevel, String iceLevel, int newQuantity) {
        if (newQuantity <= 0) {
            // Số lượng = 0 hoặc âm → xóa luôn
            removeItem(productSizeId, sugarLevel, iceLevel);
            return;
        }
        for (CartItemDAO item : items) {
            if (item.getProductSizeId() == productSizeId
                    && safeEquals(item.getSugarLevel(), sugarLevel)
                    && safeEquals(item.getIceLevel(), iceLevel)) {
                item.setQuantity(newQuantity);
                return;
            }
        }
    }

    // =========================================================
    // XÓA 1 dòng khỏi giỏ
    // =========================================================
    /**
     * Xóa đúng 1 dòng khỏi giỏ (xác định bằng productSizeId + sugarLevel +
     * iceLevel).
     */
    public void removeItem(int productSizeId, String sugarLevel, String iceLevel) {
        items.removeIf(item -> item.getProductSizeId() == productSizeId
                && safeEquals(item.getSugarLevel(), sugarLevel)
                && safeEquals(item.getIceLevel(), iceLevel));
    }

    // =========================================================
    // XÓA TOÀN BỘ giỏ hàng
    // =========================================================
    /** Làm rỗng giỏ hàng (gọi sau khi checkout hoặc tạo bill xong). */
    public void clear() {
        items.clear();
    }

    // =========================================================
    // CÁC METHOD TRUY VẤN THÔNG TIN GIỎ HÀNG
    // =========================================================

    /**
     * Lấy danh sách items (không cho sửa trực tiếp từ bên ngoài).
     * Dùng unmodifiableList để bảo vệ, muốn sửa phải qua
     * addItem/updateItem/removeItem.
     */
    public List<CartItemDAO> getItems() {
        return Collections.unmodifiableList(items);
    }

    /** Tổng số ly trong giỏ (cộng tất cả quantity lại). */
    public int getTotalQuantity() {
        int total = 0;
        for (CartItemDAO item : items) {
            total += item.getQuantity();
        }
        return total;
    }

    /**
     * Tổng tiền của giỏ hàng = tổng (unitPrice × quantity) của tất cả dòng.
     * Trả về BigDecimal để tránh sai số khi tính tiền.
     */
    public BigDecimal getTotalAmount() {
        BigDecimal total = BigDecimal.ZERO;
        for (CartItemDAO item : items) {
            total = total.add(item.getSubtotal());
        }
        return total;
    }

    /** Kiểm tra giỏ hàng có rỗng không. */
    public boolean isEmpty() {
        return items.isEmpty();
    }

    // =========================================================
    // HELPER METHODS (private)
    // =========================================================

    /**
     * So sánh 2 CartItem có phải "cùng 1 món" không.
     * Tiêu chí: productSizeId + sugarLevel + iceLevel đều khớp.
     */
    private boolean isSameItem(CartItemDAO a, CartItemDAO b) {
        return a.getProductSizeId() == b.getProductSizeId()
                && safeEquals(a.getSugarLevel(), b.getSugarLevel())
                && safeEquals(a.getIceLevel(), b.getIceLevel());
    }

    /**
     * So sánh 2 String an toàn (tránh NullPointerException).
     * Nếu cả 2 null → true. Nếu 1 bên null → false.
     */
    private boolean safeEquals(String a, String b) {
        if (a == null && b == null)
            return true;
        if (a == null || b == null)
            return false;
        return a.equals(b);
    }
}