package DAO;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * Đại diện cho 1 dòng trong giỏ hàng (lưu trong Session, không phải DB).
 * Implements Serializable vì object này được lưu trong HttpSession.
 *
 * Khác với OrderItem (entity DB), CartItem chứa thêm thông tin hiển thị
 * như tên sản phẩm, URL ảnh để hiện ra giao diện mà không cần query DB lại.
 */
public class CartItemDAO implements Serializable {

    // serialVersionUID bắt buộc khi implements Serializable
    private static final long serialVersionUID = 1L;

    // --- Thông tin để lưu DB khi checkout ---
    /** ID của bản ghi product_sizes (ví dụ: productSizeId=5 tương ứng "Cà phê sữa - Size M") */
    private int productSizeId;

    /** Số lượng ly */
    private int quantity;

    /** Đơn giá tại thời điểm thêm vào giỏ (tránh giá thay đổi sau) */
    private BigDecimal unitPrice;

    /** Mức đường: "100%", "70%", "50%", "0%" (khớp với giá trị DB) */
    private String sugarLevel;

    /** Mức đá: "100%", "70%", "50%", "0%" (khớp với giá trị DB) */
    private String iceLevel;

    // --- Thông tin để hiển thị ra giao diện (không lưu DB) ---
    /** ID sản phẩm gốc (bảng products) — dùng để nhóm hoặc query thêm nếu cần */
    private int productId;

    /** Tên sản phẩm, ví dụ: "Cà phê sữa" */
    private String productName;

    /** URL ảnh sản phẩm, ví dụ: "/uploads/products/cafesuada.jpg" */
    private String imageUrl;

    /** Tên size: "M" hoặc "L" — dùng để hiển thị */
    private String size;

    // =========================================================
    // Constructor không tham số (bắt buộc cho Serializable)
    // =========================================================
    public CartItemDAO() {
    }

    // =========================================================
    // Constructor đầy đủ — dùng khi tạo CartItem từ form
    // =========================================================
    public CartItemDAO(int productSizeId, int quantity, BigDecimal unitPrice,
                    String sugarLevel, String iceLevel,
                    int productId, String productName, String imageUrl, String size) {
        this.productSizeId = productSizeId;
        this.quantity      = quantity;
        this.unitPrice     = unitPrice;
        this.sugarLevel    = sugarLevel;
        this.iceLevel      = iceLevel;
        this.productId     = productId;
        this.productName   = productName;
        this.imageUrl      = imageUrl;
        this.size          = size;
    }

    // =========================================================
    // Business method: tính thành tiền 1 dòng
    // =========================================================
    /**
     * Tính thành tiền = đơn giá × số lượng.
     * Ví dụ: 35.000 × 2 = 70.000
     */
    public BigDecimal getSubtotal() {
        if (unitPrice == null) return BigDecimal.ZERO;
        return unitPrice.multiply(BigDecimal.valueOf(quantity));
    }

    // =========================================================
    // Getters & Setters (viết tay vì không dùng Lombok ở đây)
    // =========================================================
    public int getProductSizeId()               { return productSizeId; }
    public void setProductSizeId(int v)         { this.productSizeId = v; }

    public int getQuantity()                    { return quantity; }
    public void setQuantity(int v)              { this.quantity = v; }

    public BigDecimal getUnitPrice()            { return unitPrice; }
    public void setUnitPrice(BigDecimal v)      { this.unitPrice = v; }

    public String getSugarLevel()               { return sugarLevel; }
    public void setSugarLevel(String v)         { this.sugarLevel = v; }

    public String getIceLevel()                 { return iceLevel; }
    public void setIceLevel(String v)           { this.iceLevel = v; }

    public int getProductId()                   { return productId; }
    public void setProductId(int v)             { this.productId = v; }

    public String getProductName()              { return productName; }
    public void setProductName(String v)        { this.productName = v; }

    public String getImageUrl()                 { return imageUrl; }
    public void setImageUrl(String v)           { this.imageUrl = v; }

    public String getSize()                     { return size; }
    public void setSize(String v)               { this.size = v; }
}