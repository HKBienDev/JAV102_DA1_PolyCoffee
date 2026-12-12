package TestNG;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import java.lang.reflect.Field;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import org.mockito.Mock;
import org.mockito.MockitoAnnotations;
import org.testng.annotations.AfterMethod;
import org.testng.annotations.BeforeMethod;
import org.testng.annotations.Test;

import DAO.CategoryDAO;
import DAO.OrderDAO;
import DAO.ProductDAO;
import controller.OrderManageServlet;
import controller.ProductManageServlet;
import entity.Order;
import entity.Product;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

public class ProductAndOrderServletTestNG {

    private AutoCloseable mocks;

    @Mock
    private HttpServletRequest req;
    @Mock
    private HttpServletResponse resp;
    @Mock
    private HttpSession session;
    @Mock
    private RequestDispatcher dispatcher;
    @Mock
    private ProductDAO productDAO;
    @Mock
    private CategoryDAO categoryDAO;
    @Mock
    private OrderDAO orderDAO;

    private ProductManageServlet productServlet;
    private OrderManageServlet orderServlet;

    @BeforeMethod(alwaysRun = true)
    public void setUp() throws Exception {
        mocks = MockitoAnnotations.openMocks(this);
        productServlet = new ProductManageServlet();
        orderServlet = new OrderManageServlet();

        injectField(productServlet, "productDAO", productDAO);
        injectField(productServlet, "categoryDAO", categoryDAO);
        injectField(orderServlet, "orderDAO", orderDAO);

        when(req.getContextPath()).thenReturn("/PolyCoffee");
        when(req.getServletPath()).thenReturn("/admin/product-manage");
        when(req.getSession(true)).thenReturn(session);
        when(req.getMethod()).thenReturn("POST");
    }

    @AfterMethod(alwaysRun = true)
    public void tearDown() throws Exception {
        if (mocks != null) {
            mocks.close();
        }
    }

    private void injectField(Object target, String fieldName, Object value) throws Exception {
        Field f = target.getClass().getDeclaredField(fieldName);
        f.setAccessible(true);
        f.set(target, value);
    }

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_19: Thêm sản phẩm hợp lệ")
    public void testCreateProductSuccess() throws Exception {
        when(req.getParameter("action")).thenReturn("create");
        when(req.getParameter("name")).thenReturn("Bạc Xỉu");
        when(req.getParameter("categoryId")).thenReturn("1");
        when(req.getParameter("price")).thenReturn("35000");
        when(req.getParameter("description")).thenReturn("Ngon");
        when(req.getParameter("available")).thenReturn("true");
        when(req.getParameter("imageUrl")).thenReturn("");
        when(productDAO.createReturningId(any(Product.class))).thenReturn(10);

        productServlet.service(req, resp);

        verify(productDAO).createReturningId(any(Product.class));
        verify(productDAO).savePrice(eq(10), eq(BigDecimal.valueOf(35000.0)));
        verify(resp).sendRedirect("/PolyCoffee/admin/product-manage");
    }

    @Test(groups = { "regression" }, description = "TC_TN_20: Thêm sản phẩm thất bại khi giá <= 0")
    public void testCreateProductInvalidPrice() throws Exception {
        when(req.getParameter("action")).thenReturn("create");
        when(req.getParameter("name")).thenReturn("Cà phê đen");
        when(req.getParameter("categoryId")).thenReturn("1");
        when(req.getParameter("price")).thenReturn("0");
        when(req.getParameter("description")).thenReturn("");
        when(req.getParameter("available")).thenReturn("true");
        when(req.getParameter("imageUrl")).thenReturn("");
        when(req.getParameter("keyword")).thenReturn("");
        when(categoryDAO.findAll()).thenReturn(List.of());
        when(productDAO.findAll()).thenReturn(List.of());
        when(productDAO.getAllProductPrices()).thenReturn(Map.of());
        when(req.getRequestDispatcher("/views/product-manage.jsp")).thenReturn(dispatcher);

        productServlet.service(req, resp);

        verify(req).setAttribute(eq("error"), eq("Giá sản phẩm phải lớn hơn 0!"));
        verify(dispatcher).forward(req, resp);
    }

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_29: Cập nhật trạng thái đơn hợp lệ")
    public void testUpdateOrderStatusSuccess() throws Exception {
        Order existing = Order.builder().id(1).status("PREPARING").build();
        when(req.getParameter("orderId")).thenReturn("1");
        when(req.getParameter("status")).thenReturn("COMPLETED");
        when(orderDAO.findById(1)).thenReturn(existing);

        orderServlet.service(req, resp);

        verify(orderDAO).updateStatus(1, "COMPLETED");
        verify(resp).sendRedirect("/PolyCoffee/admin/order-manage");
    }

    @Test(groups = { "regression" }, description = "TC_TN_30: Chặn hủy đơn đang COMPLETED")
    public void testCancelCompletedOrderBlocked() throws Exception {
        Order existing = Order.builder().id(1).status("COMPLETED").build();
        when(req.getParameter("orderId")).thenReturn("1");
        when(req.getParameter("status")).thenReturn("CANCELLED");
        when(orderDAO.findById(1)).thenReturn(existing);

        orderServlet.service(req, resp);

        verify(orderDAO, never()).updateStatus(anyInt(), anyString());
        verify(session).setAttribute(eq("flashError"), contains("Không thể hủy đơn"));
        verify(resp).sendRedirect("/PolyCoffee/admin/order-manage");
    }
}
