<%@ page import="java.sql.*" %>
<%@ page import="com.oes.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (session.getAttribute("role") == null || !"TEACHER".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Teacher Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<div class="shell">
    <header class="topbar">
        <div class="brand">Online Examination System</div>
        <nav class="nav">
            <span>Teacher: <%= session.getAttribute("name") %></span>
            <a href="${pageContext.request.contextPath}/logout">Logout</a>
        </nav>
    </header>
    <main class="container">
        <h1>Teacher Dashboard</h1>
        <% if (request.getParameter("message") != null) { %>
            <div class="message"><%= request.getParameter("message") %></div>
        <% } %>
        <%
            int teacherId = (Integer) session.getAttribute("userId");
            try (Connection con = DBConnection.getConnection()) {
        %>
        <section class="grid">
            <div class="panel">
                <h2>Create Exam</h2>
                <form action="${pageContext.request.contextPath}/teacher/exams" method="post">
                    <label>Title <input name="title" required></label>
                    <label>Subject <input name="subject" required></label>
                    <label>Duration Minutes <input type="number" name="duration" min="1" value="30" required></label>
                    <label>Total Marks <input type="number" name="marks" min="1" value="10" required></label>
                    <button type="submit">Create Exam</button>
                </form>
            </div>
            <div class="panel">
                <h2>Add Question</h2>
                <form action="${pageContext.request.contextPath}/teacher/questions" method="post">
                    <label>Exam
                        <select name="examId" required>
                            <%
                                try (PreparedStatement ps = con.prepareStatement("SELECT exam_id,title FROM exams WHERE created_by=? ORDER BY exam_id DESC")) {
                                    ps.setInt(1, teacherId);
                                    try (ResultSet rs = ps.executeQuery()) {
                                        while (rs.next()) {
                            %>
                            <option value="<%= rs.getInt("exam_id") %>"><%= rs.getString("title") %></option>
                            <%          }
                                    }
                                }
                            %>
                        </select>
                    </label>
                    <label>Question <textarea name="question" required></textarea></label>
                    <label>Option A <input name="optionA" required></label>
                    <label>Option B <input name="optionB" required></label>
                    <label>Option C <input name="optionC" required></label>
                    <label>Option D <input name="optionD" required></label>
                    <label>Correct Option
                        <select name="correctOption">
                            <option>A</option><option>B</option><option>C</option><option>D</option>
                        </select>
                    </label>
                    <label>Marks <input type="number" name="marks" min="1" value="1" required></label>
                    <button type="submit">Add Question</button>
                </form>
            </div>
        </section>

        <section class="panel section">
            <h2>My Exams</h2>
            <table>
                <tr><th>ID</th><th>Title</th><th>Subject</th><th>Duration</th><th>Questions</th></tr>
                <%
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT e.exam_id,e.title,e.subject,e.duration_minutes,COUNT(q.question_id) question_count "
                            + "FROM exams e LEFT JOIN questions q ON e.exam_id=q.exam_id "
                            + "WHERE e.created_by=? GROUP BY e.exam_id,e.title,e.subject,e.duration_minutes ORDER BY e.exam_id DESC")) {
                        ps.setInt(1, teacherId);
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                %>
                <tr>
                    <td><%= rs.getInt("exam_id") %></td>
                    <td><%= rs.getString("title") %></td>
                    <td><%= rs.getString("subject") %></td>
                    <td><%= rs.getInt("duration_minutes") %> min</td>
                    <td><%= rs.getInt("question_count") %></td>
                </tr>
                <%          }
                        }
                    }
                %>
            </table>
        </section>

        <section class="panel section">
            <h2>Student Performance</h2>
            <table>
                <tr><th>Student</th><th>Exam</th><th>Score</th><th>Submitted</th></tr>
                <%
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT u.name,e.title,r.score,r.total_marks,r.submitted_at FROM results r "
                            + "JOIN users u ON r.student_id=u.user_id JOIN exams e ON r.exam_id=e.exam_id "
                            + "WHERE e.created_by=? ORDER BY r.submitted_at DESC")) {
                        ps.setInt(1, teacherId);
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                %>
                <tr>
                    <td><%= rs.getString("name") %></td>
                    <td><%= rs.getString("title") %></td>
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
