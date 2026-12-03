package controller;

import java.io.IOException;
import java.util.regex.Pattern;

import DAO.RoleDAO;
import DAO.UserDAO;
import entity.Role;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import utils.AuthUtil;
import utils.ParamUtil;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final Pattern USERNAME_PATTERN = Pattern.compile("^\\S{4,30}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^0[0-9]{9,10}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private final UserDAO userDAO = new UserDAO();
    private final RoleDAO roleDAO = new RoleDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (AuthUtil.isAuthenticated(req)) {
            redirecByRole(req, resp, AuthUtil.getRole(req));
            return;
        }
        req.getRequestDispatcher("/views/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName = ParamUtil.getString(req, "fullName", "").trim();
        String username = ParamUtil.getString(req, "username", "").trim();
        String phone = ParamUtil.getString(req, "phone", "").trim();
        String email = ParamUtil.getString(req, "email", "").trim();
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");

        if (password == null)
            password = "";
        if (confirmPassword == null)
            confirmPassword = "";

        if (fullName.isEmpty() || username.isEmpty() || phone.isEmpty() || password.isEmpty()) {
            forwardWithError(req, resp, "Vui lòng nhập đầy đủ các trường hợp bắt buộc!");
            return;
        }
        if (!USERNAME_PATTERN.matcher(username).matches()) {
            forwardWithError(req, resp, "Tên đăng nhập phải từ 4–30 ký tự và không chứa khoảng trắng!");
            return;
        }
        if (!PHONE_PATTERN.matcher(phone).matches()) {
            forwardWithError(req, resp, "Số điện thoại không hợp lệ (bắt đầu bằng 0, gồm 10–11 chữ số)!");
            return;
        }
        if (!email.isEmpty() && !EMAIL_PATTERN.matcher(email).matches()) {
            forwardWithError(req, resp, "Định dạng email không hợp lệ!");
            return;
        }
        if (password.length() < 6) {
            forwardWithError(req, resp, "Mật khẩu phải có ít nhất 6 ký tự!");
            return;
        }
        if (!password.equals(confirmPassword)) {
            forwardWithError(req, resp, "Mật khẩu xác nhận không khớp!");
            return;
        }

        try {
            if (userDAO.existsByUsername(username)) {
                forwardWithError(req, resp, "Tên đăng nhập đã tồn tại!");
                return;
            }
            if (userDAO.existsByPhone(phone)) {
                forwardWithError(req, resp, "Số điện thoại đã tồn tại!");
                return;
            }

            if (!email.isEmpty() && userDAO.existsByEmail(email)) {
                forwardWithError(req, resp, "Email đã tồn tại!");
                return;
            }

            Role customerRole = roleDAO.findByName("CUSTOMER");
            if (customerRole == null) {
                forwardWithError(req, resp, "Lỗi cấu hình phân quyền hệ thống, vui lòng thử lại sau");
                return;
            }

            User newUser = User.builder()
                    .username(username)
                    .password(password)
                    .fullName(fullName)
                    .phone(phone)
                    .email(email.isEmpty() ? null : email)
                    .roleId(customerRole.getId())
                    .active(true)
                    .loyaltyPoints(0)
                    .build();

            userDAO.create(newUser);
            resp.sendRedirect(req.getContextPath() + "/login?register=success");
        } catch (RuntimeException e) {
            e.printStackTrace();
            forwardWithError(req, resp, "Lỗi kết nối cơ sở dữ liệu, vui lòng thử lại!");
        }
    }

    private void forwardWithError(HttpServletRequest req, HttpServletResponse resp, String errorMsg)
            throws ServletException, IOException {
        req.setAttribute("error", errorMsg);
        req.getRequestDispatcher("/views/register.jsp").forward(req, resp);
    }

    private void redirecByRole(HttpServletRequest req, HttpServletResponse resp, String roleName) throws IOException {
        String ctx = req.getContextPath();
        if ("ADMIN".equalsIgnoreCase(roleName)) {
            resp.sendRedirect(ctx + "/admin/dashboard");
        } else if ("STAFF".equalsIgnoreCase(roleName)) {
            resp.sendRedirect(ctx + "/home");
        } else {
            resp.sendRedirect(ctx + "/");
        }
    }
}
