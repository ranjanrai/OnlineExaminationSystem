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

@WebServlet("/ai-study-assistant")
public class AiStudyAssistantServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!SessionUtil.requireRole(request, response, "STUDENT")) {
            return;
        }

        int studentId = (Integer) request.getSession().getAttribute("userId");
        StringBuilder advice = new StringBuilder();

        try (Connection con = DBConnection.getConnection()) {
            int attempts = 0;
            int totalScore = 0;
            int totalMarks = 0;
            String weakestSubject = "Not enough data";
            double weakestPercent = 101.0;

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT e.subject, SUM(r.score) score, SUM(r.total_marks) total_marks, COUNT(*) attempts "
                            + "FROM results r JOIN exams e ON r.exam_id=e.exam_id "
                            + "WHERE r.student_id=? GROUP BY e.subject")) {
                ps.setInt(1, studentId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int subjectScore = rs.getInt("score");
                        int subjectMarks = rs.getInt("total_marks");
                        attempts += rs.getInt("attempts");
                        totalScore += subjectScore;
                        totalMarks += subjectMarks;
                        double percent = subjectMarks == 0 ? 0 : (subjectScore * 100.0 / subjectMarks);
                        if (percent < weakestPercent) {
                            weakestPercent = percent;
                            weakestSubject = rs.getString("subject");
                        }
                    }
                }
            }

            if (attempts == 0) {
                advice.append("Attempt one exam first. After submission, I can analyze your score, weak subject, and answer pattern.");
            } else {
                double overall = totalMarks == 0 ? 0 : totalScore * 100.0 / totalMarks;
                advice.append("Overall performance: ")
                        .append(String.format("%.1f", overall))
                        .append("%. ");

                if (overall >= 80) {
                    advice.append("You are performing strongly. Focus on timed practice and mixed-topic revision to maintain accuracy. ");
                } else if (overall >= 50) {
                    advice.append("You have a good base, but need more revision on missed concepts. Review wrong answers immediately after each test. ");
                } else {
                    advice.append("Start with fundamentals before attempting longer tests. Practice short quizzes daily and revise definitions, syntax, and examples. ");
                }

                advice.append("Your weakest subject area is ")
                        .append(weakestSubject)
                        .append(". Give this topic extra time in your next study session. ");

                int wrongAnswers = 0;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT COUNT(*) FROM answers WHERE student_id=? AND is_correct=false")) {
                    ps.setInt(1, studentId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            wrongAnswers = rs.getInt(1);
                        }
                    }
                }

                if (wrongAnswers > 0) {
                    advice.append("You have ")
                            .append(wrongAnswers)
                            .append(" incorrect answer(s). Re-attempt similar MCQs and write one-line notes for each mistake.");
                } else {
                    advice.append("No incorrect answers found yet. Try a harder exam to test deeper understanding.");
                }
            }

            request.setAttribute("aiAdvice", advice.toString());
            request.getRequestDispatcher("ai-study-assistant.jsp").forward(request, response);
        } catch (Exception ex) {
            throw new ServletException("Unable to generate AI study advice.", ex);
        }
    }
}
