package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import DAO.CartDAO;
import DAO.CartItemDAO;
import DAO.OrderDAO;
import DAO.OrderItemDAO;
import DAO.UserDAO;
// Thêm vào phần import:
import DAO.ProductDAO;
import DAO.ProductSizeDAO;
import entity.Order;
import entity.OrderItem;
import entity.Product;
import entity.ProductSize;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.AuthUtil;
import utils.ParamUtil;

/**
 * Controller xử lý giỏ hàng của KHÁCH HÀNG mua trên web.
 *
 * URL: /cart
 * Session key: "customerCart" (object Cart)
 *
 * AuthFilter KHÔNG chặn /cart → khách chưa đăng nhập vẫn thêm được vào giỏ.
 * Chỉ khi checkout mới kiểm tra đăng nhập.
 */
@WebServlet("/cart")
public class CartController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** Session key lưu giỏ hàng khách hàng */
    public static final String CART_KEY = "customerCart";
    private static final String USER_CARTS_KEY = "userCartsMap";

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();
    private final ProductSizeDAO productSizeDAO = new ProductSizeDAO();
    private final ProductDAO productDAO = new ProductDAO();
    private final UserDAO userDAO = new UserDAO();

    // =========================================================
    // GET /cart → Hiển thị trang giỏ hàng
    // =========================================================
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Lấy flash message từ session (nếu có) rồi đưa vào request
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

        // Lấy giỏ hàng (nếu chưa có thì tạo mới rỗng)
        CartDAO cart = getOrCreateCart(req);
        req.setAttribute("cart", cart);

        // Forward đến trang JSP (trang này sẽ làm sau)
        req.getRequestDispatcher("/views/cart.jsp").forward(req, resp);
    }

    // =========================================================
    // POST /cart → Xử lý các action: add, update, delete, clear, checkout
    // =========================================================
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Lấy action từ form (hidden input name="action")
        String action = ParamUtil.getString(req, "action", "");

        switch (action) {
            case "add" -> doAdd(req, resp);
            case "update" -> doUpdate(req, resp);
            case "delete" -> handleDelete(req, resp);
            case "clear" -> doClear(req, resp);
            case "checkout" -> doCheckout(req, resp);
            default -> resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }

    // =========================================================
    // ADD: Thêm 1 sản phẩm vào giỏ
    // =========================================================
    /**
     * Form cần gửi lên các field sau:
     * productId (int) — ID bảng products
     * productSizeId (int) — ID bảng product_sizes
     * productName (String) — Tên sản phẩm (để hiển thị)
     * imageUrl (String) — Đường dẫn ảnh (để hiển thị)
     * size (String) — "M" hoặc "L"
     * unitPrice (double) — Đơn giá
     * quantity (int) — Số lượng (mặc định 1)
     * sugarLevel (String) — "100%", "70%", "50%", "0%"
     * iceLevel (String) — "100%", "70%", "50%", "0%"
     */

    private void doAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        boolean isAjax = "XMLHttpRequest".equals(req.getHeader("X-Requested-With"));
        int productSizeId = ParamUtil.getInt(req, "productSizeId", 0);
        int quantity = ParamUtil.getInt(req, "quantity", 1);
        String sugarLevel = ParamUtil.getString(req, "sugarLevel", "100%");
        String iceLevel = ParamUtil.getString(req, "iceLevel", "100%");

        if (productSizeId <= 0 || quantity <= 0) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write("{\"error\":\"Dữ liệu không hợp lệ.\"}");
                return;
            }
            req.getSession(true).setAttribute("flashError", "Dữ liệu không hợp lệ.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        ProductSize ps = productSizeDAO.findById(productSizeId);
        Product product = (ps != null) ? productDAO.findById(ps.getProductId())
                : null;
        if (ps == null || !ps.isAvailable() || product == null || !product.isAvailable()) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write("{\"error\":\"Sản phẩm không tồn tại hoặc đã ngừng bán.\"}");
                return;
            }
            req.getSession(true).setAttribute("flashError", "Sản phẩm không tồn tại hoặc đã ngừng bán.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        CartItemDAO newItem = new CartItemDAO(
                ps.getId(), quantity, ps.getPrice(),
                sugarLevel, iceLevel,
                product.getId(), product.getName(), product.getImageUrl(), ps.getSize());

        CartDAO cart = getOrCreateCart(req);
        cart.addItem(newItem);

        if (isAjax) {
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write("{\"totalQuantity\":" + cart.getTotalQuantity() + "}");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    // =========================================================
    // UPDATE: Cập nhật số lượng 1 dòng trong giỏ
    // =========================================================
    /**
     * Form cần gửi:
     * productSizeId (int) — dòng nào cần sửa
     * sugarLevel (String) — để xác định đúng dòng
     * iceLevel (String) — để xác định đúng dòng
     * quantity (int) — số lượng mới (nếu <= 0 sẽ tự động xóa dòng)
     */
    private void doUpdate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int productSizeId = ParamUtil.getInt(req, "productSizeId", 0);
        String sugarLevel = ParamUtil.getString(req, "sugarLevel", "");
        String iceLevel = ParamUtil.getString(req, "iceLevel", "");
        int quantity = ParamUtil.getInt(req, "quantity", 0);

        CartDAO cart = getOrCreateCart(req);
        cart.updateItem(productSizeId, sugarLevel, iceLevel, quantity);

        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    // =========================================================
    // DELETE: Xóa 1 dòng khỏi giỏ
    // =========================================================
    /**
     * Form cần gửi:
     * productSizeId, sugarLevel, iceLevel — để xác định đúng dòng cần xóa
     */
    private void handleDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int productSizeId = ParamUtil.getInt(req, "productSizeId", 0);
        String sugarLevel = ParamUtil.getString(req, "sugarLevel", "");
        String iceLevel = ParamUtil.getString(req, "iceLevel", "");

        CartDAO cart = getOrCreateCart(req);
        cart.removeItem(productSizeId, sugarLevel, iceLevel);

        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    // =========================================================
    // CLEAR: Xóa toàn bộ giỏ hàng
    // =========================================================
    private void doClear(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        CartDAO cart = getOrCreateCart(req);
        cart.clear();
        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    // =========================================================
    // CHECKOUT: Đặt hàng — tạo Order + OrderItem vào DB
    // =========================================================
    /**
     * Luồng checkout:
     * 1. Kiểm tra giỏ hàng có rỗng không
     * 2. Lấy user đăng nhập (nếu có) → lấy customerId
     * 3. Tạo entity Order → lưu vào DB (OrderDAO.create)
     * 4. Duyệt từng CartItem → tạo entity OrderItem → lưu vào DB
     * (OrderItemDAO.create)
     * 5. Xóa giỏ hàng
     * 6. Redirect về trang xác nhận
     *
     * Form có thể gửi thêm: customerName, customerPhone, note, paymentMethod
     */
    private void doCheckout(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        CartDAO cart = getOrCreateCart(req);

        // Kiểm tra giỏ rỗng
        if (cart.isEmpty()) {
            req.getSession(true).setAttribute("flashError", "Giỏ hàng đang trống, vui lòng thêm sản phẩm.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // Lấy thông tin user đang đăng nhập (khách có thể chưa đăng nhập)
        User currentUser = AuthUtil.getUser(req);
        Integer customerId = (currentUser != null) ? currentUser.getId() : null;

        // Đọc thêm thông tin từ form checkout
        String customerName = ParamUtil.getString(req, "customerName", "").trim();
        String customerPhone = ParamUtil.getString(req, "customerPhone", "").trim();
        String customerAddress = ParamUtil.getString(req, "customerAddress", "").trim();
        String note = ParamUtil.getString(req, "note", "").trim();
        String paymentMethod = ParamUtil.getString(req, "paymentMethod", "CASH");

        if (!"BANK_TRANSFER".equals(paymentMethod)) {
            paymentMethod = "CASH";
        }

        if (customerName.isBlank() || customerPhone.isBlank() || customerAddress.isBlank()) {
            req.getSession(true).setAttribute("flashError", "Vui lòng nhập đầy đủ họ tên, số điện thoại và địa chỉ.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // Lưu địa chỉ vào tài khoản để lần sau tự động điền
        if (currentUser != null && !customerAddress.equals(currentUser.getAddress())) {
            userDAO.updateAddress(currentUser.getId(), customerAddress);
            currentUser.setAddress(customerAddress);
        }

        String fullNote = "Địa chỉ: " + customerAddress + (note.isBlank() ? "" : " | Ghi chú: " + note);

        // Tính tổng tiền
        BigDecimal totalAmount = cart.getTotalAmount();
        BigDecimal discountAmount = BigDecimal.ZERO; // Chưa có voucher → discount = 0
        BigDecimal finalAmount = totalAmount.subtract(discountAmount);

        // Tạo entity Order
        Order order = Order.builder()
                .customerId(customerId)
                .staffId(null) // Khách đặt online → không có nhân viên
                .shiftId(null)
                .pagerId(null)
                .orderType("DELIVERY") // Đặt qua web
                .totalAmount(totalAmount)
                .discountAmount(discountAmount)
                .finalAmount(finalAmount)
                .status("PENDING") // Mới đặt → trạng thái chờ xử lý
                .paymentMethod(paymentMethod)
                .customerName(customerName)
                .customerPhone(customerPhone)
                .note(fullNote)
                .orderDate(new Timestamp(System.currentTimeMillis()))
                .build();
        // Lưu Order vào DB → orderDAO.create sẽ set lại order.id sau khi INSERT
        // RETURNING id
        int result = orderDAO.create(order);
        if (result == 0) {
            req.getSession(true).setAttribute("flashError", "Đặt hàng thất bại, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // Lưu từng OrderItem vào DB
        try {
            for (CartItemDAO item : cart.getItems()) {
                OrderItem orderItem = OrderItem.builder()
                        .orderId(order.getId())
                        .productSizeId(item.getProductSizeId())
                        .quantity(item.getQuantity())
                        .unitPrice(item.getUnitPrice())
                        .sugarLevel(item.getSugarLevel())
                        .iceLevel(item.getIceLevel())
                        .subtotal(item.getSubtotal())
                        .build();
                if (orderItemDAO.create(orderItem) == 0) {
                    throw new RuntimeException("Không thể lưu chi tiết đơn hàng");
                }
            }
        } catch (RuntimeException ex) {
            orderDAO.delete(order.getId());
            req.getSession(true).setAttribute("flashError", "Đặt hàng thất bại, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // Xóa giỏ hàng sau khi đặt hàng thành công
        cart.clear();

        // Thông báo thành công và redirect
        req.getSession(true).setAttribute("flashMessage",
                "Đặt hàng thành công! Mã đơn hàng: #" + order.getId());
        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    // =========================================================
    // HELPER: Lấy giỏ hàng từ Session, tạo mới nếu chưa có
    // =========================================================
    /**
     * Nếu Session chưa có "customerCart" → tạo Cart mới rồi lưu vào Session.
     * Session được tạo bằng getSession(true) để luôn tồn tại
     * (kể cả khách chưa đăng nhập).
     */
    private CartDAO getOrCreateCart(HttpServletRequest req) {
        HttpSession session = req.getSession(true);
        CartDAO cart = (CartDAO) session.getAttribute(CART_KEY);
        User currentUser = AuthUtil.getUser(req);

        if (cart == null) {
            if (currentUser != null) {
                Map<Integer, CartDAO> userCarts = getUserCartsMap(req);
                cart = userCarts.computeIfAbsent(currentUser.getId(), id -> new CartDAO());
            } else {
                cart = new CartDAO();
            }
            session.setAttribute(CART_KEY, cart);
        } else if (currentUser != null) {
            getUserCartsMap(req).put(currentUser.getId(), cart);
        }
        return cart;
    }

    /**
     * Gọi từ LoginServlet sau khi đăng nhập thành công:
     * Thay giỏ hàng tạm (chưa đăng nhập) bằng giỏ hàng riêng của tài khoản userId.
     */
    public static void syncCartOnLogin(HttpServletRequest req, int userId) {
        HttpSession session = req.getSession(true);
        CartDAO guestCart = (CartDAO) session.getAttribute(CART_KEY);
        Map<Integer, CartDAO> userCarts = getUserCartsMap(req);
        CartDAO accountCart = userCarts.computeIfAbsent(userId, id -> new CartDAO());

        if (guestCart != null && guestCart != accountCart && !guestCart.isEmpty()) {
            for (CartItemDAO item : guestCart.getItems()) {
                accountCart.addItem(item);
            }
        }
        session.setAttribute(CART_KEY, accountCart);
    }

    @SuppressWarnings("unchecked")
    private static Map<Integer, CartDAO> getUserCartsMap(HttpServletRequest req) {
        jakarta.servlet.ServletContext ctx = req.getServletContext();
        Map<Integer, CartDAO> map = (Map<Integer, CartDAO>) ctx.getAttribute(USER_CARTS_KEY);
        if (map == null) {
            map = new ConcurrentHashMap<>();
            ctx.setAttribute(USER_CARTS_KEY, map);
        }
        return map;
    }
}