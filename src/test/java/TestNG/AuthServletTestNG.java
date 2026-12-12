package TestNG;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import java.lang.reflect.Field;
import java.util.concurrent.ConcurrentHashMap;

import org.mockito.Mock;
import org.mockito.MockitoAnnotations;
import org.testng.annotations.AfterMethod;
import org.testng.annotations.BeforeMethod;
import org.testng.annotations.Test;

import DAO.RoleDAO;
import DAO.UserDAO;
import controller.LoginServlet;
import controller.LogoutServlet;
import controller.RegisterServlet;
import entity.Role;
import entity.User;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.AuthUtil;

public class AuthServletTestNG {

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
    private ServletContext servletContext;
    @Mock
    private UserDAO userDAO;
    @Mock
    private RoleDAO roleDAO;

    private LoginServlet loginServlet;
    private RegisterServlet registerServlet;
    private LogoutServlet logoutServlet;

    @BeforeMethod(alwaysRun = true)
    public void setUp() throws Exception {
        mocks = MockitoAnnotations.openMocks(this);
        loginServlet = new LoginServlet();
        registerServlet = new RegisterServlet();
        logoutServlet = new LogoutServlet();

        injectField(loginServlet, "userDAO", userDAO);
        injectField(loginServlet, "roleDAO", roleDAO);
        injectField(registerServlet, "userDAO", userDAO);
        injectField(registerServlet, "roleDAO", roleDAO);

        when(req.getContextPath()).thenReturn("/PolyCoffee");
        when(req.getSession(true)).thenReturn(session);
        when(req.getSession(false)).thenReturn(session);
        when(req.getServletContext()).thenReturn(servletContext);
        when(servletContext.getAttribute("userCartsMap")).thenReturn(new ConcurrentHashMap<>());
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

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_01: Đăng nhập ADMIN hợp lệ redirect /admin/dashboard")
    public void testLoginAdminSuccess() throws Exception {
        User admin = User.builder().id(1).username("admin").password("123456").roleId(1).active(true).build();
        Role role = Role.builder().id(1).name("ADMIN").build();

        when(req.getParameter("username")).thenReturn("admin");
        when(req.getParameter("password")).thenReturn("123456");
        when(userDAO.findByUsername("admin")).thenReturn(admin);
        when(roleDAO.findById(1)).thenReturn(role);

        loginServlet.service(mockPostRequest(), resp);

        verify(session).setAttribute(AuthUtil.SESSION_USER_KEY, admin);
        verify(session).setAttribute(AuthUtil.SESSION_ROLE_KEY, "ADMIN");
        verify(resp).sendRedirect("/PolyCoffee/admin/dashboard");
    }

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_02: Đăng nhập STAFF hợp lệ redirect /home")
    public void testLoginStaffSuccess() throws Exception {
        User staff = User.builder().id(2).username("staff").password("123456").roleId(2).active(true).build();
        Role role = Role.builder().id(2).name("STAFF").build();

        when(req.getParameter("username")).thenReturn("staff");
        when(req.getParameter("password")).thenReturn("123456");
        when(userDAO.findByUsername("staff")).thenReturn(staff);
        when(roleDAO.findById(2)).thenReturn(role);

        loginServlet.service(mockPostRequest(), resp);

        verify(resp).sendRedirect("/PolyCoffee/home");
    }

    @Test(groups = { "regression" }, description = "TC_TN_04: Đăng nhập rỗng username/password")
    public void testLoginEmptyInput() throws Exception {
        when(req.getParameter("username")).thenReturn("");
        when(req.getParameter("password")).thenReturn("");
        when(req.getRequestDispatcher("/views/login.jsp")).thenReturn(dispatcher);

        loginServlet.service(mockPostRequest(), resp);

        verify(req).setAttribute(eq("error"), contains("đầy đủ"));
        verify(dispatcher).forward(req, resp);
    }

    @Test(groups = { "regression" }, description = "TC_TN_06: Đăng nhập tài khoản bị khóa (active=false)")
    public void testLoginLockedAccount() throws Exception {
        User locked = User.builder().id(3).username("locked").password("123456").roleId(3).active(false).build();
        when(req.getParameter("username")).thenReturn("locked");
        when(req.getParameter("password")).thenReturn("123456");
        when(userDAO.findByUsername("locked")).thenReturn(locked);
        when(req.getRequestDispatcher("/views/login.jsp")).thenReturn(dispatcher);

        loginServlet.service(mockPostRequest(), resp);

        verify(req).setAttribute(eq("error"), contains("bị khóa"));
        verify(dispatcher).forward(req, resp);
    }

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_07: Đăng ký tài khoản hợp lệ")
    public void testRegisterSuccess() throws Exception {
        when(req.getParameter("fullName")).thenReturn("Nguyen Van A");
        when(req.getParameter("username")).thenReturn("user01");
        when(req.getParameter("phone")).thenReturn("0912345678");
        when(req.getParameter("email")).thenReturn("a@gmail.com");
        when(req.getParameter("password")).thenReturn("123456");
        when(req.getParameter("confirmPassword")).thenReturn("123456");

        when(userDAO.existsByUsername("user01")).thenReturn(false);
        when(userDAO.existsByPhone("0912345678")).thenReturn(false);
        when(userDAO.existsByEmail("a@gmail.com")).thenReturn(false);
        when(roleDAO.findByName("CUSTOMER")).thenReturn(Role.builder().id(3).name("CUSTOMER").build());

        registerServlet.service(mockPostRequest(), resp);

        verify(userDAO).create(any(User.class));
        verify(resp).sendRedirect("/PolyCoffee/login?register=success");
    }

    @Test(groups = { "regression" }, description = "TC_TN_08: Đăng ký thất bại khi username < 4 ký tự")
    public void testRegisterShortUsername() throws Exception {
        when(req.getParameter("fullName")).thenReturn("Nguyen Van A");
        when(req.getParameter("username")).thenReturn("abc");
        when(req.getParameter("phone")).thenReturn("0912345678");
        when(req.getParameter("email")).thenReturn("");
        when(req.getParameter("password")).thenReturn("123456");
        when(req.getParameter("confirmPassword")).thenReturn("123456");
        when(req.getRequestDispatcher("/views/register.jsp")).thenReturn(dispatcher);

        registerServlet.service(mockPostRequest(), resp);

        verify(req).setAttribute(eq("error"), contains("4–30"));
        verify(dispatcher).forward(req, resp);
    }

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_13: Đăng xuất hủy session và redirect")
    public void testLogoutSuccess() throws Exception {
        when(req.getMethod()).thenReturn("GET");
        logoutServlet.service(req, resp);

        verify(session).invalidate();
        verify(resp).sendRedirect("/PolyCoffee/login?logout=success");
    }

    private HttpServletRequest mockPostRequest() {
        when(req.getMethod()).thenReturn("POST");
        return req;
    }
}
