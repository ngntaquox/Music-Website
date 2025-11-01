<%-- 
    Document   : main
    Created on : Jun 24, 2025, 1:51:12 PM
    Author     : Group 4 - SE1902
--%>
<%@page import="model.Tracks"%>
<%@page import="model.Artists"%>
<%@page import="model.Albums"%>
<%@page import="java.util.List"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8" />
        <title>Spotify</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" />
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" />
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/footer.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
    </head>
    <style>
        /* Điều chỉnh container để không đè lên navbar */

        html,
        body {
            /*            margin: 0;
                        padding: 0;*/
            background-color: #121212;
            /* hoặc màu nền bạn muốn */
        }

        /* Phần section chung */
        section {
            /*margin-bottom: 30px;*/
            /* khoảng cách giữa các section */
            /*color: #fff;*/
            /* text trắng */
        }

        /* Tiêu đề section + nút Show all */
        .section-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin: 0 20px 10px;
            /* padding hai bên + khoảng cách dưới */
        }

        .section-header h2 {
            font-size: 20px;
            font-weight: bold;
            margin: 0;
        }

        .show-all {
            text-decoration: none;
            color: #b3b3b3;
            font-size: 14px;
            cursor: pointer;
        }

        .show-all:hover {
            color: #fff;
        }

        /* ========== TRENDING SONGS ========== */
        .trending-list {
            position: relative;
            width: 100%;
            max-width: unset;
            padding: 0;
            margin: 0;
            overflow: hidden;
            height: 350px;
        }

        .trending-item {
            display: flex;
            align-items: center;
            justify-content: flex-start;
            gap: 30px;

            top: 0;
            left: 0;

            width: 100%;         /* ✅ full chiều ngang */
            height: 100%;        /* ✅ full chiều cao vùng trending */

            background-color: #181818;
            border: 1px solid #a29e9e;
            border-radius: 8px;
            padding: 20px;
            opacity: 0;
            transition: transform 0.5s ease-in-out;
            pointer-events: none;
        }


        .trending-item img {
            width: auto;
            height: 100%;
            object-fit: cover;
            border-radius: 4px;
            margin-bottom: 8px;
        }

        .trending-item.active {
            width: 100%;
            opacity: 1;
            pointer-events: auto;
        }

        .trending-item h3,
        .trending-item p {
            word-wrap: break-word;
            /* Cho phép xuống dòng nếu từ dài quá */
            overflow-wrap: break-word;
            /* Trình duyệt hiện đại hỗ trợ tốt hơn */
            white-space: normal;
            /* Cho phép xuống dòng */
        }

        .trending-item h3 {
            font-size: 16px;
            margin: 0 0 4px;
        }

        .trending-item p {
            font-size: 14px;
            color: #b3b3b3;
            margin: 0;
        }

        .trending-item:hover {
            background-color: #282828;
        }

        /* ========== POPULAR ARTISTS ========== */
        .artist-list {
            display: flex;
            gap: 30px;
            overflow-x: auto;
            padding: 0 20px 10px;
            scroll-behavior: smooth;  /* ✅ cuộn mượt */
        }

        .artist-list::-webkit-scrollbar {
            height: 7px;              /* Cho scrollbar nằm ngang */
        }

        .artist-list::-webkit-scrollbar-thumb {
            background-color: #888;
            border-radius: 6px;
        }

        .artist-list::-webkit-scrollbar-track {
            background-color: #181818;
        }

        .artist-item {
            min-width: 100px;
            text-align: center;
            color: #fff;
            flex-shrink: 0;
            cursor: pointer;
        }

        .artist-item img {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            object-fit: cover;
            margin-bottom: 6px;
            transition: transform 0.2s;
        }

        .artist-item p {
            font-size: 14px;
            margin: 0;
        }

        .artist-item:hover img {
            transform: scale(1.05);
        }



        /* Ẩn thanh cuộn ngang nếu không cần */
        body {
            overflow-x: hidden;
        }

        /* Tùy chỉnh scrollbar cho Chrome, Edge, Safari (WebKit) */
        ::-webkit-scrollbar {
            width: 4px;
            /* Độ rộng scrollbar dọc */
            height: 4px;
            /* Độ cao scrollbar ngang */
            background-color: #121212;
            /* Màu nền kênh của scrollbar */
        }

        ::-webkit-scrollbar-thumb {
            background-color: #424242;
            /* Màu của thanh trượt */
            border-radius: 4px;
            /* Bo tròn */
            border: 1px solid #121212;
            /* Tạo viền để phân biệt */
        }

        ::-webkit-scrollbar-thumb:hover {
            background-color: #555;
            /* Màu khi hover */
        }

        ::-webkit-scrollbar-track {
            background-color: #121212;
            /* Màu track */
            border-radius: 4px;
        }

        .trending-list {
            position: relative;
            width: 100%;
            /* Chiếm hết ngang */
            overflow: hidden;
            /* Ẩn phần tràn */
            height: 220px;
            /* Chiều cao tùy bạn, vừa với .trending-item */
            /* Bạn có thể điều chỉnh chiều cao theo nội dung */
        }

        .trending-wrap {
            transition: transform 0.5s ease-in-out;
            position: relative;
            height: 100%;
        }

        .trending-item {
            display: flex;
            gap: 20px;
            margin-right: 20px;
            /* Khoảng cách giữa card */
            background-color: #181818;
            border-radius: 8px;
            padding: 10px;
            text-align: center;
            position: absolute;
            width: 800px;
            opacity: 0;
            transition: opacity 0.5s ease;
            pointer-events: none;
        }
        /* Album part */
        h2 {
            font-size: 25px;
            color: white;
        }
        .album-scroll-container {
            position: relative;
            padding: 10px 0;
            margin-top: 60px;
        }
        .scroll-btn {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            z-index: 10;
            background-color: rgba(0, 0, 0, 0.6);
            color: white;
            border: none;
            font-size: 20px;
            padding: 10px;
            cursor: pointer;
            border-radius: 50%;
        }
        .scroll-btn.left {
            left: 10px;
        }
        .scroll-btn.right {
            right: 10px;
        }
        .scrollable-row {
            display: flex;
            overflow-x: auto;
            overflow-y: hidden;
            white-space: nowrap;
            width: 100%;
            gap: 1rem;
            padding: 0 3rem;
            scroll-behavior: smooth;
        }
        .scrollable-row::-webkit-scrollbar {
            display: none;
        }
        .album-card {
            width: 140px;
            color: #000;
            border: none;
            border-radius: 12px;
            transition: transform 0.3s;
            flex: 0 0 auto;
        }
        .album-card {
            background-color: transparent; /* Card không nền, nếu muốn có thể đổi thành màu nền tổng thể */
            border: none; /* Xóa viền nếu có */
            box-shadow: none; /* Xóa bóng nếu có */
            color: white; /* Cho chữ dễ đọc nếu nền tối */
        }

        .album-img {
            background-color: transparent; /* Xóa nền sau hình */
            border-radius: 12px; /* Tuỳ chọn: bo góc hình */
            width: 140px;
            height: 140px;
            object-fit: cover; /* Đảm bảo ảnh không méo */
        }

        .card-title {
            font-size: 0.9rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        p,span,h5{
            color: #fff !important;
        }
        .mt-2{
            color: #fff !important;
        }
        .text-muted{
            color: #fff !important;
        }
        .comment-content-text{
            color: #fff !important;
        }
        h6{
            color: #fff !important;
        }
        strong{
            color: #fff !important;
        }

        .trending-item {
            display: flex;
            align-items: center;
            gap: 30px;
            padding: 20px;
            height: 100%;
            background-color: #181818;
            border-radius: 10px;
            border: 1px solid #2a2a2a;
            box-shadow: 0 0 10px rgba(0,0,0,0.2);
        }

        .trending-img-wrapper {
            flex-shrink: 0;
        }

        .trending-img-wrapper img {
            width: 180px;
            height: 180px;
            border-radius: 8px;
            object-fit: cover;
        }

        .trending-info {
            flex-grow: 1;
            color: #fff;
        }

        .trending-info h3 {
            font-size: 20px;
            margin-bottom: 8px;
            font-weight: bold;
        }

        .trending-info .artist-name {
            font-size: 16px;
            color: #b3b3b3;
            margin-bottom: 4px;
        }

        .trending-info .track-id {
            font-size: 14px;
            color: #777;

            .main-wrapper {
                width: 100vw;
                max-width: 100%;
                padding: 0;
                margin: 0;
            }

            .main-content {
                width: 100%;
                padding: 0 20px; /* Hoặc 0 nếu muốn sát hoàn toàn */
            }

            .section-header {
                margin: 0 20px 10px; /* Giữ lại padding cho tiêu đề */
            }

            .trending-list,
            .album-scroll-container,
            .artist-list {
                padding-left: 20px;
                padding-right: 20px;
            }

        }

    </style>
    <body>
        <div class="main-wrapper">
            <%-- Include navbar/header --%>
            <%@include file="/WEB-INF/include/header.jsp"%>

            <div class="main-content">

                <%-- Display logout error message if available --%>
                <%
                    String error = (String) request.getAttribute("errorLogout");
                    if (error != null) {
                %>
                <div id="logoutMessageDiv" style="color: red; text-align: center; margin-bottom: 15px;">
                    <%= error%>
                </div>
                <%
                    }
                %>

                <%-- Trending Songs Section --%>
                <% List<Tracks> tracks = (List) request.getAttribute("tracks"); %>
                <section class="trending-section">
                    <div class="section-header">
                        <h2>Trending Songs</h2>
                    </div>
                    <div class="trending-list">
                        <div class="trending-wrap position-relative" style="overflow: hidden; height: 220px;">
                            <% if (tracks != null && !tracks.isEmpty()) {
                                    for (Tracks t : tracks) {
                            %>
                            <div class="trending-item position-absolute w-100 fade-slide"
                                 data-name="<%= t.getName()%>"
                                 data-img="<%= t.getImg()%>"
                                 data-artist="<%= t.getArtist() != null ? t.getArtist().getName() : "Unknown Artist"%>"
                                 data-id="<%= t.getTrackId()%>"
                                 data-file-path="<%= t.getFilePath()%>">

                                <%-- Album image --%>
                                <div class="trending-img-wrapper">
                                    <img src="<%= t.getImg()%>" class="album-img" />
                                </div>

                                <%-- Song name and artist --%>
                                <div class="trending-info text-start">
                                    <h3><%= t.getName()%></h3>
                                    <p class="artist-name"><%= t.getArtist() != null ? t.getArtist().getName() : "Unknown Artist"%></p>
                                </div>
                            </div>
                            <% }
                                } %>
                        </div>
                    </div>
                </section>

                <%-- Popular Artists Section --%>
                <% List<Artists> artists = (List) request.getAttribute("artists"); %>
                <section class="popular-section">
                    <div class="section-header">
                        <h2>Popular artists</h2>
                        <a href="showall?type=artist&title=artist" class="show-all">Show all</a>
                    </div>
                    <div class="artist-list" id="popularArtists">
                        <% if (artists != null && !artists.isEmpty()) {
                                for (Artists ar : artists) {
                        %>
                        <a href="<%= request.getContextPath()%>/artist?id=<%= ar.getArtistId()%>" style="text-decoration: none;">
                            <div class="artist-item">
                                <img src="<%= ar.getImg()%>" class="album-img mx-auto mb-2" alt="Artist image">
                                <p><%= ar.getName()%></p>
                            </div>
                        </a>
                        <% }
                            } %>
                    </div>

                    <%-- Section: All albums (horizontal scroll) --%>
                    <div class="container-fluid mt-4">
                        <div class="section-header">
                            <h2>🎧 Not Just Albums 💥</h2>
                            <a href="showall?type=album&title=album" class="show-all">Show all</a>
                        </div>
                        <small style="color: white">🌌 Beyond genre. Beyond format. Just pure vibe. 🎶</small>

                        <div class="album-scroll-container position-relative my-4">
                            <button onclick="scrollLeftBtn('albumScroll1')" class="scroll-btn left">&lt;</button>
                            <div id="albumScroll1" class="scrollable-row">
                                <% List<Albums> albums = (List<Albums>) request.getAttribute("albumList");
                                    if (albums != null && !albums.isEmpty()) {
                                        for (Albums album : albums) {
                                %>
                                <a href="<%= request.getContextPath()%>/display?id=<%= album.getAlbumId()%>" style="text-decoration: none;">
                                    <div class="card album-card text-center p-2">
                                        <img src="<%= album.getImg()%>" class="album-img mx-auto mb-2" alt="Album image">
                                        <h6 class="card-title mb-1"><%= album.getName()%></h6>
                                        <small class="text-muted text-truncate d-block"><%= album.getArtist().getName()%></small>
                                    </div>
                                </a>
                                <% }
                                } else { %>
                                <p class="text-white">No albums to display.</p>
                                <% } %>
                            </div>
                            <button onclick="scrollRightBtn('albumScroll1')" class="scroll-btn right">&gt;</button>
                        </div>

                        <%-- Section: Top 10 newest albums --%>
                        <div class="section-header">
                            <h2>Born late but still slay 👑</h2>
                            <a href="showall?type=latest&title=latest" class="show-all">Show all</a>
                        </div>
                        <small style="color: white">🌌 Top 10 newest albums 🎶</small>

                        <div class="album-scroll-container position-relative my-4">
                            <button onclick="scrollLeftBtn('albumScroll2')" class="scroll-btn left">&lt;</button>
                            <div id="albumScroll2" class="scrollable-row">
                                <% List<Albums> top10 = (List<Albums>) request.getAttribute("Top10Lastest");
                                    if (top10 != null && !top10.isEmpty()) {
                                        for (Albums album : top10) {
                                %>
                                <a href="<%= request.getContextPath()%>/display?id=<%= album.getAlbumId()%>" style="text-decoration: none;">
                                    <div class="card album-card text-center p-2">
                                        <img src="<%= album.getImg()%>" class="album-img mx-auto mb-2" alt="Album image">
                                        <h6 class="fw-bold text-truncate mb-1"><%= album.getName()%></h6>
                                        <small class="text-muted text-truncate d-block"><%= album.getArtist().getName()%></small>
                                    </div>
                                </a>
                                <% }
                                } else { %>
                                <p class="text-white">No albums to display.</p>
                                <% } %>
                            </div>
                            <button onclick="scrollRightBtn('albumScroll2')" class="scroll-btn right">&gt;</button>
                        </div>

                        <%-- Section: All tracks (must-play) --%>
                        <div class="section-header">
                            <h2>All must-play tracks</h2>
                            <a href="showall?type=track&title=track" class="show-all">Show all</a>
                        </div>
                        <small style="color: white">🌌Put your headphone on 🎶</small>

                        <div class="album-scroll-container position-relative my-4">
                            <button onclick="scrollLeftBtn('albumScroll3')" class="scroll-btn left">&lt;</button>
                            <div id="albumScroll3" class="scrollable-row">
                                <% List<Tracks> allTrack = (List<Tracks>) request.getAttribute("allTrack");
                                    if (allTrack != null && !allTrack.isEmpty()) {
                                        for (Tracks tr : allTrack) {
                                %>
                                <div class="track-item card album-card text-center p-2"
                                     data-name="<%= tr.getName()%>"
                                     data-img="<%= tr.getImg()%>"
                                     data-artist="<%= tr.getArtist() != null ? tr.getArtist().getName() : "Unknown Artist"%>"
                                     data-id="<%= tr.getTrackId()%>"
                                     data-file-path="<%= tr.getFilePath()%>"
                                     style="cursor: pointer;">
                                    <img src="<%= tr.getImg()%>" class="album-img mx-auto mb-2" alt="Album image">
                                    <h6 class="fw-bold text-truncate mb-1"><%= tr.getName()%></h6>
                                    <small class="text-muted text-truncate d-block">
                                        <%= tr.getArtist() != null ? tr.getArtist().getName() : "Unknown Artist"%>
                                    </small>
                                </div>
                                <% }
                                } else { %>
                                <p class="text-white">No tracks available.</p>
                                <% } %>
                            </div>
                            <button onclick="scrollRightBtn('albumScroll3')" class="scroll-btn right">&gt;</button>
                        </div>
                    </div>
                </section>

                <%-- Include footer / right player panel --%>
                <%@include file="/WEB-INF/include/rightcontent.jsp"%>
            </div>
        </div>




        <script>
// Get session data for user ID and type (e.g., "user" or "artist")
            const loggedUserId = '<c:out value="${sessionScope.userId}" default=""/>';
            const userType = '<c:out value="${sessionScope.userType}" default="guest"/>';

// Store these values globally
            window.loggedUserId = loggedUserId;
            window.userType = userType;

// Horizontal scroll buttons for album/track sections
            function scrollLeftBtn(id) {
                const el = document.getElementById(id);
                el.scrollBy({left: -300, behavior: 'smooth'});
            }
            function scrollRightBtn(id) {
                const el = document.getElementById(id);
                el.scrollBy({left: 300, behavior: 'smooth'});
            }

// Auto-slide feature for trending items
            const trendingItems = document.querySelectorAll(".trending-item");
            let current = 0;

// Display one trending item at a time
            function showTrendingItem(index) {
                trendingItems.forEach((item, i) => {
                    item.classList.toggle("active", i === index);
                });
            }

// Set interval to rotate trending songs
            setInterval(() => {
                current = (current + 1) % trendingItems.length;
                showTrendingItem(current);
            }, 3000);

            showTrendingItem(current); // Initialize

// Prepare all track data for the audio player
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
            window.allTracks = allTracksData;

// Add click listeners when the page is fully loaded
            document.addEventListener('DOMContentLoaded', () => {
                document.querySelectorAll('.track-item').forEach(item =>
                    item.addEventListener('click', () => handleClick(item))
                );

                document.querySelectorAll('.trending-item').forEach(item =>
                    item.addEventListener('click', () => handleClick(item))
                );

                attachCommentFormHandler();
                bindEditButtons();
                bindDeleteButtons();
                bindCancelEditButton();
            });

// Handle when a user clicks on a track
            function handleClick(el) {
                const trackId = el.dataset.id;
                const name = el.dataset.name;
                const artist = el.dataset.artist;
                const img = el.dataset.img;
                const file = el.dataset.filePath;
                playTrackAndDisplay(Number(trackId), name, artist, file, img);
            }

// Load the comment + rating panel (right side)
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

// Handle comment form submission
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
                        return alert('Please enter content.');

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
                                } else {
                                    alert('Error: ' + data.message);
                                }
                            })
                            .catch(err => {
                                console.error(err);
                                alert('Failed to submit comment.');
                            });
                }
            }

