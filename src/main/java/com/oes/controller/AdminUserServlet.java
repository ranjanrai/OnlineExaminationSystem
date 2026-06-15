package com.oes.controller;

import com.oes.util.DBConnection;
import com.oes.util.PasswordUtil;
import com.oes.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!SessionUtil.requireRole(request, response, "ADMIN")) {
            return;
        }
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "INSERT INTO users(name,email,password_hash,role,status) VALUES(?,?,?,?,?)")) {
            ps.setString(1, request.getParameter("name"));
            ps.setString(2, request.getParameter("email"));
            ps.setString(3, PasswordUtil.hash(request.getParameter("password")));
            ps.setString(4, request.getParameter("role"));
            ps.setString(5, "ACTIVE");
            ps.executeUpdate();
            response.sendRedirect(request.getContextPath() + "/admin.jsp?message=User+created");
        } catch (Exception ex) {
            throw new ServletException("Unable to create user.", ex);
        }
    }
}
