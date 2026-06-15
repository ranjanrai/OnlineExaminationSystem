package com.oes.controller;

import com.oes.util.DBConnection;
import com.oes.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/teacher/exams")
public class TeacherExamServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!SessionUtil.requireRole(request, response, "TEACHER")) {
            return;
        }
        int teacherId = (Integer) request.getSession().getAttribute("userId");
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "INSERT INTO exams(title,subject,duration_minutes,total_marks,created_by,status) VALUES(?,?,?,?,?,'ACTIVE')")) {
            ps.setString(1, request.getParameter("title"));
            ps.setString(2, request.getParameter("subject"));
            ps.setInt(3, Integer.parseInt(request.getParameter("duration")));
            ps.setInt(4, Integer.parseInt(request.getParameter("marks")));
            ps.setInt(5, teacherId);
            ps.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/teacher.jsp?message=Exam+created");
        } catch (Exception ex) {
            throw new ServletException("Unable to create exam.", ex);
        }
    }
}
