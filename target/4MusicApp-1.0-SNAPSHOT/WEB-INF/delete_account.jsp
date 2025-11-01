<%-- 
    Document   : deleteAccount
    Created on : Jul 17, 2025
    Author     : Group 4 - SE1902
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>

<div class="modal fade" id="deleteAccountModal" tabindex="-1" aria-labelledby="deleteAccountModalLabel" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">

            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title" id="deleteAccountModalLabel">
                    <i class="bi bi-exclamation-triangle-fill"></i> Confirm Permanent Account Deletion
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>

            <form id="deleteAccountForm" method="POST" action="delete-account">
                <div class="modal-body">
                    <c:if test="${not empty deleteError}">
                        <div class="alert alert-danger text-center" role="alert">
                            ${deleteError}
                        </div>
                    </c:if>
                    <p class="text-center fw-bold">This action cannot be undone!</p>
                    <p>
                        All of your data, including personal information, posts, comments, and other activities will be <strong>permanently deleted</strong>.
                    </p>
                    <hr>
                    <p>
                        To confirm, please enter your password in the field below.
                    </p>
                    <div id="deleteAccountErrorAlert" class="alert alert-warning d-none" role="alert">
                    </div>
                    <div class="mb-3">
                        <label for="passwordConfirmationInput" class="form-label">Your password:</label>
                        <input type="password" class="form-control" id="passwordConfirmationInput" name="password" placeholder="Enter your password to confirm" required autofocus>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-danger" id="confirmDeleteBtn" disabled>
                        I'm sure, Delete my account
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        const deleteAccountModal = document.getElementById('deleteAccountModal');
        if (deleteAccountModal) {
            const deleteForm = document.getElementById('deleteAccountForm');
            const passwordInput = document.getElementById('passwordConfirmationInput');
            const confirmButton = document.getElementById('confirmDeleteBtn');
            const errorAlert = document.getElementById('deleteAccountErrorAlert');


            // Hàm để kiểm tra và cập nhật trạng thái của nút
            const validateInput = () => {
                // Nếu người dùng đã nhập gì đó vào ô mật khẩu, bật nút xác nhận
                if (passwordInput.value.trim() !== '') {
                    confirmButton.disabled = false;
                } else {
                    confirmButton.disabled = true;
                }
            };

            // Thêm sự kiện 'input' để kiểm tra mỗi khi người dùng gõ phím
            passwordInput.addEventListener('input', validateInput);

            // Xử lý khi modal được hiển thị
            deleteAccountModal.addEventListener('show.bs.modal', function () {
                // Reset form khi modal được mở
                document.getElementById('deleteAccountForm').reset();
                // Vô hiệu hóa lại nút xác nhận
                validateInput();
                // Tự động focus vào ô nhập mật khẩu
                setTimeout(() => passwordInput.focus(), 500);
            });
        }
    });
</script>
<c:if test="${openDeleteModal}">
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            var modalEl = document.getElementById('deleteAccountModal');
            var modal = new bootstrap.Modal(modalEl);
            modal.show();
        });
    </script>
</c:if>