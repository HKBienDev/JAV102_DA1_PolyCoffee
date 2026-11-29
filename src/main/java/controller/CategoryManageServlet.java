package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import DAO.CategoryDAO;
import entity.Category;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.ParamUtil;

@WebServlet({ "/category-manage", "/admin/category-manage" })
public class CategoryManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 1. Đọc thông báo từ Session (sau khi Redirect) rồi xóa
        HttpSession session = req.getSession(false);
        if (session != null) {
            Object msg = session.getAttribute("flashMessage");
            Object err = session.getAttribute("flashError");
            if (msg != null) {
                req.setAttribute("message", msg);
                session.removeAttribute("flashMessage");
            }
            if (err != null) {
                req.setAttribute("error", err);
                session.removeAttribute("flashError");
            }
        }

        try {
            // 2. Nếu bấm nút "Sửa" ở 1 dòng (?action=edit&id=...)
            String action = ParamUtil.getString(req, "action", "");
            if ("edit".equals(action)) {
                int id = ParamUtil.getInt(req, "id", 0);
                Category category = categoryDAO.findById(id);
                if (category != null) {
                    req.setAttribute("form", category);
                } else {
                    req.setAttribute("error", "Không tìm thấy danh mục #" + id);
                }
            }

            // 3. Tải danh sách danh mục
            loadPageData(req);
        } catch (RuntimeException e) {
            e.printStackTrace();
            req.setAttribute("error", "Lỗi tải danh sách danh mục: " + e.getMessage());
        }

        req.getRequestDispatcher("/views/category-manage.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ParamUtil.getString(req, "action", "");

        try {
            switch (action) {
                case "create" -> handleCreate(req, resp);
                case "update" -> handleUpdate(req, resp);
                case "toggle-active" -> handleToggleActive(req, resp);
                case "delete" -> handleDelete(req, resp);
                default -> resp.sendRedirect(getBaseUrl(req));
            }
        } catch (RuntimeException e) {
            e.printStackTrace();
            setFlashError(req, "Thao tác thất bại: " + e.getMessage());
            resp.sendRedirect(getBaseUrl(req));
        }
    }

    // 1. THÊM DANH MỤC MỚI
    private void handleCreate(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String name = ParamUtil.getString(req, "name", "");
        String description = ParamUtil.getString(req, "description", "");
        boolean active = ParamUtil.getBoolean(req, "active", false);

        Category formCategory = Category.builder()
                .name(name)
                .description(description)
                .active(active)
                .build();

        String error = null;
        if (name.isEmpty()) {
            error = "Tên danh mục không được để trống!";
        } else if (categoryDAO.existsByName(name)) {
            error = "Danh mục '" + name + "' đã tồn tại!";
        }

        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("form", formCategory);
            loadPageData(req);
            req.getRequestDispatcher("/views/category-manage.jsp").forward(req, resp);
            return;
        }

        categoryDAO.create(formCategory);
        setFlashMessage(req, "Đã thêm danh mục '" + name + "' thành công!");
        resp.sendRedirect(getBaseUrl(req));
    }

    // 2. SỬA DANH MỤC
    private void handleUpdate(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "id", 0);
        Category existing = categoryDAO.findById(id);
        if (existing == null) {
            setFlashError(req, "Vui lòng chọn một danh mục cần sửa!");
            resp.sendRedirect(getBaseUrl(req));
            return;
        }

        String name = ParamUtil.getString(req, "name", "");
        String description = ParamUtil.getString(req, "description", "");
        boolean active = ParamUtil.getBoolean(req, "active", false);

        Category updatedCategory = Category.builder()
                .id(id)
                .name(name)
                .description(description)
                .active(active)
                .build();

        String error = null;
        if (name.isEmpty()) {
            error = "Tên danh mục không được để trống!";
        } else if (categoryDAO.existsByNameExcludeId(name, id)) {
            error = "Tên danh mục '" + name + "' đã trùng với danh mục khác!";
        }

        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("form", updatedCategory);
            loadPageData(req);
            req.getRequestDispatcher("/views/category-manage.jsp").forward(req, resp);
            return;
        }

        categoryDAO.update(updatedCategory);
        setFlashMessage(req, "Đã cập nhật danh mục #" + id + " thành công!");
        resp.sendRedirect(getBaseUrl(req));
    }

    // 3. ẨN / HIỆN NHANH DANH MỤC (XÓA MỀM)
    private void handleToggleActive(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = ParamUtil.getInt(req, "id", 0);
        Category existing = categoryDAO.findById(id);
        if (existing == null) {
            setFlashError(req, "Không tìm thấy danh mục!");
            resp.sendRedirect(getBaseUrl(req));
            return;
        }

        boolean nextStatus = !existing.isActive();
        categoryDAO.updateActive(id, nextStatus);
        String label = nextStatus ? "hiển thị lại" : "ẩn";
        setFlashMessage(req, "Đã " + label + " danh mục '" + existing.getName() + "'!");
        resp.sendRedirect(getBaseUrl(req));
    }

    // 4. XÓA DANH MỤC
    private void handleDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = ParamUtil.getInt(req, "id", 0);
        Category existing = categoryDAO.findById(id);
        if (existing == null) {
            setFlashError(req, "Không tìm thấy danh mục cần xóa!");
            resp.sendRedirect(getBaseUrl(req));
            return;
        }

        try {
            categoryDAO.delete(id);
            setFlashMessage(req, "Đã xóa danh mục '" + existing.getName() + "'!");
        } catch (RuntimeException e) {
            // Bắt lỗi khóa ngoại khi danh mục đang chứa sản phẩm
            setFlashError(req,
                    "Không thể xóa vì danh mục này đang có sản phẩm bên trong. Vui lòng dùng nút Ẩn danh mục!");
        }
        resp.sendRedirect(getBaseUrl(req));
    }

    // Tải danh sách & lọc tìm kiếm ngay trên RAM (không cần sửa CategoryDAO)
    private void loadPageData(HttpServletRequest req) {
        List<Category> allCategories = categoryDAO.findAll();
        String keyword = ParamUtil.getString(req, "keyword", "");

        if (keyword.isEmpty()) {
            req.setAttribute("categories", allCategories);
            return;
        }

        String kw = keyword.toLowerCase();
        List<Category> filtered = new ArrayList<>();
        for (Category c : allCategories) {
            boolean matchName = c.getName() != null && c.getName().toLowerCase().contains(kw);
            boolean matchDesc = c.getDescription() != null && c.getDescription().toLowerCase().contains(kw);
            if (matchName || matchDesc) {
                filtered.add(c);
            }
        }
        req.setAttribute("categories", filtered);
    }

    private String getBaseUrl(HttpServletRequest req) {
        return req.getContextPath() + req.getServletPath();
    }

    private void setFlashMessage(HttpServletRequest req, String message) {
        req.getSession(true).setAttribute("flashMessage", message);
    }

    private void setFlashError(HttpServletRequest req, String error) {
        req.getSession(true).setAttribute("flashError", error);
    }
}
