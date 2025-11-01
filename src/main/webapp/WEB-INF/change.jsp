<%--
    Document   : editProfileModal.jsp
    Created on : Jul 6, 2025
    Author     : Nguyen Trung Kien - CE190036 (Upgraded by Gemini)
--%>

<%@page import="model.Artists"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <title>Edit Profile</title>
        <%-- Giả sử trang gốc đã có Bootstrap --%>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <style>
            /* --- CSS cho Nút Mở Modal (Để demo) --- */
            body {
                background-color: #121212;
                font-family: 'Segoe UI', sans-serif;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
            }
            .gap-button {
                display: flex;
                gap: 20px;

            }
            .open-modal-btn {
                background: #1DB954;
                color: white;
                border: none;
                padding: 15px 30px;
                border-radius: 500px;
                font-size: 1.2rem;
                font-weight: bold;
                cursor: pointer;
                transition: transform 0.2s, background-color 0.2s;

            }

            .open-modal-btn:hover {
                background-color: #1ed760;
                transform: scale(1.05);
            }

            /* --- CSS cho Modal --- */
            .profile-modal {
                display: none; /* Ẩn mặc định */
                position: fixed;
                z-index: 1000;
                left: 0;
                top: 0;
                width: 100%;
                height: 100%;
                overflow: auto;
                background-color: rgba(0,0,0,0.7);
                justify-content: center;
                align-items: center;
            }

            .modal-content {
                position: relative;
                background-color: #282828;
                padding: 32px;
                border-radius: 8px;
                box-shadow: 0 8px 24px rgba(0,0,0,0.5);
                width: 520px;
                max-width: 90%;
                display: flex;
                flex-direction: column;
                align-items: center;
                gap: 24px; /* Khoảng cách giữa các phần tử */
                animation: fadeIn 0.3s ease-out;
            }

            @keyframes fadeIn {
                from {
                    opacity: 0;
                    transform: scale(0.95);
                }
                to {
                    opacity: 1;
                    transform: scale(1);
                }
            }

            .modal-header {
                width: 100%;
                display: flex;
                justify-content: space-between;
                align-items: center;
                color: #fff;
            }

            .modal-header h2 {
                margin: 0;
                font-size: 1.5rem;
                font-weight: 700;
            }

            .close-button {
                color: #aaa;
                font-size: 28px;
                font-weight: bold;
                cursor: pointer;
                transition: color 0.2s;
            }

            .close-button:hover,
            .close-button:focus {
                color: #fff;
            }

            .details-form {
                display: flex;
                align-items: center;
                gap: 24px;
                width: 100%;
            }

            .avatar-uploader {
                position: relative;
                width: 180px;
                height: 180px;
                flex-shrink: 0; /* Ngăn co lại khi không đủ chỗ */
            }

            .avatar-uploader .avatar-preview {
                width: 100%;
                height: 100%;
                border-radius: 50%;
                background-color: #333;
                background-size: cover;
                background-position: center;
                box-shadow: 0 4px 60px rgba(0,0,0,0.5);
            }

            .avatar-uploader label {
                position: absolute;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                border-radius: 50%;
                display: flex;
                justify-content: center;
                align-items: center;
                background-color: rgba(0,0,0,0.5);
                color: white;
                opacity: 0;
                cursor: pointer;
                transition: opacity 0.2s ease-in-out;
            }

            .avatar-uploader:hover label {
                opacity: 1;
            }

            .avatar-uploader i {
                font-size: 3rem;
                pointer-events: none; /* Để click xuyên qua icon */
            }

            .avatar-uploader input[type="file"] {
                display: none;
            }

            .form-fields {
                width: 100%;
            }

            .name-input {
                width: 100%;
                background-color: #3e3e3e;
                border: 1px solid transparent;
                border-radius: 4px;
                padding: 14px;
                color: #fff;
                font-size: 1rem;
                margin-bottom: 24px;
                transition: border-color 0.2s, background-color 0.2s;
            }

            .name-input:focus {
                background-color: #4a4a4a;
                border-color: #727272;
                outline: none;
            }

            .disclaimer {
                font-size: 0.75rem;
                color: #b3b3b3;
                text-align: left;
            }

            .modal-footer {
                width: 100%;
                text-align: right;
            }

            .save-btn {
                background: #fff;
                color: #000;
                font-weight: 700;
                border: none;
                padding: 14px 32px;
                border-radius: 500px;
                cursor: pointer;
                transition: transform 0.2s ease;
            }

            .save-btn:hover {
                transform: scale(1.05);
            }
        </style>
    </head>
    <body>
        <c:if test="${not empty error}">
            <script>
                // Truyền nội dung lỗi từ server vào biến JavaScript
                const serverError = "${error}";
                // Hiển thị thông báo bằng alert hoặc popup tùy bạn
                alert(serverError); // hoặc dùng toastPopup(serverError) nếu bạn có
            </script>
        </c:if>
        <div class="gap-button">
            <button id="openModalBtn" class="open-modal-btn">Edit Profile</button>

            <a href="<%= request.getContextPath()%>/main" id="openModalBtn" class="open-modal-btn">Back</a>
        </div>


        <div id="profileModal" class="profile-modal">

            <div class="modal-content">

                <div class="modal-header">
                    <h2>Profile details</h2>
                    <span class="close-button" id="closeBtn">&times;</span>
                </div>

                <form id="profileForm" action="edit-profile" method="post" enctype="multipart/form-data" style="width: 100%;">

                    <%-- Truyền ID của user để servlet biết cần cập nhật ai --%>
                    <input type="hidden" name="userId" value="${sessionScope.userId}">

                    <div class="details-form">
                        <div class="avatar-uploader">
                            <img id="avatarPreview" class="avatar-preview" src="${avatar}" />
                            <label for="fileInput">
                                <i class="bi bi-pencil-fill"></i>
                                <div style="position: absolute; text-align: center; bottom: 30px;">
                                    <div>Choose photo</div>
                                </div>
                            </label>
                            <input type="file" id="fileInput" name="avatar" accept="image/*">
                        </div>

                        <div class="form-fields">
                            <input type="text" id="nameInput" name="displayName" class="name-input" value="${displayName}" placeholder="Add your new name" required="true">
                            <p class="disclaimer">
                                By proceeding, you agree to give access to the image you choose to upload. 
                                Please make sure you have the right to upload the image.
                            </p>
                        </div>
                    </div>

                    <div class="modal-footer">
                        <button type="submit" class="save-btn">Save</button>
                    </div>



                </form>
            </div>
        </div>

        <script>
            // Lấy các phần tử DOM
            const modal = document.getElementById('profileModal');
            const openBtn = document.getElementById('openModalBtn');
            const closeBtn = document.getElementById('closeBtn');
            const fileInput = document.getElementById('fileInput');
            const avatarPreview = document.getElementById('avatarPreview');

            // --- Logic điều khiển Modal ---
            openBtn.onclick = () => {
                modal.style.display = 'flex';
            };

            closeBtn.onclick = () => {
                modal.style.display = 'none';
            };

            // Đóng modal khi click ra ngoài vùng content
            window.onclick = (event) => {
                if (event.target === modal) {
                    modal.style.display = 'none';
                }
            };

            // --- Logic xem trước ảnh ---
            // Xử lý preview ảnh khi chọn file
            fileInput.addEventListener('change', event => {
                const file = event.target.files[0];
                if (!file)
                    return;

                const reader = new FileReader();
                reader.onload = e => {
                    // Gán src của <img> thành DataURL
                    avatarPreview.src = e.target.result;
                };
                reader.readAsDataURL(file);
            });
        </script>
    </body>
</html>