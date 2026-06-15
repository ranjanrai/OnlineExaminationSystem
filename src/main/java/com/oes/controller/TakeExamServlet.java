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
import java.sql.ResultSet;

@WebServlet("/submit-exam")
public class TakeExamServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!SessionUtil.requireRole(request, response, "STUDENT")) {
            return;
        }
        int studentId = (Integer) request.getSession().getAttribute("userId");
        int examId = Integer.parseInt(request.getParameter("examId"));
        int total = 0;
        int score = 0;

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement delete = con.prepareStatement(
                    "DELETE FROM answers WHERE student_id=? AND exam_id=?")) {
                delete.setInt(1, studentId);
                delete.setInt(2, examId);
                delete.executeUpdate();
            }

            try (PreparedStatement qs = con.prepareStatement(
                    "SELECT question_id, correct_option, marks FROM questions WHERE exam_id=?")) {
                qs.setInt(1, examId);
                try (ResultSet rs = qs.executeQuery()) {
                    while (rs.next()) {
                        int questionId = rs.getInt("question_id");
                        String selected = request.getParameter("q" + questionId);
                        String correct = rs.getString("correct_option");
                        int marks = rs.getInt("marks");
                        boolean correctAnswer = selected != null && selected.equalsIgnoreCase(correct);
                        total += marks;
                        if (correctAnswer) {
                            score += marks;
                        }
                        try (PreparedStatement ans = con.prepareStatement(
                                "INSERT INTO answers(student_id,exam_id,question_id,selected_option,is_correct) VALUES(?,?,?,?,?)")) {
                            ans.setInt(1, studentId);
                            ans.setInt(2, examId);
                            ans.setInt(3, questionId);
                            ans.setString(4, selected);
                            ans.setBoolean(5, correctAnswer);
                            ans.executeUpdate();
                        }
                    }
                }
            }

            try (PreparedStatement res = con.prepareStatement(
                    "INSERT INTO results(student_id,exam_id,score,total_marks) VALUES(?,?,?,?) "
                            + "ON DUPLICATE KEY UPDATE score=VALUES(score), total_marks=VALUES(total_marks), submitted_at=CURRENT_TIMESTAMP")) {
                res.setInt(1, studentId);
                res.setInt(2, examId);
                res.setInt(3, score);
                res.setInt(4, total);
                res.executeUpdate();
            }
            con.commit();
            response.sendRedirect("student.jsp?message=Exam+submitted");
        } catch (Exception ex) {
            throw new ServletException("Unable to submit exam.", ex);
        }
    }
}
