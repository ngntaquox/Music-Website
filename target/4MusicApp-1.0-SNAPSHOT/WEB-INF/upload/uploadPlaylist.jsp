<%-- 
    Document   : AlbumList
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
    <head>
        <title>Upload Playlist</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
        <style>
            body {
                background-color: #121212;
            }

            .playlist-form-container {
                max-width: 500px;
                margin: 60px auto;
                padding: 30px;
                background-color: #1e1e1e;
                border-radius: 12px;
                box-shadow: 0 0 20px rgba(0,0,0,0.4);
            }

            h2 {
                text-align: center;
                font-weight: bold;
                margin-bottom: 25px;
                color: #ffffff;
            }

            label, .form-label, .btn, .alert, .form-control, .form-control::placeholder {
                color: #ffffff;
            }

            .form-control {
                background-color: #2c2c2c;
                border: 1px solid #444;
            }

            .form-control:focus {
                background-color: #2c2c2c;
                color: #fff;
                border-color: #86b7fe;
                box-shadow: 0 0 0 0.2rem rgba(13,110,253,.25);
            }

            .btn-primary {
                background-color: #0d6efd;
                border: none;
            }

            .btn-secondary {
                background-color: #6c757d;
                border: none;
            }

            .btn:hover {
                opacity: 0.9;
            }

            .alert-custom {
                font-size: 0.95rem;
                margin-top: -10px;
                margin-bottom: 15px;
            }
        </style>
    </head>
    <body>
        <div class="playlist-form-container">
            <h2>🎵 Thêm Playlist Mới</h2>
            <form action="user" method="post">
                <input type="hidden" name="action" value="add"/>
                <input type="hidden" name="id" value="${id}" />

                <div class="mb-3">
                    <label for="playlist" class="form-label">Tên Playlist</label>
                    <input type="text" class="form-control" id="playlist" name="playlist" placeholder="Nhập tên playlist..." required>
                </div>

                <c:if test="${not empty error}">
                    <div class="alert alert-danger alert-custom" role="alert">
                        ${error}
                    </div>
                </c:if>

                <div class="d-flex justify-content-between">
                    <button type="submit" class="btn btn-primary">Tạo Playlist</button>
                    <a href="user?view=list&id=${id}" class="btn btn-secondary">Quay lại</a>
                </div>
            </form>
        </div>
    </body>
</html>
