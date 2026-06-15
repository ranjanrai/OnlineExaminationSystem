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
    <title>Student Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<div class="shell">
    <header class="topbar">
        <div class="brand">Online Examination System</div>
        <nav class="nav">
            <span>Student: <%= session.getAttribute("name") %></span>
            <a href="${pageContext.request.contextPath}/ai-study-assistant">AI Study Assistant</a>
            <a href="${pageContext.request.contextPath}/logout">Logout</a>
        </nav>
    </header>
    <main class="container">
        <h1>Student Dashboard</h1>
        <% if (request.getParameter("message") != null) { %>
            <div class="message"><%= request.getParameter("message") %></div>
        <% } %>
        <section class="panel section">
            <h2>AI Study Assistant</h2>
            <p>Get a personalized study suggestion based on your exam scores and answer history.</p>
            <a class="button" href="${pageContext.request.contextPath}/ai-study-assistant">Generate AI Advice</a>
        </section>
        <%
            int studentId = (Integer) session.getAttribute("userId");
            try (Connection con = DBConnection.getConnection()) {
        %>
        <section class="panel">
            <h2>Available Exams</h2>
            <table>
                <tr><th>Exam</th><th>Subject</th><th>Duration</th><th>Questions</th><th>Action</th></tr>
                <%
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT e.exam_id,e.title,e.subject,e.duration_minutes,COUNT(q.question_id) question_count "
                            + "FROM exams e JOIN questions q ON e.exam_id=q.exam_id "
                            + "WHERE e.status='ACTIVE' GROUP BY e.exam_id,e.title,e.subject,e.duration_minutes ORDER BY e.exam_id DESC");
                         ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                %>
                <tr>
                    <td><%= rs.getString("title") %></td>
                    <td><%= rs.getString("subject") %></td>
                    <td><%= rs.getInt("duration_minutes") %> min</td>
                    <td><%= rs.getInt("question_count") %></td>
                    <td><a class="button" href="take-exam.jsp?examId=<%= rs.getInt("exam_id") %>">Start</a></td>
                </tr>
                <%      }
                    }
                %>
            </table>
        </section>

        <section class="panel section">
            <h2>My Results</h2>
            <table>
                <tr><th>Exam</th><th>Subject</th><th>Score</th><th>Submitted</th></tr>
                <%
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT e.title,e.subject,r.score,r.total_marks,r.submitted_at FROM results r "
                            + "JOIN exams e ON r.exam_id=e.exam_id WHERE r.student_id=? ORDER BY r.submitted_at DESC")) {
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
