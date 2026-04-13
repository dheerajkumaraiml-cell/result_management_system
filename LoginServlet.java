package com.mycompany.project2;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        res.setContentType("text/html;charset=UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String role     = req.getParameter("role");

        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM users WHERE username=? AND password=? AND role=?"
            );
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, role);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String status = rs.getString("status");

                if ("PENDING".equalsIgnoreCase(status)) {
                    res.sendRedirect("index.html?msg=pending");
                    return;
                }

                // Valid login — create session
                HttpSession session = req.getSession();
                session.setAttribute("username", username);
                session.setAttribute("role", role);
                session.setMaxInactiveInterval(1800); // 30 min

                res.sendRedirect("dashboard.jsp");

            } else {
                res.sendRedirect("index.html?msg=invalid");
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("index.html?msg=error");
        }
    }
}
