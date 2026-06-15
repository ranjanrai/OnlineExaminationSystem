package com.oes.controller;

import com.oes.util.DBConnection;
import com.oes.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "INSERT INTO users(name,email,password_hash,role,status) VALUES(?,?,?,?, 'ACTIVE')")) {
            ps.setString(1, request.getParameter("name"));
            ps.setString(2, request.getParameter("email"));
            ps.setString(3, PasswordUtil.hash(request.getParameter("password")));
            ps.setString(4, "STUDENT");
            ps.executeUpdate();
            response.sendRedirect("login.jsp?message=Registration+successful");
        } catch (Exception ex) {
            throw new ServletException("Unable to register student.", ex);
        }
    }
}
