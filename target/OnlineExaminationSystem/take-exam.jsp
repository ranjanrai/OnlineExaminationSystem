<%@ page import="java.sql.*" %>
<%@ page import="com.oes.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (session.getAttribute("role") == null || !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    String examIdParam = request.getParameter("examId");
    if (examIdParam == null) {
        response.sendRedirect("student.jsp");
        return;
    }
    int examId = Integer.parseInt(examIdParam);
%>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Take Exam</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<div class="shell">
    <header class="topbar">
        <div class="brand">Online Examination System</div>
        <nav class="nav">
            <a href="student.jsp">Dashboard</a>
            <a href="${pageContext.request.contextPath}/logout">Logout</a>
        </nav>
    </header>
    <main class="container">
        <%
            try (Connection con = DBConnection.getConnection();
                 PreparedStatement examPs = con.prepareStatement("SELECT title,subject,duration_minutes FROM exams WHERE exam_id=?")) {
                examPs.setInt(1, examId);
                try (ResultSet examRs = examPs.executeQuery()) {
                    if (!examRs.next()) {
        %>
        <div class="message error">Exam not found.</div>
        <%
                    } else {
        %>
        <h1><%= examRs.getString("title") %></h1>
        <p><strong>Subject:</strong> <%= examRs.getString("subject") %> |
           <strong>Duration:</strong> <%= examRs.getInt("duration_minutes") %> minutes</p>
        <div class="timer-bar">
            <span>Time Remaining</span>
            <strong id="examTimer" data-minutes="<%= examRs.getInt("duration_minutes") %>">--:--</strong>
        </div>
        <form id="examForm" action="${pageContext.request.contextPath}/submit-exam" method="post" class="panel">
            <input type="hidden" name="examId" value="<%= examId %>">
            <%
                try (PreparedStatement qPs = con.prepareStatement("SELECT * FROM questions WHERE exam_id=? ORDER BY question_id")) {
                    qPs.setInt(1, examId);
                    try (ResultSet qRs = qPs.executeQuery()) {
                        int number = 1;
                        while (qRs.next()) {
                            int questionId = qRs.getInt("question_id");
            %>
            <div class="question">
                <h3><%= number++ %>. <%= qRs.getString("question_text") %></h3>
                <div class="options">
                    <label><input type="radio" name="q<%= questionId %>" value="A" required> A. <%= qRs.getString("option_a") %></label>
                    <label><input type="radio" name="q<%= questionId %>" value="B"> B. <%= qRs.getString("option_b") %></label>
                    <label><input type="radio" name="q<%= questionId %>" value="C"> C. <%= qRs.getString("option_c") %></label>
                    <label><input type="radio" name="q<%= questionId %>" value="D"> D. <%= qRs.getString("option_d") %></label>
                </div>
            </div>
            <%          }
                    }
                }
            %>
            <button type="submit">Submit Exam</button>
        </form>
        <%
                    }
                }
            } catch (Exception ex) {
        %>
        <div class="message error"><%= ex.getMessage() %></div>
        <% } %>
    </main>
</div>
<script>
    (function () {
        const timer = document.getElementById("examTimer");
        const form = document.getElementById("examForm");
        if (!timer || !form) {
            return;
        }

        let remainingSeconds = parseInt(timer.dataset.minutes, 10) * 60;
        let submitted = false;

        function renderTimer() {
            const minutes = Math.floor(remainingSeconds / 60);
            const seconds = remainingSeconds % 60;
            timer.textContent = String(minutes).padStart(2, "0") + ":" + String(seconds).padStart(2, "0");

            if (remainingSeconds <= 60) {
                timer.classList.add("timer-danger");
            }

            if (remainingSeconds <= 0) {
                if (!submitted) {
                    submitted = true;
                    form.submit();
                }
                return;
            }

            remainingSeconds -= 1;
            window.setTimeout(renderTimer, 1000);
        }

        form.addEventListener("submit", function () {
            submitted = true;
        });

        renderTimer();
    }());
</script>
</body>
</html>