// Display the comments under a track
            function renderComments(comments) {
                const container = document.getElementById('commentsContainer');
                container.innerHTML = '';
                if (!comments || comments.length === 0) {
                    container.innerHTML = '<p class="text-muted" id="noCommentsMessage">No comments yet.</p>';
                    return;
                }
                comments.forEach(cm => container.append(createCommentElement(cm)));
                bindEditButtons();
                bindDeleteButtons();
                bindCancelEditButton();
            }

// Create HTML element for one comment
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

                // Only show edit/delete buttons if the logged user is the author
                const isUserComment = comment.user && window.userType === 'user' &&
                        String(window.loggedUserId) === String(comment.user.userId);
                const isArtistComment = comment.artist && window.userType === 'artist' &&
                        String(window.loggedUserId) === String(comment.artist.artistId);
                if (isUserComment || isArtistComment) {
                    const editBtn = document.createElement('button');
                    editBtn.type = 'button';
                    editBtn.className = 'btn btn-primary btn-sm ms-2 edit-comment-btn';
                    editBtn.textContent = 'Edit';
                    editBtn.dataset.commentId = comment.commentId;
                    editBtn.dataset.commentContent = comment.content;

                    const delBtn = document.createElement('button');
                    delBtn.type = 'button';
                    delBtn.className = 'btn btn-link btn-sm p-0 ms-1 delete-comment-btn';
                    delBtn.style.color = '#dc3545';
                    delBtn.textContent = 'Delete';

                    header.append(editBtn, delBtn);
                }

                const contentDiv = document.createElement('div');
                contentDiv.className = 'comment-content-text';
                contentDiv.textContent = comment.content;

                wrapper.append(header, contentDiv);
                return wrapper;
            }

