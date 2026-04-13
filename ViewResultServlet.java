package com.mycompany.project2;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/ViewResultServlet")
public class ViewResultServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession session = req.getSession();
        String role       = (String) session.getAttribute("role");
        String loggedUser = (String) session.getAttribute("username");

        if (role == null) {
            res.sendRedirect("index.html");
            return;
        }

        String searchKey = req.getParameter("searchKey");
        String selCourse = req.getParameter("course");
        String selSem    = req.getParameter("semester");

        List<Map<String, Object>> studentList = new ArrayList<>();

        try (Connection con = DBConnection.getConnection()) {

            StringBuilder sql = new StringBuilder("SELECT * FROM marks WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if ("Student".equals(role)) {
                sql.append(" AND LOWER(username) = LOWER(?)");
                params.add(loggedUser);
            } else {
                if (selCourse != null && !selCourse.trim().isEmpty()) {
                    sql.append(" AND LOWER(course) = LOWER(?)");
                    params.add(selCourse.trim());
                }
                if (selSem != null && !selSem.trim().isEmpty()) {
                    sql.append(" AND semester = ?");
                    params.add(selSem.trim());
                }
                if (searchKey != null && !searchKey.trim().isEmpty()) {
                    sql.append(" AND (LOWER(username) LIKE LOWER(?) OR LOWER(subject) LIKE LOWER(?))");
                    params.add("%" + searchKey.trim() + "%");
                    params.add("%" + searchKey.trim() + "%");
                }
            }

            sql.append(" ORDER BY username, subject");

            PreparedStatement ps = con.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("username", rs.getString("username"));
                row.put("subject",  rs.getString("subject"));
                row.put("course",   rs.getString("course"));
                row.put("semester", rs.getString("semester"));
                row.put("att",  rs.getDouble("attendance_marks"));
                row.put("st",   rs.getDouble("surprise_test"));
                row.put("mst",  rs.getDouble("mst_marks"));
                row.put("asn",  rs.getDouble("assignment_marks"));
                row.put("prj",  rs.getDouble("research_project"));
                row.put("fin",  rs.getDouble("final_exam"));
                row.put("total", rs.getDouble("total_percentage"));
                row.put("grade", rs.getString("grade"));
                studentList.add(row);
            }

            req.setAttribute("studentList", studentList);

            try {
                req.getRequestDispatcher("viewResult.jsp").forward(req, res);
            } catch (Exception e) {
                e.printStackTrace();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
