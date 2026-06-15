<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Student Registration</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/style.css">
</head>
<body>
<main class="auth">
    <section class="panel">
        <h1>Student Registration</h1>
        <form action="${pageContext.request.contextPath}/register" method="post">
            <label>Name
                <input type="text" name="name" required>
            </label>
            <label>Email
                <input type="email" name="email" required>
            </label>
            <label>Password
                <input type="password" name="password" minlength="6" required>
            </label>
            <button type="submit">Create Account</button>
        </form>
        <p><a href="login.jsp">Back to login</a></p>
    </section>
</main>
</body>
</html>
