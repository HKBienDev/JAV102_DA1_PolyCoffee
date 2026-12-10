package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import DAO.OrderDAO;
import DAO.OrderItemDAO;
import DAO.UserDAO;
import entity.Order;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.ParamUtil;

@WebServlet("/admin/order-manage")
public class OrderManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            if (session.getAttribute("flashMessage") != null) {
                req.setAttribute("message", session.getAttribute("flashMessage"));
                session.removeAttribute("flashMessage");
            }
            if (session.getAttribute("flashError") != null) {
                req.setAttribute("error", session.getAttribute("flashError"));
                session.removeAttribute("flashError");
            }
        }
        try {
            // 1. Lấy danh sách hóa đơn (đã sắp xếp mới nhất lên đầu trong OrderDAO)
            List<Order> allOrders = orderDAO.findAll();

            // 2. Lấy danh sách nhân viên đưa vào Map<id, fullName> để hiển thị tên thu ngân
            Map<Integer, String> staffMap = new HashMap<>();
            for (User u : userDAO.findAll()) {
                String name = (u.getFullName() != null && !u.getFullName().isBlank())
                        ? u.getFullName()
                        : u.getUsername();
                staffMap.put(u.getId(), name);
            }

            // 3. Tính thống kê nhanh trên tổng số đơn
            int totalOrders = allOrders.size();
            int completedOrders = 0;
            int cancelledOrders = 0;
            BigDecimal totalRevenue = BigDecimal.ZERO;

            for (Order o : allOrders) {
                if ("COMPLETED".equalsIgnoreCase(o.getStatus())) {
                    completedOrders++;
                    if (o.getFinalAmount() != null) {
                        totalRevenue = totalRevenue.add(o.getFinalAmount());
                    }
                } else if ("CANCELLED".equalsIgnoreCase(o.getStatus())) {
                    cancelledOrders++;
                }
            }

            // 4. Lọc theo từ khóa (Mã đơn, Tên khách, SĐT) và Trạng thái
            String keyword = ParamUtil.getString(req, "keyword", "");
            String status = ParamUtil.getString(req, "status", "all");

            List<Order> filteredOrders = new ArrayList<>();
            String kw = keyword.toLowerCase();

            for (Order o : allOrders) {
                boolean matchStatus = "all".equalsIgnoreCase(status)
                        || (o.getStatus() != null && o.getStatus().equalsIgnoreCase(status));

                boolean matchKeyword = kw.isEmpty()
                        || String.valueOf(o.getId()).contains(kw)
                        || (o.getCustomerName() != null && o.getCustomerName().toLowerCase().contains(kw))
                        || (o.getCustomerPhone() != null && o.getCustomerPhone().toLowerCase().contains(kw));

                if (matchStatus && matchKeyword) {
                    filteredOrders.add(o);
                }
            }

         // 5. Phân trang 10 đơn hàng mỗi trang
            int pageSize = 10;
            int totalFiltered = filteredOrders.size();
            int totalPages = Math.max(1, (int) Math.ceil((double) totalFiltered / pageSize));
            int currentPage = ParamUtil.getInt(req, "page", 1);
            if (currentPage < 1) currentPage = 1;
            if (currentPage > totalPages) currentPage = totalPages;

            int fromIndex = (currentPage - 1) * pageSize;
            int toIndex = Math.min(fromIndex + pageSize, totalFiltered);
            List<Order> pageOrders = filteredOrders.subList(fromIndex, toIndex);

            req.setAttribute("orders", pageOrders);
            req.setAttribute("totalFiltered", totalFiltered);
            req.setAttribute("currentPage", currentPage);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("staffMap", staffMap);
            req.setAttribute("totalOrders", totalOrders);
            req.setAttribute("completedOrders", completedOrders);
            req.setAttribute("cancelledOrders", cancelledOrders);
            req.setAttribute("totalRevenue", totalRevenue);
            req.setAttribute("keyword", keyword);
            req.setAttribute("selectedStatus", status);
            
         // 6. Nếu người dùng bấm "Xem chi tiết" -> tải thông tin đơn + danh sách món
            int detailId = ParamUtil.getInt(req, "detailId", 0);
            if (detailId > 0) {
                Order detailOrder = orderDAO.findById(detailId);
                if (detailOrder != null) {
                    req.setAttribute("detailOrder", detailOrder);
                    req.setAttribute("detailItems", orderItemDAO.findDetailByOrderId(detailId));
                } else {
                    req.setAttribute("error", "Không tìm thấy hóa đơn #" + detailId);
                }
            }
        } catch (RuntimeException exception) {
            exception.printStackTrace();
            req.setAttribute("error", "Lỗi tải danh sách hóa đơn: " + exception.getMessage());
        }

        req.getRequestDispatcher("/views/order-manage.jsp").forward(req, resp);
    }

    private static final Set<String> VALID_STATUSES = Set.of("PENDING", "PREPARING", "COMPLETED", "CANCELLED");

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int orderId = ParamUtil.getInt(req, "orderId", 0);
        String newStatus = ParamUtil.getString(req, "status", "").trim().toUpperCase();

        if (orderId <= 0 || !VALID_STATUSES.contains(newStatus)) {
            req.getSession(true).setAttribute("flashError", "Dữ liệu cập nhật trạng thái không hợp lệ.");
        } else {
            Order existing = orderDAO.findById(orderId);
            if (existing == null) {
                req.getSession(true).setAttribute("flashError", "Không tìm thấy đơn #" + orderId + ".");
            } else if ("CANCELLED".equals(newStatus)
                    && ("COMPLETED".equalsIgnoreCase(existing.getStatus())
                        || "CANCELLED".equalsIgnoreCase(existing.getStatus()))) {
                req.getSession(true).setAttribute("flashError",
                        "Không thể hủy đơn #" + orderId + " vì đơn đang ở trạng thái " + existing.getStatus() + ".");
            } else {
                orderDAO.updateStatus(orderId, newStatus);
                req.getSession(true).setAttribute("flashMessage",
                        "Đã chuyển đơn #" + orderId + " sang trạng thái " + newStatus + ".");
            }
        }
        resp.sendRedirect(req.getContextPath() + "/admin/order-manage");
    }
}