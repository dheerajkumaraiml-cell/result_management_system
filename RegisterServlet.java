package com.mycompany.project2;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.sql.*;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
    throws java.io.IOException {

        String username = req.getParameter("username");
        String email    = req.getParameter("email");
        String password = req.getParameter("password");
        String role     = req.getParameter("role");

        // Teachers auto-approved, Students need admin approval
        String status = "Teacher".equals(role) ? "APPROVED" : "PENDING";

        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO users(username, email, password, role, status) VALUES(?,?,?,?,?)"
            );
            ps.setString(1, username);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setString(4, role);
            ps.setString(5, status);

            ps.executeUpdate();
            con.close();

            if ("PENDING".equals(status)) {
                res.sendRedirect("index.html?msg=registered&tab=login");
            } else {
                res.sendRedirect("index.html?msg=success&tab=login");
            }

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("index.html?msg=error");
        }
    }
}
