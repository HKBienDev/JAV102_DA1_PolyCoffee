package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import DAO.OrderDAO;
import DAO.UserDAO;
import entity.Order;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import utils.ParamUtil;

@WebServlet({ "/order-manage", "/admin/order-manage" })
public class OrderManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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

            req.setAttribute("order", filteredOrders);
            req.setAttribute("staffMap", staffMap);
            req.setAttribute("totalOrders", totalOrders);
            req.setAttribute("completeOrders", completedOrders);
            req.setAttribute("cancelledOrders", cancelledOrders);
            req.setAttribute("totalRevenue", totalRevenue);
            req.setAttribute("keyword", keyword);
            req.setAttribute("selectedStatus", status);
        } catch (RuntimeException exception) {
            exception.printStackTrace();
            req.setAttribute("error", "Lỗi tải danh sách hóa đơn: " + exception.getMessage());
        }

        req.getRequestDispatcher("/views/order-manage.jsp").forward(req, resp);
    }
}
