<%@ page import="java.sql.*" %>
<%@ page import="com.oes.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (session.getAttribute("role") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<div class="shell">
    <header class="topbar">
        <div class="brand">Online Examination System</div>
        <nav class="nav">
            <span>Admin: <%= session.getAttribute("name") %></span>
            <a href="${pageContext.request.contextPath}/logout">Logout</a>
        </nav>
    </header>
    <main class="container">
        <h1>Admin Dashboard</h1>
        <% if (request.getParameter("message") != null) { %>
            <div class="message"><%= request.getParameter("message") %></div>
        <% } %>
        <%
            try (Connection con = DBConnection.getConnection()) {
                int users = 0, exams = 0, submissions = 0;
                try (Statement st = con.createStatement()) {
                    try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM users")) { if (rs.next()) users = rs.getInt(1); }
                    try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM exams")) { if (rs.next()) exams = rs.getInt(1); }
                    try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM results")) { if (rs.next()) submissions = rs.getInt(1); }
                }
        %>
        <section class="grid">
            <div class="stat">Users<strong><%= users %></strong></div>
            <div class="stat">Exams<strong><%= exams %></strong></div>
            <div class="stat">Submissions<strong><%= submissions %></strong></div>
        </section>

        <section class="grid section">
            <div class="panel">
                <h2>Create User</h2>
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <label>Name <input name="name" required></label>
                    <label>Email <input type="email" name="email" required></label>
                    <label>Password <input type="password" name="password" minlength="6" required></label>
                    <label>Role
                        <select name="role">
                            <option value="STUDENT">Student</option>
                            <option value="TEACHER">Teacher</option>
                            <option value="ADMIN">Admin</option>
                        </select>
                    </label>
                    <button type="submit">Save User</button>
                </form>
            </div>
            <div class="panel">
                <h2>Recent Results</h2>
                <table>
                    <tr><th>Student</th><th>Exam</th><th>Score</th><th>Date</th></tr>
                    <%
                        try (PreparedStatement ps = con.prepareStatement(
                                "SELECT u.name, e.title, r.score, r.total_marks, r.submitted_at "
                                + "FROM results r JOIN users u ON r.student_id=u.user_id "
                                + "JOIN exams e ON r.exam_id=e.exam_id ORDER BY r.submitted_at DESC LIMIT 8");
                             ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                    %>
                    <tr>
                        <td><%= rs.getString("name") %></td>
                        <td><%= rs.getString("title") %></td>
                        <td><%= rs.getInt("score") %>/<%= rs.getInt("total_marks") %></td>
                        <td><%= rs.getTimestamp("submitted_at") %></td>
                    </tr>
                    <%      }
                        }
                    %>
                </table>
            </div>
        </section>

        <section class="panel section">
            <h2>Users</h2>
            <table>
                <tr><th>ID</th><th>Name</th><th>Email</th><th>Role</th><th>Status</th></tr>
                <%
                    try (PreparedStatement ps = con.prepareStatement("SELECT user_id,name,email,role,status FROM users ORDER BY user_id");
                         ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                %>
                <tr>
                    <td><%= rs.getInt("user_id") %></td>
                    <td><%= rs.getString("name") %></td>
                    <td><%= rs.getString("email") %></td>
                    <td><%= rs.getString("role") %></td>
                    <td><%= rs.getString("status") %></td>
                </tr>
                <%      }
                    }
                %>
            </table>
        </section>
        <%  } catch (Exception ex) { %>
            <div class="message error"><%= ex.getMessage() %></div>
        <% } %>
    </main>
</div>
</body>
</html>
