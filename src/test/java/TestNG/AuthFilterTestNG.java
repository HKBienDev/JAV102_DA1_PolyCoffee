package TestNG;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import org.mockito.Mock;
import org.mockito.MockitoAnnotations;
import org.testng.annotations.AfterMethod;
import org.testng.annotations.BeforeMethod;
import org.testng.annotations.Test;

import entity.User;
import jakarta.servlet.FilterChain;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.AuthFilter;
import utils.AuthUtil;

public class AuthFilterTestNG {

    private AutoCloseable mocks;
    private AuthFilter authFilter;

    @Mock
    private HttpServletRequest req;
    @Mock
    private HttpServletResponse resp;
    @Mock
    private HttpSession session;
    @Mock
    private FilterChain chain;

    @BeforeMethod(alwaysRun = true)
    public void setUp() {
        mocks = MockitoAnnotations.openMocks(this);
        authFilter = new AuthFilter();
        when(req.getContextPath()).thenReturn("/PolyCoffee");
    }

    @AfterMethod(alwaysRun = true)
    public void tearDown() throws Exception {
        if (mocks != null) {
            mocks.close();
        }
    }

    @Test(groups = { "smoke", "regression" }, description = "TC_TN_14: Chưa đăng nhập truy cập /admin/* redirect /login")
    public void testUnauthenticatedRedirectLogin() throws Exception {
        when(req.getSession(false)).thenReturn(null);
        when(req.getRequestURI()).thenReturn("/PolyCoffee/admin/product-manage");

        authFilter.doFilter(req, resp, chain);

        verify(resp).sendRedirect("/PolyCoffee/login");
        verify(chain, never()).doFilter(req, resp);
    }

    @Test(groups = { "regression" }, description = "TC_TN_15: STAFF truy cập /admin/* bị chặn 403")
    public void testStaffForbiddenOnAdmin() throws Exception {
        User staff = User.builder().id(2).username("staff").active(true).build();
        when(req.getSession(false)).thenReturn(session);
        when(session.getAttribute(AuthUtil.SESSION_USER_KEY)).thenReturn(staff);
        when(session.getAttribute(AuthUtil.SESSION_ROLE_KEY)).thenReturn("STAFF");
        when(req.getRequestURI()).thenReturn("/PolyCoffee/admin/dashboard");

        authFilter.doFilter(req, resp, chain);

        verify(resp).sendError(eq(HttpServletResponse.SC_FORBIDDEN), anyString());
        verify(chain, never()).doFilter(req, resp);
    }

    @Test(groups = { "regression" }, description = "TC_TN_16: CUSTOMER truy cập /pos/* bị chặn 403")
    public void testCustomerForbiddenOnPos() throws Exception {
        User customer = User.builder().id(3).username("cust").active(true).build();
        when(req.getSession(false)).thenReturn(session);
        when(session.getAttribute(AuthUtil.SESSION_USER_KEY)).thenReturn(customer);
        when(session.getAttribute(AuthUtil.SESSION_ROLE_KEY)).thenReturn("CUSTOMER");
        when(req.getRequestURI()).thenReturn("/PolyCoffee/pos/checkout");

        authFilter.doFilter(req, resp, chain);

        verify(resp).sendError(eq(HttpServletResponse.SC_FORBIDDEN), anyString());
        verify(chain, never()).doFilter(req, resp);
    }
}
