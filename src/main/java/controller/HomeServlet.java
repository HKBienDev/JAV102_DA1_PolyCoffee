package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import DAO.CategoryDAO;
import DAO.ProductSearchDAO;
import DAO.ProductSizeDAO;
import entity.Category;
import entity.Product;
import entity.ProductSize;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import utils.AuthUtil;
import utils.ParamUtil;

/**
 * Servlet xử lý trang chủ PolyCoffee và hiển thị danh sách thẻ sản phẩm.
 */
@WebServlet({ "", "/home", "/trang-chu" })
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    private final ProductSearchDAO productSearchDAO = new ProductSearchDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final ProductSizeDAO productSizeDAO = new ProductSizeDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int selectedCategoryId = ParamUtil.getInt(req, "categoryId", 0);
        String keyword = ParamUtil.getString(req, "keyword", "");

        List<Category> categories = new ArrayList<>();
        List<String> searchHistory = new ArrayList<>();
        List<Product> products = new ArrayList<>();
        Map<Integer, String> categoryMap = new HashMap<>();
        Map<Integer, List<ProductSize>> productSizesMap = new HashMap<>();
        Map<Integer, BigDecimal> minPriceMap = new HashMap<>();
        Set<String> availableSizes = new LinkedHashSet<>();

        try {
            categories = categoryDAO.findAllActive();
                User currentUser = AuthUtil.getUser(req);
        String action = ParamUtil.getString(req, "action", "");
        if (currentUser != null && "deleteHistory".equalsIgnoreCase(action)) {
            productSearchDAO.deleteSearchHistoryItem(currentUser.getId(), ParamUtil.getString(req, "keyword", ""));
            resp.setStatus(HttpServletResponse.SC_OK);
            return;
        }
        if (currentUser != null && "clearHistory".equalsIgnoreCase(action)) {
            productSearchDAO.clearSearchHistory(currentUser.getId());
            resp.setStatus(HttpServletResponse.SC_OK);
            return;
        }
            for (Category category : categories) {
                categoryMap.put(category.getId(), category.getName());
            }
        products = productSearchDAO.searchAndFilter(keyword, selectedCategoryId);
        if (currentUser != null) {
            if (!keyword.isEmpty()) {
                productSearchDAO.saveSearchHistory(currentUser.getId(), keyword);
            }
            searchHistory = productSearchDAO.getSearchHistoryByUser(currentUser.getId(), 8);
        }

            loadProductSizes(productSizesMap, minPriceMap, availableSizes);
        } catch (RuntimeException e) {
            e.printStackTrace();
            req.setAttribute("error", "Không thể tải danh sách sản phẩm từ cơ sở dữ liệu: " + e.getMessage());
        }

        req.setAttribute("categories", categories);
        req.setAttribute("searchHistory", searchHistory);
        req.setAttribute("products", products);
        req.setAttribute("categoryMap", categoryMap);
        req.setAttribute("productSizesMap", productSizesMap);
        req.setAttribute("minPriceMap", minPriceMap);
        req.setAttribute("selectedCategoryId", selectedCategoryId);
        req.setAttribute("keyword", keyword);
        req.setAttribute("totalProducts", products.size());
        req.setAttribute("availableSizeCount", availableSizes.size());
        req.setAttribute("availableSizeLabel", String.join(" / ", availableSizes));

        String format = ParamUtil.getString(req, "format", "");
        if ("json".equalsIgnoreCase(format)) {
            writeJsonResponse(resp, categories, products, productSizesMap, (String) req.getAttribute("error"));
            return;
        }
        
        req.getRequestDispatcher("/views/home.jsp").forward(req, resp);

    }


    private void loadProductSizes(Map<Integer, List<ProductSize>> sizesMap, Map<Integer, BigDecimal> minPriceMap,
            Set<String> availableSizes) {
        try {
            List<ProductSize> allSizes = productSizeDAO.findAllAvailable();
            for (ProductSize ps : allSizes) {
                sizesMap.computeIfAbsent(ps.getProductId(), k -> new ArrayList<>()).add(ps);
                if (ps.getSize() != null && !ps.getSize().trim().isEmpty()) {
                    availableSizes.add(ps.getSize().trim());
                }
                BigDecimal currentMin = minPriceMap.get(ps.getProductId());
                if (ps.getPrice() != null && (currentMin == null || ps.getPrice().compareTo(currentMin) < 0)) {
                    minPriceMap.put(ps.getProductId(), ps.getPrice());
                }
            }
        } catch (RuntimeException e) {
            // Không chặn hiển thị thẻ sản phẩm nếu bảng product_sizes chưa có dữ liệu
            e.printStackTrace();
        }
    }

        private void writeJsonResponse(HttpServletResponse resp, List<Category> categories, List<Product> products,
            Map<Integer, List<ProductSize>> productSizesMap, String error) throws IOException {
        resp.setContentType("application/json; charset=UTF-8");
        StringBuilder json = new StringBuilder();
        json.append("{");

        if (error != null && !error.isEmpty()) {
            json.append("\"error\":\"").append(escapeJson(error)).append("\",");
        }

        json.append("\"categories\":[");
        for (int i = 0; i < categories.size(); i++) {
            Category c = categories.get(i);
            if (i > 0) json.append(",");
            json.append("{\"id\":").append(c.getId())
                .append(",\"name\":\"").append(escapeJson(c.getName())).append("\"}");
        }
        json.append("],");

        json.append("\"products\":[");
        for (int i = 0; i < products.size(); i++) {
            Product p = products.get(i);
            if (i > 0) json.append(",");
            json.append("{\"id\":").append(p.getId())
                .append(",\"categoryId\":").append(p.getCategoryId())
                .append(",\"name\":\"").append(escapeJson(p.getName())).append("\"")
                .append(",\"description\":\"").append(escapeJson(p.getDescription())).append("\"")
                .append(",\"imageUrl\":\"").append(escapeJson(p.getImageUrl())).append("\"")
                .append(",\"available\":").append(p.isAvailable())
                .append(",\"sizes\":[");

            List<ProductSize> sizes = productSizesMap.getOrDefault(p.getId(), List.of());
            for (int j = 0; j < sizes.size(); j++) {
                ProductSize sz = sizes.get(j);
                if (j > 0) json.append(",");
                json.append("{\"id\":").append(sz.getId())
                    .append(",\"size\":\"").append(escapeJson(sz.getSize())).append("\"")
                    .append(",\"price\":").append(sz.getPrice() != null ? sz.getPrice() : 0)
                    .append("}");
            }
            json.append("]}");
        }
        json.append("]}");

        resp.getWriter().write(json.toString());
    }

    private String escapeJson(String value) {
        if (value == null) return "";
        return value.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
