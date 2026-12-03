package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;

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
 * Controller trang Đặt hàng & Thanh toán phía NHÂN VIÊN POS.
 * URL: /pos/checkout (đã được AuthFilter bảo vệ chỉ cho STAFF/ADMIN)
 */
@WebServlet("/pos/checkout")
public class PosCheckoutController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String POS_CART_KEY = "posCart";
    private static final String POS_MEMBER_ID_KEY = "posMemberId";
    private static final String POS_VOUCHER_KEY = "posVoucherCode";
    private static final BigDecimal POINT_RATE = new BigDecimal("10000");

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();
    private final UserDAO userDAO = new UserDAO();
    private final VoucherDAO voucherDAO = new VoucherDAO();
    private final OrderVoucherDAO orderVoucherDAO = new OrderVoucherDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(true);
        moveFlashMessages(req, session);

        // Nếu vừa tạo bill thành công → hiện hóa đơn & mã VietQR (nếu chọn chuyển khoản)
        int successId = ParamUtil.getInt(req, "successId", 0);
        if (successId > 0) {
            Order completedOrder = orderDAO.findById(successId);
            if (completedOrder != null) {
                req.setAttribute("completedOrder", completedOrder);
                req.setAttribute("completedItems", orderItemDAO.findByOrderId(successId));
                if ("BANK_TRANSFER".equals(completedOrder.getPaymentMethod())) {
                    req.setAttribute("vietQrUrl", buildVietQrUrl(completedOrder.getId(), completedOrder.getFinalAmount()));
                }
                req.getRequestDispatcher("/views/pos-checkout.jsp").forward(req, resp);
                return;
            }
        }

        // Lấy giỏ hàng POS từ session
        CartDAO posCart = (CartDAO) session.getAttribute(POS_CART_KEY);
        if (posCart == null || posCart.isEmpty()) {
            session.setAttribute("flashError", "Giỏ hàng POS đang trống, vui lòng chọn món trước.");
            resp.sendRedirect(req.getContextPath() + "/pos");
            return;
        }

        // Lấy thông tin nhân viên đang đăng nhập
        User staff = AuthUtil.getUser(req);

        // Kiểm tra khách hàng thành viên đã chọn (nếu có)
        Integer memberId = (Integer) session.getAttribute(POS_MEMBER_ID_KEY);
        User posMember = (memberId != null) ? userDAO.findById(memberId) : null;
        if (memberId != null && posMember == null) {
            session.removeAttribute(POS_MEMBER_ID_KEY);
        }

        // Tính tiền & Voucher
        BigDecimal totalAmount = posCart.getTotalAmount();
        BigDecimal discountAmount = BigDecimal.ZERO;
        Voucher appliedVoucher = null;

        String voucherCode = (String) session.getAttribute(POS_VOUCHER_KEY);
        if (voucherCode != null && !voucherCode.isBlank()) {
            Voucher v = voucherDAO.findByCode(voucherCode);
            String err = voucherDAO.validateVoucher(v, totalAmount, posMember);
            if (err == null) {
                appliedVoucher = v;
                discountAmount = voucherDAO.calculateDiscount(v, totalAmount);
            } else {
                session.removeAttribute(POS_VOUCHER_KEY);
                req.setAttribute("error", err);
            }
        }

        BigDecimal finalAmount = totalAmount.subtract(discountAmount).max(BigDecimal.ZERO);
        int earnedPoints = (posMember != null) ? calculateEarnedPoints(finalAmount) : 0;

        req.setAttribute("posCart", posCart);
        req.setAttribute("staff", staff);
        req.setAttribute("posMember", posMember);
        req.setAttribute("totalAmount", totalAmount);
        req.setAttribute("discountAmount", discountAmount);
        req.setAttribute("finalAmount", finalAmount);
        req.setAttribute("appliedVoucher", appliedVoucher);
        req.setAttribute("availableVouchers", voucherDAO.findAllAvailable());
        req.setAttribute("earnedPoints", earnedPoints);
        req.setAttribute("previewQrUrl", buildVietQrUrl(0, finalAmount));

        req.getRequestDispatcher("/views/pos-checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = ParamUtil.getString(req, "action", "");
        switch (action) {
            case "select-guest"   -> doSelectGuest(req, resp);
            case "find-member"    -> doFindMember(req, resp);
            case "apply-voucher"  -> doApplyVoucher(req, resp);
            case "remove-voucher" -> doRemoveVoucher(req, resp);
            case "confirm-order"  -> doConfirmOrder(req, resp);
            default               -> resp.sendRedirect(req.getContextPath() + "/pos/checkout");
        }
    }

    /** Chuyển khách hàng về chế độ Guest (vãng lai) */
    private void doSelectGuest(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.getSession(true).removeAttribute(POS_MEMBER_ID_KEY);
        resp.sendRedirect(req.getContextPath() + "/pos/checkout");
    }

    /** Nhân viên nhập SĐT tìm khách hàng thành viên để tích điểm */
    private void doFindMember(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(true);
        String phone = ParamUtil.getString(req, "memberPhone", "");
        if (phone.isEmpty()) {
            session.setAttribute("flashError", "Vui lòng nhập số điện thoại khách hàng.");
            resp.sendRedirect(req.getContextPath() + "/pos/checkout");
            return;
        }

        User member = userDAO.findByPhone(phone);
        if (member == null) {
            session.removeAttribute(POS_MEMBER_ID_KEY);
            session.setAttribute("flashError", "Không tìm thấy tài khoản thành viên với SĐT: " + phone);
        } else {
            session.setAttribute(POS_MEMBER_ID_KEY, member.getId());
            session.setAttribute("flashMessage",
                    "Đã chọn thành viên: " + member.getFullName() + " (" + member.getLoyaltyPoints() + " điểm)");
        }
        resp.sendRedirect(req.getContextPath() + "/pos/checkout");
    }

    private void doApplyVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(true);
        CartDAO posCart = (CartDAO) session.getAttribute(POS_CART_KEY);
        if (posCart == null || posCart.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/pos");
            return;
        }

        String code = ParamUtil.getString(req, "voucherCode", "");
        Voucher v = voucherDAO.findByCode(code);
        Integer memberId = (Integer) session.getAttribute(POS_MEMBER_ID_KEY);
        User posMember = (memberId != null) ? userDAO.findById(memberId) : null;

        String err = voucherDAO.validateVoucher(v, posCart.getTotalAmount(), posMember);
        if (err != null) {
            session.setAttribute("flashError", err);
        } else {
            session.setAttribute(POS_VOUCHER_KEY, v.getCode());
            session.setAttribute("flashMessage", "Áp dụng mã " + v.getCode() + " thành công!");
        }
        resp.sendRedirect(req.getContextPath() + "/pos/checkout");
    }

    private void doRemoveVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.getSession(true).removeAttribute(POS_VOUCHER_KEY);
        resp.sendRedirect(req.getContextPath() + "/pos/checkout");
    }

    private void doConfirmOrder(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(true);
        CartDAO posCart = (CartDAO) session.getAttribute(POS_CART_KEY);
        if (posCart == null || posCart.isEmpty()) {
            session.setAttribute("flashError", "Giỏ hàng POS trống.");
            resp.sendRedirect(req.getContextPath() + "/pos");
            return;
        }

        // Lấy thông tin nhân viên đang đăng nhập
        User staff = AuthUtil.getUser(req);
        Integer staffId = (staff != null) ? staff.getId() : null;

        // Lấy thành viên (nếu có)
        Integer memberId = (Integer) session.getAttribute(POS_MEMBER_ID_KEY);
        User posMember = (memberId != null) ? userDAO.findById(memberId) : null;

        // Loại đơn tại quầy: DINE_IN (Tại quán) hoặc TAKEAWAY (Đem đi)
        String orderType = ParamUtil.getString(req, "orderType", "DINE_IN");
        if (!"TAKEAWAY".equals(orderType)) {
            orderType = "DINE_IN";
        }

        // Phương thức thanh toán: CASH (Tiền mặt) hoặc BANK_TRANSFER (VietQR)
        String paymentMethod = ParamUtil.getString(req, "paymentMethod", "CASH");
        if (!"BANK_TRANSFER".equals(paymentMethod)) {
            paymentMethod = "CASH";
        }

        String customerName = ParamUtil.getString(req, "customerName", "");
        String customerPhone = ParamUtil.getString(req, "customerPhone", "");
        String note = ParamUtil.getString(req, "note", "");

        if (posMember != null) {
            if (customerName.isEmpty()) customerName = posMember.getFullName();
            if (customerPhone.isEmpty()) customerPhone = posMember.getPhone();
        } else if (customerName.isEmpty()) {
            customerName = "Khách vãng lai (Guest)";
        }

        // Tính lại tiền & voucher
        BigDecimal totalAmount = posCart.getTotalAmount();
        BigDecimal discountAmount = BigDecimal.ZERO;
        Voucher appliedVoucher = null;

        String voucherCode = (String) session.getAttribute(POS_VOUCHER_KEY);
        if (voucherCode != null && !voucherCode.isBlank()) {
            Voucher v = voucherDAO.findByCode(voucherCode);
            if (voucherDAO.validateVoucher(v, totalAmount, posMember) == null) {
                appliedVoucher = v;
                discountAmount = voucherDAO.calculateDiscount(v, totalAmount);
            }
        }

        BigDecimal finalAmount = totalAmount.subtract(discountAmount).max(BigDecimal.ZERO);

        Order order = Order.builder()
                .customerId(posMember != null ? posMember.getId() : null)
                .staffId(staffId)
                .orderType(orderType)
                .totalAmount(totalAmount)
                .discountAmount(discountAmount)
                .finalAmount(finalAmount)
                .status("COMPLETED")
                .paymentMethod(paymentMethod)
                .customerName(customerName)
                .customerPhone(customerPhone)
                .note(note)
                .orderDate(new Timestamp(System.currentTimeMillis()))
                .build();

        if (orderDAO.create(order) == 0) {
            session.setAttribute("flashError", "Tạo bill thất bại, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/pos/checkout");
            return;
        }

        // Lưu chi tiết món
        for (CartItemDAO item : posCart.getItems()) {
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

        // Lưu voucher & cập nhật điểm
        if (appliedVoucher != null) {
            orderVoucherDAO.create(OrderVoucher.builder()
                    .voucherId(appliedVoucher.getId())
                    .orderId(order.getId())
                    .discountApplied(discountAmount)
                    .build());
            voucherDAO.incrementUsedCount(appliedVoucher.getId());

            if (posMember != null && appliedVoucher.getPointsRequired() > 0) {
                userDAO.addLoyaltyPoints(posMember.getId(), -appliedVoucher.getPointsRequired());
            }
        }

        int earnedPoints = 0;
        if (posMember != null) {
            earnedPoints = calculateEarnedPoints(finalAmount);
            if (earnedPoints > 0) {
                userDAO.addLoyaltyPoints(posMember.getId(), earnedPoints);
            }
        }

        // Xóa giỏ POS & phiên tạm
        posCart.clear();
        session.removeAttribute(POS_MEMBER_ID_KEY);
        session.removeAttribute(POS_VOUCHER_KEY);
        session.setAttribute("flashMessage",
                "Tạo hóa đơn #" + order.getId() + " thành công!"
                + (earnedPoints > 0 ? " (Đã cộng +" + earnedPoints + " điểm cho thành viên)" : ""));
        resp.sendRedirect(req.getContextPath() + "/pos/checkout?successId=" + order.getId());
    }

    private int calculateEarnedPoints(BigDecimal amount) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) return 0;
        return amount.divide(POINT_RATE, 0, RoundingMode.DOWN).intValue();
    }

    private String buildVietQrUrl(int orderId, BigDecimal amount) {
        String infoText = orderId > 0 ? ("POLYCOFFEE POS " + orderId) : "POLYCOFFEE POS";
        String info = URLEncoder.encode(infoText, StandardCharsets.UTF_8);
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