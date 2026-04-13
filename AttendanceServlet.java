package com.mycompany.project2;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/AttendanceServlet")
public class AttendanceServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");

        if (role == null || (!role.equals("Teacher") && !role.equals("Admin"))) {
            res.sendRedirect("index.html");
            return;
        }

        String course        = req.getParameter("course");
        String semester      = req.getParameter("semester");
        String attDate       = req.getParameter("att_date");
        int    totalStudents = Integer.parseInt(req.getParameter("total_students"));

        try (Connection con = DBConnection.getConnection()) {

            // Create attendance table if it doesn't exist
            con.createStatement().executeUpdate(
                "CREATE TABLE IF NOT EXISTS attendance (" +
                "  id       INT AUTO_INCREMENT PRIMARY KEY," +
                "  username VARCHAR(100) NOT NULL," +
                "  course   VARCHAR(50)," +
                "  semester INT," +
                "  att_date DATE NOT NULL," +
                "  status   CHAR(1) NOT NULL DEFAULT 'P'," +
                "  UNIQUE KEY uniq_att (username, att_date)" +
                ")"
            );

            String sql = "INSERT INTO attendance(username, course, semester, att_date, status) " +
                         "VALUES(?,?,?,?,?) ON DUPLICATE KEY UPDATE status=VALUES(status)";
            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 1; i <= totalStudents; i++) {
                String student = req.getParameter("student_" + i);
                String status  = req.getParameter("att_" + i);
                if (student == null || status == null) continue;

                ps.setString(1, student);
                ps.setString(2, course);
                ps.setInt(3, Integer.parseInt(semester));
                ps.setString(4, attDate);
                ps.setString(5, status);
                ps.addBatch();
            }
            ps.executeBatch();

            res.sendRedirect("attendance.jsp?msg=saved&course=" + course + "&semester=" + semester);

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("attendance.jsp?msg=error&course=" + course + "&semester=" + semester);
        }
    }
}
