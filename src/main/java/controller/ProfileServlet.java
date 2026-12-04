package controller;

import DAO.UserDAO;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        User freshUser = userDAO.findById(currentUser.getId());
        req.setAttribute("user", freshUser != null ? freshUser : currentUser);
        req.getRequestDispatcher("/views/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        if ("update-info".equals(action)) {
            handleUpdateInfo(req, session, currentUser);
        } else if ("change-password".equals(action)) {
            handleChangePassword(req, session, currentUser);
        } else {
            session.setAttribute("flashError", "Hành động không hợp lệ.");
        }

        resp.sendRedirect(req.getContextPath() + "/profile");
    }

    private void handleUpdateInfo(HttpServletRequest req, HttpSession session, User currentUser) {
        String fullName = req.getParameter("fullName") != null ? req.getParameter("fullName").trim() : "";
        String phone = req.getParameter("phone") != null ? req.getParameter("phone").trim() : "";
        String email = req.getParameter("email") != null ? req.getParameter("email").trim() : "";

        if (fullName.isEmpty()) {
            session.setAttribute("flashError", "Họ tên không được để trống.");
            return;
        }
        if (!phone.matches("^0\\d{9}$")) {
            session.setAttribute("flashError", "Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.");
            return;
        }
        if (!email.matches("^[\\w.-]+@[\\w.-]+\\.[a-zA-Z]{2,}$")) {
            session.setAttribute("flashError", "Email không đúng định dạng.");
            return;
        }

        User updated = userDAO.findById(currentUser.getId());
        updated.setFullName(fullName);
        updated.setPhone(phone);
        updated.setEmail(email);

        if (userDAO.updateProfile(updated)) {
            session.setAttribute("user", updated);
            session.setAttribute("flashMessage", "Cập nhật thông tin cá nhân thành công!");
        } else {
            session.setAttribute("flashError", "Cập nhật thất bại, vui lòng thử lại.");
        }
    }

    private void handleChangePassword(HttpServletRequest req, HttpSession session, User currentUser) {
        String oldPass = req.getParameter("oldPassword");
        String newPass = req.getParameter("newPassword");
        String confirmPass = req.getParameter("confirmPassword");

        User dbUser = userDAO.findById(currentUser.getId());
        if (dbUser == null || oldPass == null || !oldPass.equals(dbUser.getPassword())) {
            session.setAttribute("flashError", "Mật khẩu hiện tại không chính xác.");
            return;
        }
        if (newPass == null || newPass.length() < 6) {
            session.setAttribute("flashError", "Mật khẩu mới phải có ít nhất 6 ký tự.");
            return;
        }
        if (!newPass.equals(confirmPass)) {
            session.setAttribute("flashError", "Xác nhận mật khẩu mới không khớp.");
            return;
        }

        if (userDAO.updatePassword(currentUser.getId(), newPass) > 0){
            dbUser.setPassword(newPass);
            session.setAttribute("user", dbUser);
            session.setAttribute("flashMessage", "Đổi mật khẩu thành công!");
        } else {
            session.setAttribute("flashError", "Đổi mật khẩu thất bại, vui lòng thử lại.");
        }
    }
}