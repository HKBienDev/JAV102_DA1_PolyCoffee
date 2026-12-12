package junit;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import entity.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import utils.AuthUtil;

@ExtendWith(MockitoExtension.class)
@DisplayName("Junit5 - AuthUtil")
public class AuthUtilTest {
    @Mock
    private HttpServletRequest request;

    @Mock
    private HttpSession session;

    @Test
    @DisplayName("TC_JU_28: isAuthenticated khi session null, user bị khóa, user hợp lệ")
    void testIsAuthenticated() {
        // Session null
        when(request.getSession(false)).thenReturn(null);
        assertFalse(AuthUtil.isAuthenticated(request));

        // User bị khóa (active = false)
        User lockedUser = User.builder().id(1).username("locked").active(false).build();
        when(request.getSession(false)).thenReturn(session);
        when(session.getAttribute(AuthUtil.SESSION_USER_KEY)).thenReturn(lockedUser);
        assertFalse(AuthUtil.isAuthenticated(request));

        // User hợp lệ (active = true)
        User activeUser = User.builder().id(2).username("admin").active(true).build();
        when(session.getAttribute(AuthUtil.SESSION_USER_KEY)).thenReturn(activeUser);
        assertTrue(AuthUtil.isAuthenticated(request));
    }

    @ParameterizedTest(name = "TC_JU_29: isAdmin với role={0} => {1}")
    @CsvSource({
            "ADMIN,    true",
            "STAFF,    false",
            "CUSTOMER, false"
    })
    void testIsAdmin(String role, boolean expected) {
        User activeUser = User.builder().id(1).active(true).build();
        when(request.getSession(false)).thenReturn(session);
        when(session.getAttribute(AuthUtil.SESSION_USER_KEY)).thenReturn(activeUser);
        when(session.getAttribute(AuthUtil.SESSION_ROLE_KEY)).thenReturn(role);

        assertEquals(expected, AuthUtil.isAdmin(request));
    }

    @ParameterizedTest(name = "TC_JU_30: isStaffOrAdmin với role={0} => {1}")
    @CsvSource({
            "ADMIN,    true",
            "STAFF,    true",
            "CUSTOMER, false"
    })
    void testIsStaffOrAdmin(String role, boolean expected) {
        User activeUser = User.builder().id(1).active(true).build();
        when(request.getSession(false)).thenReturn(session);
        when(session.getAttribute(AuthUtil.SESSION_USER_KEY)).thenReturn(activeUser);
        when(session.getAttribute(AuthUtil.SESSION_ROLE_KEY)).thenReturn(role);

        assertEquals(expected, AuthUtil.isStaffOrAdmin(request));
    }
}
