<%-- 
    Document   : ShowAll
    Created on : Jun 29, 2025, 5:07:02 PM
    Author     : Group 4 - SE1902
--%>

<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>ShowAll Page</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/footer.css"/>
    </head>

    <style>
        /* Import custom fonts and icons */
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap');
        @import url('https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css');

        /* Root theme variables */
        :root {
            --bg-color: #0d1117;
            --surface: rgba(22,27,34,0.85);
            --primary: #1DB954;
            --primary-dark: #1AA34A;
            --text: #e6e6e6;
            --text-muted: #a7a7a7;
            --border: #30363d;
            --font: 'Inter', sans-serif;
        }

        /* Aurora background animation */
        @keyframes aurora {
            0% {
                background-position: 0% 50%;
            }
            50% {
                background-position: 100% 50%;
            }
            100% {
                background-position: 0% 50%;
            }
        }

        /* Fade-in animation for table rows */
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Base styles */
        body {
            background: var(--bg-color);
            color: var(--text);
            font-family: var(--font);
            margin: 0;
            padding: 0;
        }

        /* Animated gradient overlay */
        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-image: radial-gradient(circle at 20% 25%, var(--primary), transparent 25%),
                radial-gradient(circle at 80% 75%, #1f242c, transparent 25%);
            background-size: 200% 200%;
            animation: aurora 15s ease-in-out infinite;
            filter: blur(80px);
            z-index: -1;
        }

        /* Page title */
        h2 {
            text-align: center;
            margin: 20px 0;
            font-size: 2rem;
        }

        /* Content container */
        .content-wrapper {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }

        /* Table styling */
        table {
            width: 100%;
            border: 1px solid var(--border);
            border-radius: 8px;
            overflow: hidden;
            background: var(--surface);
            backdrop-filter: blur(15px);
        }

        /* Table header */
        th {
            background: var(--bg-color);
            color: var(--primary);
            text-transform: uppercase;
            font-weight: 600;
            padding: 12px;
        }

        /* Table cells */
        td {
            padding: 12px;
            border-bottom: 1px solid var(--border);
            color: var(--text);
            vertical-align: middle;
        }

        /* Row hover effect */
        tbody tr:hover {
            background: rgba(29,185,84,0.1);
            animation: fadeIn 0.5s ease-out;
            cursor: pointer;
        }

        /* Image in table */
        img.table-img {
            width: 50px;
            height: 50px;
            object-fit: cover;
            border-radius: 4px;
        }

        /* Pagination styling */
        .pagination {
            display: flex;
            justify-content: center;
            gap: 8px;
            padding: 20px 0;
        }

        .page-link {
            color: var(--text);
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 4px;
            padding: 8px 12px;
            transition: background 0.2s;
        }

        .page-link:hover {
            background: var(--primary-dark);
            color: #fff;
        }

        /* Active page */
        .page-item.active .page-link {
            background: var(--primary);
            color: #fff;
            border-color: var(--primary);
        }

        /* Disabled page link */
        .page-item.disabled .page-link {
            opacity: 0.5;
            cursor: not-allowed;
        }

        /* Styled links */
        a {
            color: var(--primary);
            text-decoration: none;
            transition: color 0.2s;
        }

        a:hover {
            color: var(--primary-dark);
            text-decoration: underline;
        }
    </style>
    <c:choose>
        <c:when test="${
                (type ne 'album' and type ne 'track' and type ne 'latest'and type ne 'artist')
                    or
                    (title ne 'album' and title ne 'track' and title ne 'latest'and title ne 'artist')
                }">
            <p class="container text-center mt-5"> Title and type must be album, track or latest </p>
        </c:when>
        <c:otherwise>
            <body>
                <%@include file="/WEB-INF/include/header.jsp"%>

                <div class="content-wrapper" style="min-height: calc(100vh - 180px); padding-bottom: 40px;">
                    <div class="container">
                        <div class="main-content">
                            <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
                            <%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

                            <c:choose>
                                <c:when test="${type eq 'album' || type eq 'latest'}">
                                    <table>
                                        <tr><th>Image</th><th>Name</th><th>Artist Name</th></tr>
                                                <c:forEach var="a" items="${list}">
                                            <tr>
                                                <td>
                                                    <c:if test="${not empty a.img}">
                                                        <img src="${a.img}" alt="${a.name}" class="table-img" />
                                                    </c:if>
                                                </td>
                                                <td><a href="display?id=${a.albumId}">${a.name}</a></td>
                                                <td><a href="<%=request.getContextPath()%>/artist?id=${a.artist.artistId}">${a.artist.name}</a>   </td>
                                            </tr>
                                        </c:forEach>
                                    </table>

                                    <c:if test="${type eq 'album'}">
                                        <nav aria-label="Page navigation">
                                            <c:set var="displayPages" value="2" />
                                            <ul class="pagination">


                                                <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                                    <a class="page-link" href="showall?type=album&page=${currentPage - 1}&title=${title}">Previous</a>
                                                </li>


                                                <li class="page-item ${currentPage == 1 ? 'active' : ''}">
                                                    <a class="page-link" href="showall?type=album&page=1&title=${title}">1</a>
                                                </li>


                                                <c:if test="${currentPage - displayPages > 2}">
                                                    <li class="page-item disabled"><span class="page-link">...</span></li>
                                                    </c:if>


                                                <c:forEach var="i"
                                                           begin="${(currentPage - displayPages) < 2 ? 2 : (currentPage - displayPages)}"
                                                           end="${(currentPage + displayPages) > (totalPages - 1) ? (totalPages - 1) : (currentPage + displayPages)}">

                                                    <c:if test="${i > 1 && i < totalPages}">
                                                        <li class="page-item ${currentPage == i ? 'active' : ''}">
                                                            <a class="page-link" href="showall?type=album&page=${i}&title=${title}">${i}</a>
                                                        </li>
                                                    </c:if>
                                                </c:forEach>


                                                <c:if test="${currentPage + displayPages < totalPages - 1}">
                                                    <li class="page-item disabled"><span class="page-link">...</span></li>
                                                    </c:if>

                                                <c:if test="${totalPages > 1}">
                                                    <li class="page-item ${currentPage == totalPages ? 'active' : ''}">
                                                        <a class="page-link" href="showall?type=album&page=${totalPages}&title=${title}">${totalPages}</a>
                                                    </li>
                                                </c:if>

                                                <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                                    <a class="page-link" href="showall?type=album&page=${currentPage + 1}&title=${title}">Next</a>
                                                </li>

                                            </ul>
                                        </nav>

                                    </c:if>
                                </c:when>

                                <c:when test="${type eq 'track'}">
                                    <table>
                                        <tr><th>Img</th><th>Name</th><th>Artist</th><th>Views</th><th>Rating</th><th>Duration</th></tr>
                                                <c:forEach var="t" items="${list}">
                                            <tr
                                                data-name="${fn:escapeXml(t.name)}"
                                                data-img="${fn:escapeXml(t.img)}"
                                                data-artist="${fn:escapeXml(t.artist.name)}"
                                                data-id="${t.trackId}"
                                                data-file-path="${t.filePath}"
                                                onclick="handleClick(this)"
                                                style="cursor: pointer;">
                                                <td>
                                                    <c:if test="${not empty t.img}">
                                                        <img src="${t.img}" alt="${t.name}" class="table-img" />
                                                    </c:if>
                                                </td>
                                                <td>${t.name}</td>
                                                <td>${t.artist.name}</td>
                                                <td>${t.viewCount}</td>
                                                <td>${t.rating.rating}</td>
                                                <td>${t.duration}</td>
                                            </tr>
                                        </c:forEach>
                                    </table>
                                    <nav aria-label="Page navigation">
                                        <c:set var="displayPages" value="2" />
                                        <ul class="pagination">


                                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                                <a class="page-link" href="showall?type=track&page=${currentPage - 1}&title=${title}">Previous</a>
                                            </li>


                                            <li class="page-item ${currentPage == 1 ? 'active' : ''}">
                                                <a class="page-link" href="showall?type=track&page=1&title=${title}">1</a>
                                            </li>


                                            <c:if test="${currentPage - displayPages > 2}">
                                                <li class="page-item disabled"><span class="page-link">...</span></li>
                                                </c:if>


                                            <c:forEach var="i"
                                                       begin="${(currentPage - displayPages) < 2 ? 2 : (currentPage - displayPages)}"
                                                       end="${(currentPage + displayPages) > (totalPages - 1) ? (totalPages - 1) : (currentPage + displayPages)}">

                                                <c:if test="${i > 1 && i < totalPages}">
                                                    <li class="page-item ${currentPage == i ? 'active' : ''}">
                                                        <a class="page-link" href="showall?type=track&page=${i}&title=${title}">${i}</a>
                                                    </li>
                                                </c:if>
                                            </c:forEach>

                                            <c:if test="${currentPage + displayPages < totalPages - 1}">
                                                <li class="page-item disabled"><span class="page-link">...</span></li>
                                                </c:if>


                                            <c:if test="${totalPages > 1}">
                                                <li class="page-item ${currentPage == totalPages ? 'active' : ''}">
                                                    <a class="page-link" href="showall?type=track&page=${totalPages}&title=${title}">${totalPages}</a>
                                                </li>
                                            </c:if>


                                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                                <a class="page-link" href="showall?type=track&page=${currentPage + 1}&title=${title}">Next</a>
                                            </li>

                                        </ul>
                                    </nav>
                                </c:when>



                                <c:when test="${type eq 'artist'}">
                                    <table>
                                        <tr><th>Image</th><th>Name</th> <th>View</th> </tr>
                                                <c:forEach var="a" items="${list}">
                                            <tr>
                                                <td> <img src="${a.img}" width="50" class="table-img" /> </td>
                                                <td>${a.name}</td>
                                                <td>   <a href="artist?id=${a.artistId}">View Artist</a> </td>
                                            </tr>
                                        </c:forEach>
                                    </table>


                                    <nav aria-label="Page navigation">
                                        <c:set var="displayPages" value="2" />
                                        <ul class="pagination">


                                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                                <a class="page-link" href="showall?type=artist&page=${currentPage - 1}&title=${title}">Previous</a>
                                            </li>

                                            <li class="page-item ${currentPage == 1 ? 'active' : ''}">
                                                <a class="page-link" href="showall?type=artist&page=1&title=${title}">1</a>
                                            </li>

                                            <c:if test="${currentPage - displayPages > 2}">
                                                <li class="page-item disabled"><span class="page-link">...</span></li>
                                                </c:if>


                                            <c:forEach var="i"
                                                       begin="${(currentPage - displayPages) < 2 ? 2 : (currentPage - displayPages)}"
                                                       end="${(currentPage + displayPages) > (totalPages - 1) ? (totalPages - 1) : (currentPage + displayPages)}">

                                                <c:if test="${i > 1 && i < totalPages}">
                                                    <li class="page-item ${currentPage == i ? 'active' : ''}">
                                                        <a class="page-link" href="showall?type=artist&page=${i}&title=${title}">${i}</a>
                                                    </li>
                                                </c:if>
                                            </c:forEach>


                                            <c:if test="${currentPage + displayPages < totalPages - 1}">
                                                <li class="page-item disabled"><span class="page-link">...</span></li>
                                                </c:if>


                                            <c:if test="${totalPages > 1}">
                                                <li class="page-item ${currentPage == totalPages ? 'active' : ''}">
                                                    <a class="page-link" href="showall?type=artist&page=${totalPages}&title=${title}">${totalPages}</a>
                                                </li>
                                            </c:if>


                                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                                <a class="page-link" href="showall?type=artist&page=${currentPage + 1}&title=${title}">Next</a>
                                            </li>

                                        </ul>
                                    </nav>

                                </c:when>

                                <c:otherwise>
                                    <p>No data found or unknown type.</p>
                                </c:otherwise>
                            </c:choose>

                        </div>






                    </div>

                    <%@include file="/WEB-INF/include/rightcontent.jsp"%>  
                </div>
                <%@include file="/WEB-INF/include/footer.jsp"%>
            </body>
        </c:otherwise>
    </c:choose>



    <script>

        const loggedUserId = '<c:out value="${sessionScope.userId}" default=""/>';
        const userType = '<c:out value="${sessionScope.userType}" default="guest"/>';
        const role = '<c:out value="${sessionScope.role}" default="guest"/>';

        window.loggedUserId = loggedUserId;
        window.userType = userType;

    </script>

    <script>




        const allTracksData = [];
        <%
            Object listObj = request.getAttribute("list");
            String typeAttr = (String) request.getAttribute("type");

            if ("track".equals(typeAttr) && listObj instanceof List<?>) {
                List<?> genericList = (List<?>) listObj;

                // Kiểm tra phần tử đầu tiên có đúng là Tracks không
                if (!genericList.isEmpty() && genericList.get(0) instanceof model.Tracks) {
                    List<model.Tracks> tracksForJs = (List<model.Tracks>) genericList;
                    for (model.Tracks tr : tracksForJs) {
                        System.out.println("DEBUG SERVER: tracksForJs (displayList) is NOT null or empty in main.jsp! Size: " + tracksForJs.size());

                        String jsAlbumImagePath = tr.getImg();
                        if (jsAlbumImagePath == null || jsAlbumImagePath.isEmpty()) {
                            jsAlbumImagePath = request.getContextPath() + "/images/default-album.png";
                        }
                        String jsTrackAudioSource = tr.getFilePath();
        %>
        allTracksData.push({
            trackId: <%= tr.getTrackId()%>,
            name: '<%= tr.getName().replace("'", "\\'")%>',
            artist: '<%= tr.getArtist() != null ? tr.getArtist().getName().replace("'", "\\'") : "Unknown Artist"%>',
            source: '<%= jsTrackAudioSource%>',
            img: '<%= jsAlbumImagePath%>'
        });
        <%
                    }
                }
            }
        %>
        window.allTracks = allTracksData;

        document.addEventListener('DOMContentLoaded', () => {
            document.querySelectorAll('.track-item').forEach(item =>
                item.addEventListener('click', () => handleClick(item))
            );

            // ✅ Gắn sự kiện cho trending-item cũng dùng handleClick
            document.querySelectorAll('.trending-item').forEach(item =>
                item.addEventListener('click', () => handleClick(item))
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
</html>
