package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.List;

import DAO.CartDAO;
import DAO.CartItemDAO;
import DAO.CategoryDAO;
import DAO.OrderDAO;
import DAO.OrderItemDAO;
import DAO.ProductDAO;
import entity.Category;
import entity.Order;
import entity.OrderItem;
import entity.Product;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.AuthUtil;
import utils.ParamUtil;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import DAO.ProductSizeDAO;
import entity.ProductSize;

/**
 * Controller màn hình POS dành cho NHÂN VIÊN tạo bill tại quầy.
 *
 * URL: /pos
 * Session key: "posCart" (object Cart — riêng biệt với giỏ hàng khách)
 *
 * AuthFilter tự động bảo vệ /pos/* → chỉ STAFF hoặc ADMIN mới vào được.
 * LoginServlet redirect STAFF đến /pos sau khi đăng nhập.
 */
@WebServlet("/pos")
public class PosController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** Session key lưu giỏ hàng của nhân viên POS */
    private static final String POS_CART_KEY = "posCart";

    private final ProductDAO   productDAO   = new ProductDAO();
    private final CategoryDAO  categoryDAO  = new CategoryDAO();
    private final OrderDAO     orderDAO     = new OrderDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();
    private final ProductSizeDAO productSizeDAO = new ProductSizeDAO();
    
    // =========================================================
    // GET /pos → Hiển thị màn hình POS
    // =========================================================
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Lấy flash message
        HttpSession session = req.getSession(false);
        if (session != null) {
            Object msg = session.getAttribute("flashMessage");
            Object err = session.getAttribute("flashError");
            if (msg != null) {
                req.setAttribute("message", msg);
                session.removeAttribute("flashMessage");
            }
            if (err != null) {
                req.setAttribute("error", err);
                session.removeAttribute("flashError");
            }
        }

        // Lọc sản phẩm theo danh mục (nếu có param categoryId trên URL)
        int categoryId = ParamUtil.getInt(req, "categoryId", 0);

        // Lấy danh sách sản phẩm đang bán
        List<Product> products;
        if (categoryId > 0) {
            // Lọc theo danh mục cụ thể
            products = productDAO.findAvailableByCategoryId(categoryId);
        } else {
            // Lấy tất cả sản phẩm đang bán
            products = productDAO.findAllAvailable();
        }

        // Lấy danh sách tất cả danh mục (để hiển thị menu lọc bên trái)
        List<Category> categories = categoryDAO.findAll();

        // Lấy giỏ hàng POS từ session
        CartDAO posCart = getOrCreatePosCart(req);

        // Đưa dữ liệu vào request để JSP dùng
        req.setAttribute("products",        products);
        req.setAttribute("categories",      categories);
        req.setAttribute("posCart",         posCart);
        req.setAttribute("selectedCategory", categoryId);
        
        // Lấy size & giá từng sản phẩm để hiển thị nút bấm trên màn hình POS
        Map<Integer, List<ProductSize>> productSizesMap = new HashMap<>();
        for (ProductSize ps : productSizeDAO.findAllAvailable()) {
            productSizesMap.computeIfAbsent(ps.getProductId(), k -> new ArrayList<>()).add(ps);
        }
        req.setAttribute("productSizesMap", productSizesMap);
        req.setAttribute("staff", AuthUtil.getUser(req));

        // Forward đến trang JSP (sẽ làm giao diện sau)
        req.getRequestDispatcher("/views/pos.jsp").forward(req, resp);
    }

    // =========================================================
    // POST /pos → Xử lý các action: add, update, delete, clear, create-bill
    // =========================================================
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = ParamUtil.getString(req, "action", "");

        switch (action) {
            case "add"         -> doPosAdd(req, resp);
            case "update"      -> doPosUpdate(req, resp);
            case "delete"      -> doPosDelete(req, resp);
            case "clear"       -> doPosClear(req, resp);
            case "create-bill" -> doCreateBill(req, resp);
            default            -> resp.sendRedirect(req.getContextPath() + "/pos");
        }
    }

    // =========================================================
    // ADD: Thêm 1 sản phẩm vào đơn POS
    // =========================================================
    /**
     * Nhân viên click vào sản phẩm trên màn hình POS → gửi form thêm vào bill.
     *
     * Form cần gửi: productId, productSizeId, productName, imageUrl,
     *               size, unitPrice, quantity, sugarLevel, iceLevel
     */
    private void doPosAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int    productId     = ParamUtil.getInt(req, "productId", 0);
        int    productSizeId = ParamUtil.getInt(req, "productSizeId", 0);
        String productName   = ParamUtil.getString(req, "productName", "");
        String imageUrl      = ParamUtil.getString(req, "imageUrl", "");
        String size          = ParamUtil.getString(req, "size", "M");
        double unitPriceRaw  = ParamUtil.getDouble(req, "unitPrice", 0.0);
        int    quantity      = ParamUtil.getInt(req, "quantity", 1);
        String sugarLevel    = ParamUtil.getString(req, "sugarLevel", "100%");
        String iceLevel      = ParamUtil.getString(req, "iceLevel", "100%");

        if (productSizeId <= 0 || quantity <= 0) {
            req.getSession(true).setAttribute("flashError", "Dữ liệu không hợp lệ.");
            resp.sendRedirect(req.getContextPath() + "/pos");
            return;
        }

        BigDecimal unitPrice = BigDecimal.valueOf(unitPriceRaw);

        CartItemDAO newItem = new CartItemDAO(
            productSizeId, quantity, unitPrice,
            sugarLevel, iceLevel,
            productId, productName, imageUrl, size
        );

        CartDAO posCart = getOrCreatePosCart(req);
        posCart.addItem(newItem);

        resp.sendRedirect(req.getContextPath() + "/pos");
    }

    // =========================================================
    // UPDATE: Cập nhật số lượng 1 dòng trong bill POS
    // =========================================================
    private void doPosUpdate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int    productSizeId = ParamUtil.getInt(req, "productSizeId", 0);
        String sugarLevel    = ParamUtil.getString(req, "sugarLevel", "");
        String iceLevel      = ParamUtil.getString(req, "iceLevel", "");
        int    quantity      = ParamUtil.getInt(req, "quantity", 0);

        CartDAO posCart = getOrCreatePosCart(req);
        posCart.updateItem(productSizeId, sugarLevel, iceLevel, quantity);

        resp.sendRedirect(req.getContextPath() + "/pos");
    }

    // =========================================================
    // DELETE: Xóa 1 dòng khỏi bill POS
    // =========================================================
    private void doPosDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int    productSizeId = ParamUtil.getInt(req, "productSizeId", 0);
        String sugarLevel    = ParamUtil.getString(req, "sugarLevel", "");
        String iceLevel      = ParamUtil.getString(req, "iceLevel", "");

        CartDAO posCart = getOrCreatePosCart(req);
        posCart.removeItem(productSizeId, sugarLevel, iceLevel);

        resp.sendRedirect(req.getContextPath() + "/pos");
    }

    // =========================================================
    // CLEAR: Hủy bill — xóa toàn bộ đơn POS
    // =========================================================
    private void doPosClear(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        CartDAO posCart = getOrCreatePosCart(req);
        posCart.clear();
        resp.sendRedirect(req.getContextPath() + "/pos");
    }

    // =========================================================
    // CREATE-BILL: Nhân viên xác nhận tạo bill → lưu Order vào DB
    // =========================================================
    /**
     * Luồng tạo bill:
     *   1. Kiểm tra posCart không rỗng
     *   2. Lấy staffId từ user đăng nhập trong session
     *   3. Đọc thông tin khách hàng từ form (customerName, customerPhone, paymentMethod, note)
     *   4. Tạo Order với orderType="POS", status="COMPLETED"
     *   5. Lưu Order vào DB → lấy orderId mới
     *   6. Duyệt posCart → tạo từng OrderItem → lưu vào DB
     *   7. Xóa posCart
     *   8. Redirect về /pos với thông báo thành công
     *
     * Form cần gửi: paymentMethod, customerName, customerPhone, note
     */
    private void doCreateBill(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        CartDAO posCart = getOrCreatePosCart(req);

        // Kiểm tra bill rỗng
        if (posCart.isEmpty()) {
            req.getSession(true).setAttribute("flashError", "Bill đang trống, vui lòng thêm sản phẩm.");
            resp.sendRedirect(req.getContextPath() + "/pos");
            return;
        }

        // Lấy nhân viên đang đăng nhập
        User staff   = AuthUtil.getUser(req);
        int  staffId = (staff != null) ? staff.getId() : 0;

        // Đọc thông tin bill từ form
        String paymentMethod = ParamUtil.getString(req, "paymentMethod", "CASH");
        String customerName  = ParamUtil.getString(req, "customerName", "");
        String customerPhone = ParamUtil.getString(req, "customerPhone", "");
        String note          = ParamUtil.getString(req, "note", "");

        // Tính tổng tiền
        BigDecimal totalAmount    = posCart.getTotalAmount();
        BigDecimal discountAmount = BigDecimal.ZERO;        // Nhân viên có thể thêm discount sau
        BigDecimal finalAmount    = totalAmount.subtract(discountAmount);

        // Tạo entity Order
        Order order = Order.builder()
                .customerId(null)                // Khách tại quầy thường không có tài khoản
                .staffId(staffId)                // ID nhân viên tạo bill
                .shiftId(null)                   // Có thể thêm shift sau nếu cần
                .pagerId(null)
                .orderType("POS")                // Đặt tại quầy
                .totalAmount(totalAmount)
                .discountAmount(discountAmount)
                .finalAmount(finalAmount)
                .status("COMPLETED")             // Bill tại quầy → hoàn thành ngay
                .paymentMethod(paymentMethod)
                .customerName(customerName)
                .customerPhone(customerPhone)
                .note(note)
                .orderDate(new Timestamp(System.currentTimeMillis()))
                .build();

        // Lưu Order → DB sẽ set lại order.id qua RETURNING id
        int result = orderDAO.create(order);
        if (result == 0) {
            req.getSession(true).setAttribute("flashError", "Tạo bill thất bại, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/pos");
            return;
        }

        // Lưu từng OrderItem vào DB
        for (CartItemDAO item : posCart.getItems()) {
            OrderItem orderItem = OrderItem.builder()
                    .orderId(order.getId())
                    .productSizeId(item.getProductSizeId())
                    .quantity(item.getQuantity())
                    .unitPrice(item.getUnitPrice())
                    .sugarLevel(item.getSugarLevel())
                    .iceLevel(item.getIceLevel())
                    .subtotal(item.getSubtotal())
                    .build();
            orderItemDAO.create(orderItem);
        }

        // Xóa bill sau khi tạo xong
        posCart.clear();

        // Thông báo thành công
        req.getSession(true).setAttribute("flashMessage",
                "Tạo bill thành công! Mã đơn: #" + order.getId());
        resp.sendRedirect(req.getContextPath() + "/pos");
    }

    // =========================================================
    // HELPER: Lấy posCart từ Session, tạo mới nếu chưa có
    // =========================================================
    private CartDAO getOrCreatePosCart(HttpServletRequest req) {
        HttpSession session = req.getSession(true);
        CartDAO posCart = (CartDAO) session.getAttribute(POS_CART_KEY);
        if (posCart == null) {
            posCart = new CartDAO();
            session.setAttribute(POS_CART_KEY, posCart);
        }
        return posCart;
    }
}