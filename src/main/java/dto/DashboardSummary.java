package dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import entity.Order;

public class DashboardSummary {
    private int totalProducts;
    private int availableProducts;
    private int totalCategories;
    private int totalStaff;
    private int totalOrders;
    private int pendingOrders;
    private BigDecimal totalRevenue = BigDecimal.ZERO;
    private BigDecimal last7DaysRevenue = BigDecimal.ZERO;
    private Map<LocalDate, BigDecimal> dailyRevenueMap = new LinkedHashMap<>();
    private List<Order> recentOrders;

    // Getter & Setter (hoặc dùng @Data của Lombok nếu project có sẵn)
    public int getTotalProducts() {
        return totalProducts;
    }

    public void setTotalProducts(int totalProducts) {
        this.totalProducts = totalProducts;
    }

    public int getAvailableProducts() {
        return availableProducts;
    }

    public void setAvailableProducts(int availableProducts) {
        this.availableProducts = availableProducts;
    }

    public int getTotalCategories() {
        return totalCategories;
    }

    public void setTotalCategories(int totalCategories) {
        this.totalCategories = totalCategories;
    }

    public int getTotalStaff() {
        return totalStaff;
    }

    public void setTotalStaff(int totalStaff) {
        this.totalStaff = totalStaff;
    }

    public int getTotalOrders() {
        return totalOrders;
    }

    public void setTotalOrders(int totalOrders) {
        this.totalOrders = totalOrders;
    }

    public int getPendingOrders() {
        return pendingOrders;
    }

    public void setPendingOrders(int pendingOrders) {
        this.pendingOrders = pendingOrders;
    }

    public BigDecimal getTotalRevenue() {
        return totalRevenue;
    }

    public void setTotalRevenue(BigDecimal totalRevenue) {
        this.totalRevenue = totalRevenue;
    }

    public BigDecimal getLast7DaysRevenue() {
        return last7DaysRevenue;
    }

    public void setLast7DaysRevenue(BigDecimal last7DaysRevenue) {
        this.last7DaysRevenue = last7DaysRevenue;
    }

    public Map<LocalDate, BigDecimal> getDailyRevenueMap() {
        return dailyRevenueMap;
    }

    public void setDailyRevenueMap(Map<LocalDate, BigDecimal> dailyRevenueMap) {
        this.dailyRevenueMap = dailyRevenueMap;
    }

    public List<Order> getRecentOrders() {
        return recentOrders;
    }

    public void setRecentOrders(List<Order> recentOrders) {
        this.recentOrders = recentOrders;
    }
}