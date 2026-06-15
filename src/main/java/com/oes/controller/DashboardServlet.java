package com.oes.controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("role") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        String role = String.valueOf(session.getAttribute("role"));
        if ("ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect("admin.jsp");
        } else if ("TEACHER".equalsIgnoreCase(role)) {
            response.sendRedirect("teacher.jsp");
        } else {
            response.sendRedirect("student.jsp");
        }
    }
}
