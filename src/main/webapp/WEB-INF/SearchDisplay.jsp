<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Search Page</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
        <%@include file="/WEB-INF/include/header.jsp"%>
        <style>
            body{
                background-color: black;
                color: white;
            }
            table {
                border-collapse: collapse;

            }

            th, td {
                border: 1px solid #ccc;
                padding: 10px;
                text-align: left;
                vertical-align: middle;
            }

            th {
                background-color: black;
            }

            img {
                width: 60px;
                height: 60px;
                object-fit: cover;
                border-radius: 6px;
            }

            .action-link a {
                text-decoration: none;
            }
            footer {
                background-color: #111;
                padding: 15px 30px;
                position: sticky;
                bottom: 0;
                left: 0;
                right: 0;
                color: white;
                z-index: 999;
                border-top: 1px solid #333;
            }

            .music-player {
                display: flex;
                align-items: center;
                justify-content: space-between;
                flex-wrap: wrap;
            }

            .song-info {
                display: flex;
                align-items: center;
                gap: 10px;
                flex: 1;
            }

            .cover {
                width: 60px;
                height: 60px;
                object-fit: cover;
                border-radius: 6px;
            }

            .info-song h4,
            .info-song p {
                margin: 0;
                font-size: 14px;
            }

            .control {
                display: flex;
                flex-direction: column;
                align-items: center;
                gap: 6px;
                flex: 2;
            }

            .control-buttons {
                display: flex;
                gap: 10px;
                align-items: center;
            }

            .control-btn,
            .play-btn {
                background: none;
                border: none;
                padding: 0;
            }

            .control-btn img,
            .play-btn img {
                width: 28px;
                height: 28px;
                filter: brightness(1.2);
            }

            .time {
                display: flex;
                align-items: center;
                gap: 8px;
                color: white;
                font-size: 12px;
                width: 100%;
            }

            .time input[type="range"] {
                flex: 1;
            }

            .volume {
                display: flex;
                align-items: center;
                gap: 6px;
                flex: 1;
                justify-content: flex-end;
            }

            .volume input[type="range"] {
                width: 100px;
            }
            .text-muted{
                color: #fff !important;
            }
        </style>
    </head>

    <body>
        <div class="container">


            <div class="main-content">
                <h1 style="text-align: center;">Search Result</h1>
                <c:if test="${not empty keyword}">
                    <p style="text-align: center;">Results for keyword: <strong>${keyword}</strong></p>
                </c:if>

                <c:if test="${not empty results}">
                    <table>
                        <thead>
                            <tr>
                                <th>Image</th>
                                <th>Name</th>
                                <th>Type</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${results}">
                                <tr>
                                    <td>
                                        <c:if test="${not empty item.img}">
                                            <img src="${item.img}" alt="${item.name}" />
                                        </c:if>
                                    </td>
                                    <td>${item.name}</td>
                                    <td>${item.type}</td>

                                    <c:choose>
                                        <c:when test="${item.type == 'artist'}">
                                            <td class="action-link">      <a href="artist?id=${item.id}">View Artist</a> </td>
                                        </c:when>
                                        <c:when test="${item.type == 'album'}">
                                            <td class="action-link">     <a href="display?id=${item.id}">View Album</a></td>
                                        </c:when>
                                        <c:when test="${item.type == 'track'}">
                                            <td class="track-item"
                                                data-id="${item.id}"
                                                data-name="${item.name}"
                                                data-artist="${item.artistName}"
                                                data-img="${item.img}"
                                                data-file-path="${item.filePath}">
                                                <span style="color:red;">Play</span>
                                            </td>
                                        </c:when>
                                        <c:when test="${item.type == 'playlist'}">
                                            <td class="action-link">      <a href="playlist?id=${item.id}">View Playlist</a></td>
                                        </c:when>
                                    </c:choose>

                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                    <script>
                        document.querySelectorAll('.track-item').forEach(item =>
                            item.addEventListener('click', () => handleClick(item))
                        );
                    </script>
                    <nav aria-label="Page navigation">
                        <c:set var="displayPages" value="2" />
                        <ul class="pagination">

                            <!-- Previous -->
                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                <a class="page-link" href="search?query=${keyword}&page=${currentPage - 1}">Previous</a>
                            </li>

                            <!-- First page -->
                            <li class="page-item ${currentPage == 1 ? 'active' : ''}">
                                <a class="page-link" href="search?query=${keyword}&page=1">1</a>
                            </li>

                            <!-- ... before -->
                            <c:if test="${currentPage - displayPages > 2}">
                                <li class="page-item disabled"><span class="page-link">...</span></li>
                                </c:if>

                            <!-- Middle pages -->
                            <c:forEach var="i"
                                       begin="${(currentPage - displayPages) < 2 ? 2 : (currentPage - displayPages)}"
                                       end="${(currentPage + displayPages) > (totalPages - 1) ? (totalPages - 1) : (currentPage + displayPages)}">

                                <c:if test="${i > 1 && i < totalPages}">
                                    <li class="page-item ${currentPage == i ? 'active' : ''}">
                                        <a class="page-link" href="search?query=${keyword}&page=${i}">${i}</a>
                                    </li>
                                </c:if>
                            </c:forEach>

                            <!-- ... after -->
                            <c:if test="${currentPage + displayPages < totalPages - 1}">
                                <li class="page-item disabled"><span class="page-link">...</span></li>
                                </c:if>

                            <!-- Last page -->
                            <c:if test="${totalPages > 1}">
                                <li class="page-item ${currentPage == totalPages ? 'active' : ''}">
                                    <a class="page-link" href="search?query=${keyword}&page=${totalPages}">${totalPages}</a>
                                </li>
                            </c:if>

                            <!-- Next -->
                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="search?query=${keyword}&page=${currentPage + 1}">Next</a>
                            </li>

                        </ul>
                    </nav>

                </c:if>

                <c:if test="${empty results}">
                    <p style="text-align: center; color: gray;">No results found.</p>
                </c:if>
                <script>
                    const loggedUserId = '<c:out value="${sessionScope.userId}" default=""/>';
                    const userType = '<c:out value="${sessionScope.userType}" default="guest"/>';
                    const role = '<c:out value="${sessionScope.role}" default="guest"/>';

                    window.loggedUserId = loggedUserId;
                    window.userType = userType;


                    const allTracksData = [];
                    <%
                        List<model.Tracks> tracksForJs = (List<model.Tracks>) request.getAttribute("allTrack");
                        if (tracksForJs != null && !tracksForJs.isEmpty()) {
                            for (model.Tracks tr : tracksForJs) {
                                String jsAlbumImagePath = tr.getImg();
                                if (jsAlbumImagePath == null || jsAlbumImagePath.isEmpty()) {
                                    jsAlbumImagePath = request.getContextPath() + "/images/default-album.png";
                                }
                                String jsTrackAudioSource = tr.getFilePath();
                    %>
                    allTracksData.push({
                        trackId: <%= tr.getTrackId()%>,
                        name: '<%= tr.getName()%>',
                        artist: '<%= tr.getArtist() != null ? tr.getArtist().getName() : "Unknown Artist"%>',
                        source: '<%= jsTrackAudioSource%>',
                        img: '<%= jsAlbumImagePath%>'
                    });
                    <%
                            }
                        }
                    %>

                    // Đặt biến này vào window để footer.js có thể truy cập
                    window.allTracks = allTracksData;

                    document.addEventListener('DOMContentLoaded', () => {
                        document.querySelectorAll('.track-item').forEach(item =>
                            item.addEventListener('click', () => handleClick(item))
                        );

                        // ✅ Gắn sự kiện cho trending-item cũng dùng handleClick
                        document.querySelectorAll('.track-item').forEach(item =>
                            item.addEventListener('click', () => alert("Clicked!"))
                        );
                        attachCommentFormHandler();
                        bindEditButtons();
                        bindDeleteButtons();
                        bindCancelEditButton();
                    });

                    function handleClick(el) {
                        const trackId = el.dataset.id;
                        const name = el.dataset.name;
                        const artist = el.dataset.artist;
                        const img = el.dataset.img;
                        const file = el.dataset.filePath;
                        playTrackAndDisplay(Number(trackId), name, artist, file, img);
                    }

                    function submitRightContent(name, img, artist, trackId) {
                        fetch('right', {
                            method: 'POST',
                            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                            body: new URLSearchParams({name, img, artist, trackId})
                        })
                                .then(r => r.text())
                                .then(html => {
                                    document.querySelector('.right-content').innerHTML = html;
                                    attachCommentFormHandler();
                                    bindEditButtons();
                                    bindDeleteButtons();
                                    bindCancelEditButton();
                                })
                                .catch(console.error);
                    }

                    function attachCommentFormHandler() {
                        const form = document.getElementById('commentForm');
                        if (!form)
                            return;
                        form.removeEventListener('submit', onCommentSubmit);
                        form.addEventListener('submit', onCommentSubmit);

                        function onCommentSubmit(e) {
                            e.preventDefault();
                            const action = document.getElementById('commentAction').value;
                            const commentId = document.getElementById('commentIdForEdit').value;
                            const trackId = document.getElementById('currentTrackId').value;
                            const content = document.getElementById('commentContent').value.trim();
                            if (!trackId || !content)
                                return alert('Vui lòng nhập nội dung.');

                            const params = new URLSearchParams({trackId, commentContent: content, action});
                            if (action === 'edit')
                                params.append('commentId', commentId);

                            fetch('comments', {
                                method: 'POST',
                                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                                body: params.toString()
                            })
                                    .then(r => r.json())
                                    .then(data => {
                                        if (data.status === 'success') {
                                            renderComments(data.comments);
                                            resetCommentForm();
                                            bindEditButtons();
                                            bindDeleteButtons();
                                            bindCancelEditButton();
                                        } else {
                                            alert('Lỗi: ' + data.message);
                                        }
                                    })
                                    .catch(err => {
                                        console.error(err);
                                        alert('Lỗi gửi bình luận.');
                                    });
                        }
                    }

                    function renderComments(comments) {
                        const container = document.getElementById('commentsContainer');
                        container.innerHTML = '';
                        if (!comments || comments.length === 0) {
                            container.innerHTML = '<p class="text-muted" id="noCommentsMessage">Chưa có bình luận nào.</p>';
                            return;
                        }
                        comments.forEach(cm => container.append(createCommentElement(cm)));
                        bindEditButtons();
                        bindDeleteButtons();
                        bindCancelEditButton();
                    }


                    function createCommentElement(comment) {
                        const wrapper = document.createElement('div');
                        wrapper.className = 'mb-2 border-bottom pb-1 comment-item';
                        wrapper.dataset.commentId = comment.commentId;

                        const header = document.createElement('div');
                        const author = document.createElement('strong');
                        author.textContent = comment.user?.name || comment.artist?.name || 'Unknown';
                                const date = document.createElement('small');
                        date.className = 'text-muted';
                        date.textContent = ' [' + new Date(comment.createdAt).toLocaleString('vi-VN') + ']';

                        header.append(author, date);

                        const isUserComment = comment.user && userType === 'user' &&
                                String(loggedUserId) === String(comment.user.userId);
                        const isArtistComment = comment.artist && userType === 'artist' &&
                                String(loggedUserId) === String(comment.artist.artistId);
                        const isAdmin = role === 'admin';

                        // ✅ Chỉ chủ bình luận (user/artist) mới thấy nút Sửa
                        if (isUserComment || isArtistComment) {
                            const editBtn = document.createElement('button');
                            editBtn.type = 'button';
                            editBtn.className = 'btn btn-primary btn-sm ms-2 edit-comment-btn';
                            editBtn.textContent = 'Sửa';
                            editBtn.dataset.commentId = comment.commentId;
                            editBtn.dataset.commentContent = comment.content;
                            header.append(editBtn);
                        }

                        // ✅ Chủ bình luận hoặc admin đều thấy nút Xóa
                        if (isUserComment || isArtistComment || isAdmin) {
                            const delBtn = document.createElement('button');
                            delBtn.type = 'button';
                            delBtn.className = 'btn btn-link btn-sm p-0 ms-1 delete-comment-btn';
                            delBtn.style.color = '#dc3545';
                            delBtn.textContent = 'Xóa';
                            header.append(delBtn);
                        }

                        const contentDiv = document.createElement('div');
                        contentDiv.className = 'comment-content-text';
                        contentDiv.textContent = comment.content;

                        wrapper.append(header, contentDiv);
                        return wrapper;
                    }


                    function bindEditButtons() {
                        document.querySelectorAll('.edit-comment-btn').forEach(btn => {
                            btn.onclick = () => startEditComment(
                                        btn.dataset.commentId,
                                        btn.dataset.commentContent
                                        );
                        });
                    }

                    function bindDeleteButtons() {
                        document.querySelectorAll('.delete-comment-btn').forEach(btn => {
                            btn.onclick = () => {
                                if (!confirm('Bạn có chắc chắn muốn xóa?'))
                                    return;
                                const commentId = btn.closest('.comment-item').dataset.commentId;
                                const trackId = document.getElementById('currentTrackId').value;

                                fetch('comments', {
                                    method: 'POST',
                                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                                    body: new URLSearchParams({
                                        action: 'delete',
                                        commentId,
                                        trackId
                                    })
                                })
                                        .then(r => r.json())
                                        .then(data => {
                                            if (data.status === 'success') {
                                                renderComments(data.comments);
                                            } else {
                                                alert('Lỗi khi xóa: ' + data.message);
                                            }
                                        })
                                        .catch(err => {
                                            console.error(err);
                                            alert('Lỗi xóa bình luận.');
                                        });
                            };
                        });
                    }

                    function bindCancelEditButton() {
                        const cancelBtn = document.getElementById('cancelEditBtn');
                        if (cancelBtn) {
                            cancelBtn.onclick = resetCommentForm;
                        }
                    }

                    function startEditComment(id, content) {
                        document.getElementById('commentContent').value = content;
                        document.getElementById('commentAction').value = 'edit';
                        document.getElementById('commentIdForEdit').value = id;
                        document.getElementById('submitCommentBtn').innerText = 'Cập nhật';
                        document.getElementById('cancelEditBtn').style.display = 'inline-block';
                    }

                    function resetCommentForm() {
                        document.getElementById('commentContent').value = '';
                        document.getElementById('commentAction').value = 'add';
                        document.getElementById('commentIdForEdit').value = '';
                        document.getElementById('submitCommentBtn').innerText = 'Gửi';
                        document.getElementById('cancelEditBtn').style.display = 'none';
                    }

                    document.addEventListener('DOMContentLoaded', () => {
                        window.submitRating = function (value) {
                            if (userType === 'artist') {
                                alert("Xin lỗi, nghệ sĩ không được phép đánh giá.");
                                return;
                            }

                            const form = document.getElementById("ratingForm");
                            const formData = new URLSearchParams(new FormData(form));

                            fetch("rate", {
                                method: "POST",
                                headers: {
                                    "Content-Type": "application/x-www-form-urlencoded"
                                },
                                body: formData.toString()
                            })
                                    .then(() => {

                                        // Cập nhật lại rightContent sau khi đánh giá
                                        submitRightContent(
                                                document.getElementById("currentTrackNameInput").value,
                                                document.getElementById("trackImgInput").value,
                                                document.getElementById("currentTrackArtistInput").value,
                                                document.getElementById("currentTrackId").value
                                                );
                                    })
                                    .catch(err => {
                                        console.error("Lỗi khi gửi đánh giá:", err);
                                        alert("Đã xảy ra lỗi khi gửi đánh giá.");
                                    });
                        }
                    });

                </script>
            </div>
            <%@include file="/WEB-INF/include/rightcontent.jsp"%>
        </div>
        <%@include file="/WEB-INF/include/footer.jsp"%>
    </body>
</html>
