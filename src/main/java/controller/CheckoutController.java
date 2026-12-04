package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.util.List;

import DAO.CartDAO;
import DAO.CartItemDAO;
import DAO.OrderDAO;
import DAO.OrderItemDAO;
import DAO.OrderVoucherDAO;
import DAO.UserDAO;
import DAO.VoucherDAO;
import entity.Order;
import entity.OrderItem;
import entity.OrderVoucher;
import entity.User;
import entity.Voucher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.AuthUtil;
import utils.ParamUtil;

/**
 * Controller trang Đặt hàng & Thanh toán phía KHÁCH HÀNG (Website).
 * URL: /checkout
 */
@WebServlet("/checkout")
public class CheckoutController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String CART_KEY = "customerCart";
    private static final String VOUCHER_SESSION_KEY = "checkoutVoucherCode";
    /** Quy đổi điểm: 10.000đ = 1 điểm */
    private static final BigDecimal POINT_RATE = new BigDecimal("10000");

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();
    private final VoucherDAO voucherDAO = new VoucherDAO();
    private final OrderVoucherDAO orderVoucherDAO = new OrderVoucherDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(true);
        moveFlashMessages(req, session);

        // Nếu vừa đặt hàng thành công → hiển thị trang Hoàn tất đơn & mã VietQR (nếu
        // có)
        int successId = ParamUtil.getInt(req, "successId", 0);
        if (successId > 0) {
            Order completedOrder = orderDAO.findById(successId);
            if (completedOrder != null) {
                req.setAttribute("completedOrder", completedOrder);
                req.setAttribute("completedItems", orderItemDAO.findByOrderId(successId));
                if ("BANK_TRANSFER".equals(completedOrder.getPaymentMethod())) {
                    req.setAttribute("vietQrUrl",
                            buildVietQrUrl(completedOrder.getId(), completedOrder.getFinalAmount()));
                }
                req.getRequestDispatcher("/views/checkout.jsp").forward(req, resp);
                return;
            }
        }

        // Lấy giỏ hàng khách từ Session
        CartDAO cart = (CartDAO) session.getAttribute(CART_KEY);
        if (cart == null || cart.isEmpty()) {
            session.setAttribute("flashError", "Giỏ hàng đang trống, vui lòng chọn món trước khi đặt hàng.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // Nếu khách đã đăng nhập → lấy thông tin mới nhất từ DB để có điểm tích lũy
        // chính xác
        User member = refreshCurrentUser(req);

        // Tính tiền, voucher & điểm dự kiến
        BigDecimal totalAmount = cart.getTotalAmount();
        BigDecimal discountAmount = BigDecimal.ZERO;
        Voucher appliedVoucher = null;

        String voucherCode = (String) session.getAttribute(VOUCHER_SESSION_KEY);
        if (voucherCode != null && !voucherCode.isBlank()) {
            Voucher v = voucherDAO.findByCode(voucherCode);
            String err = voucherDAO.validateVoucher(v, totalAmount, member);
            if (err == null) {
                appliedVoucher = v;
                discountAmount = voucherDAO.calculateDiscount(v, totalAmount);
            } else {
                session.removeAttribute(VOUCHER_SESSION_KEY);
                req.setAttribute("error", err);
            }
        }

        BigDecimal finalAmount = totalAmount.subtract(discountAmount).max(BigDecimal.ZERO);
        int earnedPoints = (member != null) ? calculateEarnedPoints(finalAmount) : 0;

        req.setAttribute("cart", cart);
        req.setAttribute("member", member);
        req.setAttribute("totalAmount", totalAmount);
        req.setAttribute("discountAmount", discountAmount);
        req.setAttribute("finalAmount", finalAmount);
        req.setAttribute("appliedVoucher", appliedVoucher);
        req.setAttribute("availableVouchers", voucherDAO.findAllAvailable());
        req.setAttribute("earnedPoints", earnedPoints);

        req.getRequestDispatcher("/views/checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = ParamUtil.getString(req, "action", "");
        switch (action) {
            case "apply-voucher" -> doApplyVoucher(req, resp);
            case "remove-voucher" -> doRemoveVoucher(req, resp);
            case "place-order" -> doPlaceOrder(req, resp);
            default -> resp.sendRedirect(req.getContextPath() + "/checkout");
        }
    }

    private void doApplyVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(true);
        CartDAO cart = (CartDAO) session.getAttribute(CART_KEY);
        if (cart == null || cart.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        String code = ParamUtil.getString(req, "voucherCode", "");
        Voucher v = voucherDAO.findByCode(code);
        User member = refreshCurrentUser(req);

        String err = voucherDAO.validateVoucher(v, cart.getTotalAmount(), member);
        if (err != null) {
            session.setAttribute("flashError", err);
        } else {
            session.setAttribute(VOUCHER_SESSION_KEY, v.getCode());
            session.setAttribute("flashMessage", "Áp dụng mã " + v.getCode() + " thành công!");
        }
        resp.sendRedirect(req.getContextPath() + "/checkout");
    }

    private void doRemoveVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.getSession(true).removeAttribute(VOUCHER_SESSION_KEY);
        resp.sendRedirect(req.getContextPath() + "/checkout");
    }

    private void doPlaceOrder(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(true);
        CartDAO cart = (CartDAO) session.getAttribute(CART_KEY);
        if (cart == null || cart.isEmpty()) {
            session.setAttribute("flashError", "Giỏ hàng trống, không thể đặt hàng.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        User member = refreshCurrentUser(req);
        Integer customerId = (member != null) ? member.getId() : null;

        // Đọc thông tin đặt hàng
        String customerName = ParamUtil.getString(req, "customerName", "");
        String customerPhone = ParamUtil.getString(req, "customerPhone", "");
        String address = ParamUtil.getString(req, "address", "");
        String noteInput = ParamUtil.getString(req, "note", "");
        String paymentMethod = ParamUtil.getString(req, "paymentMethod", "CASH");

        // Nếu là thành viên và form chưa điền tên/SĐT → tự lấy từ tài khoản
        if (member != null) {
            if (customerName.isEmpty() && member.getFullName() != null)
                customerName = member.getFullName();
            if (customerPhone.isEmpty() && member.getPhone() != null)
                customerPhone = member.getPhone();
        }

        if (customerName.isEmpty() || customerPhone.isEmpty() || address.isEmpty()) {
            session.setAttribute("flashError", "Vui lòng nhập đầy đủ Họ tên, Số điện thoại và Địa chỉ giao hàng.");
            resp.sendRedirect(req.getContextPath() + "/checkout");
            return;
        }

        // Chuẩn hóa paymentMethod khớp CHECK constraint DB (COD -> CASH, VietQR ->
        // BANK_TRANSFER)
        if (!"BANK_TRANSFER".equals(paymentMethod)) {
            paymentMethod = "CASH";
        }

        // Tính tiền & kiểm tra lại voucher ở phía Server
        BigDecimal totalAmount = cart.getTotalAmount();
        BigDecimal discountAmount = BigDecimal.ZERO;
        Voucher appliedVoucher = null;

        String voucherCode = (String) session.getAttribute(VOUCHER_SESSION_KEY);
        if (voucherCode != null && !voucherCode.isBlank()) {
            Voucher v = voucherDAO.findByCode(voucherCode);
            if (voucherDAO.validateVoucher(v, totalAmount, member) == null) {
                appliedVoucher = v;
                discountAmount = voucherDAO.calculateDiscount(v, totalAmount);
            }
        }

        BigDecimal finalAmount = totalAmount.subtract(discountAmount).max(BigDecimal.ZERO);

        // Ghép địa chỉ giao hàng vào cột note (vì bảng orders không có cột address
        // riêng)
        String fullNote = "Địa chỉ giao: " + address
                + (noteInput.isEmpty() ? "" : " | Ghi chú: " + noteInput);

        Order order = Order.builder()
                .customerId(customerId)
                .staffId(null)
                .orderType("DELIVERY") // Website khách hàng luôn là giao tận nơi
                .totalAmount(totalAmount)
                .discountAmount(discountAmount)
                .finalAmount(finalAmount)
                .status("PENDING")
                .paymentMethod(paymentMethod)
                .customerName(customerName)
                .customerPhone(customerPhone)
                .note(fullNote)
                .orderDate(new Timestamp(System.currentTimeMillis()))
                .build();

        if (orderDAO.create(order) == 0) {
            session.setAttribute("flashError", "Tạo đơn hàng thất bại, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/checkout");
            return;
        }

        // Lưu chi tiết từng món vào order_items
        for (CartItemDAO item : cart.getItems()) {
            OrderItem oi = OrderItem.builder()
                    .orderId(order.getId())
                    .productSizeId(item.getProductSizeId())
                    .quantity(item.getQuantity())
                    .unitPrice(item.getUnitPrice())
                    .sugarLevel(item.getSugarLevel())
                    .iceLevel(item.getIceLevel())
                    .subtotal(item.getSubtotal())
                    .build();
            orderItemDAO.create(oi);
        }

        // Lưu lịch sử Voucher & tăng used_count
        if (appliedVoucher != null) {
            orderVoucherDAO.create(OrderVoucher.builder()
                    .voucherId(appliedVoucher.getId())
                    .orderId(order.getId())
                    .discountApplied(discountAmount)
                    .build());
            voucherDAO.incrementUsedCount(appliedVoucher.getId());

            // Nếu voucher yêu cầu đổi điểm → trừ điểm khách
            if (member != null && appliedVoucher.getPointsRequired() > 0) {
                userDAO.addLoyaltyPoints(member.getId(), -appliedVoucher.getPointsRequired());
            }
        }

        // Cộng điểm tích lũy cho khách hàng thành viên
        int earnedPoints = 0;
        if (member != null) {
            earnedPoints = calculateEarnedPoints(finalAmount);
            if (earnedPoints > 0) {
                userDAO.addLoyaltyPoints(member.getId(), earnedPoints);
            }
            // Cập nhật lại thông tin user mới nhất vào Session
            User updated = userDAO.findById(member.getId());
            if (updated != null) {
                AuthUtil.setUser(req, updated);
            }
        }

        // Dọn dẹp giỏ hàng & voucher session
        cart.clear();
        session.removeAttribute(VOUCHER_SESSION_KEY);
        session.setAttribute("flashMessage",
                "Đặt hàng thành công! Mã đơn #" + order.getId()
                        + (earnedPoints > 0 ? " (Bạn được cộng +" + earnedPoints + " điểm tích lũy)" : ""));
        resp.sendRedirect(req.getContextPath() + "/checkout?successId=" + order.getId());
    }

    private User refreshCurrentUser(HttpServletRequest req) {
        User sessionUser = AuthUtil.getUser(req);
        if (sessionUser == null)
            return null;
        User fresh = userDAO.findById(sessionUser.getId());
        return fresh != null ? fresh : sessionUser;
    }

    private int calculateEarnedPoints(BigDecimal amount) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0)
            return 0;
        return amount.divide(POINT_RATE, 0, RoundingMode.DOWN).intValue();
    }

    private String buildVietQrUrl(int orderId, BigDecimal amount) {
        String info = URLEncoder.encode("POLYCOFFEE DON " + orderId, StandardCharsets.UTF_8);
        String accName = URLEncoder.encode("POLY COFFEE", StandardCharsets.UTF_8);
        return "https://img.vietqr.io/image/MB-0987654321-compact2.png?amount="
                + amount.longValue() + "&addInfo=" + info + "&accountName=" + accName;
    }

    private void moveFlashMessages(HttpServletRequest req, HttpSession session) {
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
}