// Bind edit buttons to their event
            function bindEditButtons() {
                document.querySelectorAll('.edit-comment-btn').forEach(btn => {
                    btn.onclick = () => startEditComment(
                                btn.dataset.commentId,
                                btn.dataset.commentContent
                                );
                });
            }

// Bind delete buttons to delete confirmation and action
            function bindDeleteButtons() {
                document.querySelectorAll('.delete-comment-btn').forEach(btn => {
                    btn.onclick = () => {
                        if (!confirm('Are you sure you want to delete this comment?'))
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
                                        alert('Delete failed: ' + data.message);
                                    }
                                })
                                .catch(err => {
                                    console.error(err);
                                    alert('Delete error.');
                                });
                    };
                });
            }

// Cancel editing comment and reset form
            function bindCancelEditButton() {
                const cancelBtn = document.getElementById('cancelEditBtn');
                if (cancelBtn) {
                    cancelBtn.onclick = resetCommentForm;
                }
            }

// Set form values for editing a comment
            function startEditComment(id, content) {
                document.getElementById('commentContent').value = content;
                document.getElementById('commentAction').value = 'edit';
                document.getElementById('commentIdForEdit').value = id;
                document.getElementById('submitCommentBtn').innerText = 'Update';
                document.getElementById('cancelEditBtn').style.display = 'inline-block';
            }

