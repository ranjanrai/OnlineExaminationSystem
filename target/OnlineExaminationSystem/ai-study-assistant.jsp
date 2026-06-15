<%@ page import="java.sql.*" %>
<%@ page import="com.oes.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (session.getAttribute("role") == null || !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>AI Study Assistant</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<div class="shell">
    <header class="topbar">
        <div class="brand">Online Examination System</div>
        <nav class="nav">
            <span>Student: <%= session.getAttribute("name") %></span>
            <a href="student.jsp">Dashboard</a>
            <a href="${pageContext.request.contextPath}/logout">Logout</a>
        </nav>
    </header>
    <main class="container">
        <h1>AI Study Assistant</h1>
        <section class="panel ai-panel">
            <div class="ai-badge">AI</div>
            <h2>Personal Study Recommendation</h2>
            <p><%= request.getAttribute("aiAdvice") %></p>
        </section>

        <section class="panel section">
            <h2>Recent Performance Data</h2>
            <table>
                <tr><th>Exam</th><th>Subject</th><th>Score</th><th>Submitted</th></tr>
                <%
                    int studentId = (Integer) session.getAttribute("userId");
                    try (Connection con = DBConnection.getConnection();
                         PreparedStatement ps = con.prepareStatement(
                                 "SELECT e.title,e.subject,r.score,r.total_marks,r.submitted_at FROM results r "
                                 + "JOIN exams e ON r.exam_id=e.exam_id WHERE r.student_id=? ORDER BY r.submitted_at DESC LIMIT 10")) {
                        ps.setInt(1, studentId);
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                %>
                <tr>
                    <td><%= rs.getString("title") %></td>
                    <td><%= rs.getString("subject") %></td>
                    <td><%= rs.getInt("score") %>/<%= rs.getInt("total_marks") %></td>
                    <td><%= rs.getTimestamp("submitted_at") %></td>
                </tr>
                <%          }
                        }
                    } catch (Exception ex) {
                %>
                <tr><td colspan="4"><%= ex.getMessage() %></td></tr>
                <% } %>
            </table>
        </section>
    </main>
</div>
</body>
</html>
