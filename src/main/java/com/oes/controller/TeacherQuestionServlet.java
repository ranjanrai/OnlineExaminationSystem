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

@WebServlet("/teacher/questions")
public class TeacherQuestionServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!SessionUtil.requireRole(request, response, "TEACHER")) {
            return;
        }
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "INSERT INTO questions(exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES(?,?,?,?,?,?,?,?)")) {
            ps.setInt(1, Integer.parseInt(request.getParameter("examId")));
            ps.setString(2, request.getParameter("question"));
            ps.setString(3, request.getParameter("optionA"));
            ps.setString(4, request.getParameter("optionB"));
            ps.setString(5, request.getParameter("optionC"));
            ps.setString(6, request.getParameter("optionD"));
            ps.setString(7, request.getParameter("correctOption"));
            ps.setInt(8, Integer.parseInt(request.getParameter("marks")));
            ps.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/teacher.jsp?message=Question+added");
        } catch (Exception ex) {
            throw new ServletException("Unable to add question.", ex);
        }
    }
}