// Reset the comment form to default state
            function resetCommentForm() {
                document.getElementById('commentContent').value = '';
                document.getElementById('commentAction').value = 'add';
                document.getElementById('commentIdForEdit').value = '';
                document.getElementById('submitCommentBtn').innerText = 'Submit';
                document.getElementById('cancelEditBtn').style.display = 'none';
            }

// Submit rating for the current track
            document.addEventListener('DOMContentLoaded', () => {
                window.submitRating = function (value) {
                    if (userType === 'artist') {
                        alert("Sorry, artists cannot rate tracks.");
                        return;
                    }

                    const form = document.getElementById("ratingForm");
                    const formData = new URLSearchParams(new FormData(form));

                    fetch("rate", {
                        method: "POST",
                        headers: {"Content-Type": "application/x-www-form-urlencoded"},
                        body: formData.toString()
                    })
                            .then(() => {
                                // Refresh right content after rating
                                submitRightContent(
                                        document.getElementById("currentTrackNameInput").value,
                                        document.getElementById("trackImgInput").value,
                                        document.getElementById("currentTrackArtistInput").value,
                                        document.getElementById("currentTrackId").value
                                        );
                            })
                            .catch(err => {
                                console.error("Error submitting rating:", err);
                                alert("An error occurred while rating.");
                            });
                };
            });


        </script>


        <%@include file="/WEB-INF/include/footer.jsp"%>


    </body>

</html>
