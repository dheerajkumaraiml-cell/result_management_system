package com.mycompany.project2;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/UploadMarksServlet")
public class UploadMarksServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");

        if (role == null || (!role.equals("Teacher") && !role.equals("Admin"))) {
            res.sendRedirect("index.html");
            return;
        }

        int    totalStudents = Integer.parseInt(req.getParameter("total_students"));
        String subject       = req.getParameter("subject");
        String course        = req.getParameter("course");
        String semester      = req.getParameter("semester");

        try (Connection con = DBConnection.getConnection()) {

            String sql = "INSERT INTO marks " +
                "(username, subject, course, semester, attendance_marks, surprise_test, " +
                " mst_marks, assignment_marks, research_project, final_exam, total_percentage, grade) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) " +
                "ON DUPLICATE KEY UPDATE " +
                "attendance_marks=VALUES(attendance_marks), surprise_test=VALUES(surprise_test), " +
                "mst_marks=VALUES(mst_marks), assignment_marks=VALUES(assignment_marks), " +
                "research_project=VALUES(research_project), final_exam=VALUES(final_exam), " +
                "total_percentage=VALUES(total_percentage), grade=VALUES(grade)";

            PreparedStatement ps = con.prepareStatement(sql);

            for (int i = 0; i < totalStudents; i++) {
                String student = req.getParameter("student_" + i);
                double att = Double.parseDouble(req.getParameter("att_" + i));
                double st  = Double.parseDouble(req.getParameter("st_"  + i));
                double mst = Double.parseDouble(req.getParameter("mst_" + i));
                double asn = Double.parseDouble(req.getParameter("asn_" + i));
                double prj = Double.parseDouble(req.getParameter("prj_" + i));
                double fin = Double.parseDouble(req.getParameter("fin_" + i));

                // Weighted calculation using JavaBean-style MarksBean logic
                MarksBean bean = new MarksBean(att, st, mst, asn, prj, fin);
                double finalScore = bean.getTotalPercentage();
                String grade      = bean.getGrade();

                ps.setString(1, student);
                ps.setString(2, subject);
                ps.setString(3, course);
                ps.setInt(4, Integer.parseInt(semester));
                ps.setDouble(5, att);
                ps.setDouble(6, st);
                ps.setDouble(7, mst);
                ps.setDouble(8, asn);
                ps.setDouble(9, prj);
                ps.setDouble(10, fin);
                ps.setDouble(11, finalScore);
                ps.setString(12, grade);

                ps.addBatch();
            }

            ps.executeBatch();
            res.sendRedirect("uploadMarks.jsp?msg=success");

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("uploadMarks.jsp?msg=error");
        }
    }
}
