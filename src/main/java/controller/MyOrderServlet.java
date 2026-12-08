package controller;

import java.io.IOException;
import java.util.List;

import DAO.OrderDAO;
import entity.Order;
import entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import utils.AuthUtil;

@WebServlet("/my-orders")
public class MyOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User currentUser = AuthUtil.getUser(req);
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        List<Order> orders = orderDAO.findByCustomerId(currentUser.getId());
        req.setAttribute("orders", orders);
        req.getRequestDispatcher("/views/my-orders.jsp").forward(req, resp);
    }
}