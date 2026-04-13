package com.mycompany.project2;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/ApproveServlet")
public class ApproveServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");

        if (role == null || !"Admin".equals(role)) {
            res.sendRedirect("index.html");
            return;
        }

        String id     = req.getParameter("id");
        String action = req.getParameter("action");

        try (Connection con = DBConnection.getConnection()) {

            if ("approve".equals(action)) {
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE users SET status='APPROVED' WHERE id=?"
                );
                ps.setInt(1, Integer.parseInt(id));
                ps.executeUpdate();
                res.sendRedirect("approveUsers.jsp?msg=approved");

            } else if ("reject".equals(action)) {
                PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM users WHERE id=?"
                );
                ps.setInt(1, Integer.parseInt(id));
                ps.executeUpdate();
                res.sendRedirect("approveUsers.jsp?msg=rejected");

            } else {
                res.sendRedirect("approveUsers.jsp");
            }

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("approveUsers.jsp?msg=error");
        }
    }
}
