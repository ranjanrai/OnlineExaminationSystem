<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login - Online Examination System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<main class="auth">
    <section class="panel">
        <h1>Online Examination System</h1>
        <% if (request.getParameter("message") != null) { %>
            <div class="message"><%= request.getParameter("message") %></div>
        <% } %>
        <% if (request.getParameter("error") != null) { %>
            <div class="message error"><%= request.getParameter("error") %></div>
        <% } %>
        <form action="${pageContext.request.contextPath}/login" method="post">
            <label>Email
                <input type="email" name="email" required>
            </label>
            <label>Password
                <input type="password" name="password" required>
            </label>
            <button type="submit">Login</button>
        </form>
        <p>New student? <a href="register.jsp">Register here</a></p>
        <p>Demo: admin@oes.local / teacher@oes.local / student@oes.local, password 123456</p>
    </section>
</main>
</body>
</html>
