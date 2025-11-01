<%-- 
    Document   : login
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<!DOCTYPE html>
<html lang="en">

    <head>
        <meta charset="UTF-8">
        <title>Login</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="http://localhost:8080/4MusicApp/asset/css/loginstyle.css"/>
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

    <body>
        <!-- HEADER -->


        <!-- N?I DUNG CHÍNH -->
        <main class="form-login">
            <div class="logo">
                <div>
                    <a href="#"><img src="img/4logo.png" alt="Logo" width="200"></a>
                </div>

                <div class="caption">
                    <p>
                        <span>Login to</span><br>
                        <span>explore your favorite songs</span>
                    </p>
                </div>

                <form method="post" action="login">
                    <%-- CODE ?? HI?N TH? L?I --%>
                    <%
                        String error = (String) request.getAttribute("errorMessage");
                        if (error != null) {
                    %>
                    <div style="color: red; text-align: center; margin-bottom: 15px;">
                        <%= error%>
                    </div>
                    <%
                        }
                    %>
                    <div class="form-floating mb-3">
                        <input type="text" class="form-control" name="username" id="floatingInput" required>
                        <label for="floatingInput">Username</label>
                    </div>

                    <div class="form-floating mb-3">
                        <input type="password" class="form-control" name="password" id="floatingPassword" required>
                        <label for="floatingPassword">Password</label>
                    </div>

                    <button class="w-100 btn btn-lg btn-success rounded-pill" type="submit">
                        Login here
                    </button>

                    <p class="suggest-sign-in">
                        Don't have an account? -> click <a href="confirm">here</a> to sign in
                    </p>
                </form>
            </div>
        </main>
        <!-- JS -->
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.0.2/dist/js/bootstrap.bundle.min.js"></script>

    </body>

</html>