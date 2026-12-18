package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Map;

import DAO.DashboardDAO;
import dto.DashboardSummary;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final DashboardDAO dashboardDAO = new DashboardDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            DashboardSummary summary = dashboardDAO.getSummary();

            DateTimeFormatter dayFmt = DateTimeFormatter.ofPattern("dd/MM");
            StringBuilder labelsJson = new StringBuilder("[");
            StringBuilder valuesJson = new StringBuilder("[");
            int idx = 0;
            for (Map.Entry<LocalDate, BigDecimal> entry : summary.getDailyRevenueMap().entrySet()) {
                if (idx > 0) {
                    labelsJson.append(",");
                    valuesJson.append(",");
                }
                labelsJson.append("\"").append(entry.getKey().format(dayFmt)).append("\"");
                valuesJson.append(entry.getValue().toPlainString());
                idx++;
            }
            labelsJson.append("]");
            valuesJson.append("]");

            req.setAttribute("totalProducts", summary.getTotalProducts());
            req.setAttribute("availableProducts", summary.getAvailableProducts());
            req.setAttribute("totalCategories", summary.getTotalCategories());
            req.setAttribute("totalStaff", summary.getTotalStaff());
            req.setAttribute("totalOrders", summary.getTotalOrders());
            req.setAttribute("pendingOrders", summary.getPendingOrders());
            req.setAttribute("totalRevenue", summary.getTotalRevenue());
            req.setAttribute("recentOrders", summary.getRecentOrders());
            req.setAttribute("last7DaysRevenue", summary.getLast7DaysRevenue());
            req.setAttribute("chartLabelsJson", labelsJson.toString());
            req.setAttribute("chartValuesJson", valuesJson.toString());

        } catch (RuntimeException e) {
            e.printStackTrace();
            req.setAttribute("error", "Không thể tải đầy đủ số liệu thống kê: " + e.getMessage());
        }

        req.getRequestDispatcher("/views/admin-dashboard.jsp").forward(req, resp);
    }
}