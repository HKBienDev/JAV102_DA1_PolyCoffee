package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import DAO.RevenueDAO;
import dto.DailyRevenue;
import dto.TopProduct;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import utils.ParamUtil;

@WebServlet("/admin/revenue")
public class RevenueManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final RevenueDAO revenueDAO = new RevenueDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        LocalDate today = LocalDate.now();
        String range = ParamUtil.getString(req, "range", "");
        String fromStr = ParamUtil.getString(req, "fromDate", "");
        String toStr = ParamUtil.getString(req, "toDate", "");

        LocalDate fromDate;
        LocalDate toDate;

        // 1. Xử lý bộ lọc nhanh hoặc ngày tùy chọn
        if ("today".equals(range)) {
            fromDate = today;
            toDate = today;
        } else if ("7d".equals(range)) {
            fromDate = today.minusDays(6);
            toDate = today;
        } else if ("30d".equals(range)) {
            fromDate = today.minusDays(29);
            toDate = today;
        } else if ("month".equals(range)) {
            fromDate = today.withDayOfMonth(1);
            toDate = today;
        } else {
            fromDate = parseLocalDate(fromStr, today.minusDays(6));
            toDate = parseLocalDate(toStr, today);
        }

        // 2. Validate fromDate <= toDate
        if (fromDate.isAfter(toDate)) {
            req.setAttribute("error", "Ngày bắt đầu không được lớn hơn ngày kết thúc. Hệ thống đã tự động điều chỉnh.");
            LocalDate temp = fromDate;
            fromDate = toDate;
            toDate = temp;
        }

        try {
            Timestamp startTs = Timestamp.valueOf(fromDate.atStartOfDay());
            Timestamp endTs = Timestamp.valueOf(toDate.plusDays(1).atStartOfDay());

            // 3. Gọi DAO lấy KPI, doanh thu theo ngày và Top 5 đồ uống
            Map<String, Object> summary = revenueDAO.getSummary(startTs, endTs);
            List<DailyRevenue> dbDailyList = revenueDAO.getDailyRevenue(startTs, endTs);
            List<TopProduct> topProducts = revenueDAO.getTopProducts(startTs, endTs, 5);

            int completedOrders = (int) summary.get("completedOrders");
            int cancelledOrders = (int) summary.get("cancelledOrders");
            BigDecimal totalRevenue = (BigDecimal) summary.get("totalRevenue");
            BigDecimal totalDiscount = (BigDecimal) summary.get("totalDiscount");

            BigDecimal avgOrderValue = completedOrders > 0
                    ? totalRevenue.divide(BigDecimal.valueOf(completedOrders), 0, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO;

            // 4. Lấp đầy các ngày có doanh thu = 0 để biểu đồ liền mạch
            Map<LocalDate, DailyRevenue> dailyMap = new LinkedHashMap<>();
            for (LocalDate d = fromDate; !d.isAfter(toDate); d = d.plusDays(1)) {
                dailyMap.put(d, DailyRevenue.builder()
                        .date(d)
                        .orderCount(0)
                        .revenue(BigDecimal.ZERO)
                        .discount(BigDecimal.ZERO)
                        .build());
            }
            for (DailyRevenue item : dbDailyList) {
                dailyMap.put(item.getDate(), item);
            }

            // 5. Build JSON cho Chart.js
            DateTimeFormatter labelFmt = DateTimeFormatter.ofPattern("dd/MM");
            StringBuilder labelsJson = new StringBuilder("[");
            StringBuilder valuesJson = new StringBuilder("[");
            int idx = 0;
            for (DailyRevenue item : dailyMap.values()) {
                if (idx > 0) {
                    labelsJson.append(",");
                    valuesJson.append(",");
                }
                labelsJson.append("\"").append(item.getDate().format(labelFmt)).append("\"");
                valuesJson.append(item.getRevenue().toPlainString());
                idx++;
            }
            labelsJson.append("]");
            valuesJson.append("]");

            // 6. Gửi dữ liệu sang JSP
            req.setAttribute("fromDate", fromDate.toString());
            req.setAttribute("toDate", toDate.toString());
            req.setAttribute("activeRange", range);
            req.setAttribute("totalRevenue", totalRevenue);
            req.setAttribute("totalDiscount", totalDiscount);
            req.setAttribute("completedOrders", completedOrders);
            req.setAttribute("cancelledOrders", cancelledOrders);
            req.setAttribute("avgOrderValue", avgOrderValue);
            req.setAttribute("dailyRevenues", new ArrayList<>(dailyMap.values()));
            req.setAttribute("topProducts", topProducts);
            req.setAttribute("chartLabelsJson", labelsJson.toString());
            req.setAttribute("chartValuesJson", valuesJson.toString());

        } catch (RuntimeException e) {
            e.printStackTrace();
            req.setAttribute("error", "Không thể tải dữ liệu doanh thu: " + e.getMessage());
        }

        req.getRequestDispatcher("/views/revenue-manage.jsp").forward(req, resp);
    }

    private LocalDate parseLocalDate(String value, LocalDate fallback) {
        if (value == null || value.isBlank()) return fallback;
        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException e) {
            return fallback;
        }
    }
}