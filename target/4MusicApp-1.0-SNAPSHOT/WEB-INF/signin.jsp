<%-- 
    Document   : signin
    Created on : Jun 24, 2025, 3:23:43 PM
    Author     : Group 4 - SE1902
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">

    <head>
        <meta charset="UTF-8">
        <title>Signin</title>



        <link href="CSS/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="http://localhost:8080/4MusicApp/asset/loginstyle.css"/>
        <style>
            html, body {
                height: 100%;
                margin: 0;
            }
            body {
                display: flex;
                flex-direction: column;
            }
            main {
                flex: 1;
            }
        </style>


    </head>

</head>
<%
    String role = (String) request.getAttribute("role");
    // Kiểm tra null để phòng ngừa nếu người dùng truy cập trực tiếp
    if (role == null) {
        // Có thể lấy lại từ parameter nếu cần, hoặc chuyển hướng
        // Dựa vào logic Servlet đã sửa, dòng này không cần thiết lắm
        role = request.getParameter("role");
    }
%>
<body>
    <div id="header"></div>
    <main class="form-login">
        <div class="logo">
            <div> <a href="#">
                    <img src="img/4logo.png" alt="logo" width="200">
                </a> </div>

            <div class="caption" id="roleGreeting" >
                <p>
                </p>
            </div>

            <form method="post" action="signin">
                <%-- CODE ĐỂ HIỂN THỊ LỖI --%>
                <%
                    // Lấy thông báo lỗi từ request attribute
                    String error = (String) request.getAttribute("error");
                    // Kiểm tra nếu có lỗi, thì hiển thị nó
                    if (error != null) {
                %>
                <div style="color: red; text-align: center; margin-bottom: 15px;">
                    <%= error%>
                </div>
                <%
                    }
                %>
                <input type="hidden" name="role" value="<%= role != null ? role : ""%>" />
                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id = "floatingInput" name="email" required>
                    <label for="floatingInput">Email</label>
                </div>
                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id= "floatingInput" name="name" required>
                    <label for="floatingInput">Name</label>
                </div>
                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id= "floatingInput" name="username" required>
                    <label for="floatingInput">Username</label>
                </div>
                <div class="form-floating mb-3">
                    <input type="password" class="form-control" name="password" id="floatingPassword" required>
                    <label for="floatingPassword">Password</label>
                </div>

                <button class="w-100 btn btn-lg btn-success rounded-pill" type="submit">Sign in now (⁠・⁠∀⁠・⁠)</button>
                <p class="suggest-sign-in">Already have an account??? -> click <a href="login">here</a> to login in
                </p>
            </form>
        </div>
    </main>
</body>

<!-- FOOTER -->
<div id="footer"></div>

<!-- JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.0.2/dist/js/bootstrap.bundle.min.js"></script>

<!-- Nhúng HEADER -->


<!-- Nhúng FOOTER -->

</body>

</html>