
<%@page import="java.util.List"%>
<%@page import="model.Tracks"%>
<%@page import="model.Albums"%>
<%@page import="model.Artists"%>
<%@page import="dao.TrackDAO"%>
<%@page import="dao.AlbumDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8" />
        <title>Artist Page - ${artist.name}</title>
        <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/img/spotify-24.png" />
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/footer.css"/>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" />
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />

        <style>
            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap');

            :root {
                --background-color: #0d1117;
                --surface-color: rgba(22, 27, 34, 0.75); /* Semi-transparent for glass effect */
                --primary-color: #1DB954; /* Spotify Green */
                --primary-color-darker: #1AA34A;
                --text-color: #e6e6e6;
                --text-color-darker: #a7a7a7;
                --border-color: #30363d;
                --font-family: 'Inter', sans-serif;
            }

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

            body {
                background-color: var(--background-color);
                color: var(--text-color);
                font-family: var(--font-family);
                overflow-x: hidden;
            }

            body::before {
                content: '';
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background-image: radial-gradient(circle at 20% 25%, var(--primary-color), transparent 35%),
                    radial-gradient(circle at 80% 75%, #1f242c, transparent 35%);
                background-size: 200% 200%;
                animation: aurora 15s ease-in-out infinite;
                filter: blur(100px);
                opacity: 0.2;
                z-index: -1;
            }

            /* Header placeholder style */
            .header-placeholder {
                background: rgba(13, 17, 23, 0.5);
                backdrop-filter: blur(10px);
                padding: 1rem;
                color: white;
                text-align: center;
                border-bottom: 1px solid var(--border-color);
                position: sticky;
                top: 0;
                z-index: 1000;
            }

            .artist-banner {
                height: 400px;
                position: relative;
                display: flex;
                align-items: flex-end;
                padding: 2rem;
                background-size: cover;
                background-position: center;
            }

            .artist-banner::before {
                content: '';
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: linear-gradient(to top, rgba(0,0,0,0.9) 10%, rgba(0,0,0,0.1) 100%);
            }

            .banner-content {
                position: relative;
                z-index: 2;
            }

            .main-content {
                background: var(--surface-color);
                border-top: 1px solid var(--border-color);
                backdrop-filter: blur(30px);
                -webkit-backdrop-filter: blur(30px);
                padding: 2rem;
                margin: -50px 2rem 2rem 2rem;
                border-radius: 16px;
                position: relative;
                z-index: 5;
            }

            /* --- Add Button --- */
            .add-button {
                background: var(--primary-color);
                color: white;
                font-weight: 600;
                border: none;
                border-radius: 50px;
                transition: all 0.3s ease;
            }
            .add-button:hover {
                background: var(--primary-color-darker);
                transform: scale(1.05);
                color: white;
            }
            .modern-dropdown {
                background: var(--surface-color) !important;
                backdrop-filter: blur(15px) !important;
                -webkit-backdrop-filter: blur(15px) !important;
                border: 1px solid var(--border-color) !important;
                border-radius: 8px !important;
                padding: 0.5rem !important;
            }
            .modern-dropdown .dropdown-item {
                color: var(--text-color);
                transition: all 0.2s ease;
                border-radius: 4px;
            }
            .modern-dropdown .dropdown-item:hover, .modern-dropdown .dropdown-item:focus {
                background-color: rgba(255, 255, 255, 0.1);
                color: var(--primary-color);
            }

            /* --- Tracks List --- */
            .track-list-header, .track-item {
                display: grid;
                grid-template-columns: 30px 4fr 2fr 1fr 2fr 100px;
                gap: 1rem;
                padding: 1rem 1.5rem;
                align-items: center;
                border-bottom: 1px solid var(--border-color);
                transition: background-color 0.3s ease;
            }
            .track-list-header {
                color: var(--text-color-darker);
                font-weight: 600;
                text-transform: uppercase;
                font-size: 0.8rem;
            }
            .track-item {
                border-radius: 8px;
                border-bottom: none;
            }
            .track-item:hover {
                background-color: rgba(255, 255, 255, 0.05);
            }
            .track-item .track-title {
                font-weight: 600;
            }
            .track-item img.track-cover {
                width: 40px;
                height: 40px;
                border-radius: 4px;
                margin-right: 1rem;
            }
            .track-actions {
                text-align: right;
            }


            /* --- Album Cards --- */
            .album-card {
                background: rgba(30, 41, 59, 0.5); /* A slightly different dark shade */
                border: 1px solid transparent;
                border-radius: 12px;
                overflow: hidden;
                transition: all 0.3s ease;
                position: relative;
            }
            .album-card:hover {
                transform: translateY(-5px);
                border-color: var(--border-color);
                box-shadow: 0 10px 30px rgba(0,0,0,0.5);
            }
            .album-card img {
                transition: transform 0.4s ease;
            }
            .album-card:hover img {
                transform: scale(1.1);
            }
            .album-card .card-body {
                background: linear-gradient(to top, rgba(0,0,0,0.9) 30%, transparent 100%);
                position: absolute;
                bottom: 0;
                left: 0;
                right: 0;
            }
            .album-card .card-title {
                font-weight: 600;
                color: white;
            }
            .card-text{
                color: white !important;
            }

            /* --- Modal --- */
            .modal-content {
                background: var(--surface-color) !important;
                backdrop-filter: blur(20px);
                border: 1px solid var(--border-color);
                color: var(--text-color);
                border-radius: 16px;
            }
            .modal-header, .modal-footer {
                border-bottom-color: var(--border-color);
                border-top-color: var(--border-color);
            }
            .btn-close {
                filter: invert(1) grayscale(100%) brightness(200%);
            }

            /* --- Utilities --- */
            .section-title {
                font-weight: 700;
                margin-bottom: 1.5rem;
            }
            .show-all-link {
                color: var(--text-color-darker);
                font-weight: 600;
                text-decoration: none;
                transition: color 0.2s;
            }
            .show-all-link:hover {
                color: var(--primary-color);
            }
            .notyet{
                color: white !important;
            }
        </style>
    </head>
    <body>
        <%-- Use your actual header include --%>

        <%@include file="/WEB-INF/include/header.jsp"%> 
        <div>
            <c:choose>
                <c:when test="${empty artist}">
                    <p class="container text-center mt-5">Khong ton tai nghe si co id ${id}</p>
                </c:when>
                <c:otherwise>

                    <div class="artist-banner" style="background-image: url('${artist.img}');">
                        <div class="container-fluid banner-content text-white">
                            <h1 class="display-3 fw-bold">${artist.name}</h1>
                            <p class="lead">Artist Profile</p>
                        </div>
                    </div>

                    <div class="main-content">
                        <div class="d-flex justify-content-end mb-4">
                            <c:if test="${sessionScope.userName == artist.userName}">
                                <div class="dropdown">
                                    <button class="btn add-button dropdown-toggle px-4 py-2" type="button"
                                            id="newDropdown" data-bs-toggle="dropdown" aria-expanded="false">
                                        <i class="bi bi-plus-circle-fill me-2"></i> Add New
                                    </button>
                                    <form action="artist" method="get">
                                        <ul class="dropdown-menu dropdown-menu-end modern-dropdown" aria-labelledby="newDropdown">
                                            <li>
                                                <button type="submit" name="view" value="album" class="dropdown-item">
                                                    <i class="bi bi-journal-album me-2"></i> Add New Album
                                                </button>
                                            </li>
                                            <li>
                                                <button type="submit" name="view" value="single" class="dropdown-item">
                                                    <i class="bi bi-music-note me-2"></i> Add New Single
                                                </button>
                                            </li>
                                        </ul>
                                    </form>
                                </div>
                            </c:if>
                        </div>






                        <section class="your-tracks mb-5">
                            <h2 class="section-title">All Releases</h2>
                            <div class="track-list">
                                <div class="track-list-header d-none d-md-grid">
                                    <div>#</div>
                                    <div>Title</div>
                                    <div>Artist</div>
                                    <div>Views</div>
                                    <div>Album</div>
                                    <c:if test="${sessionScope.userName == artist.userName}">
                                        <div class="track-actions">Actions</div>
                                    </c:if>
                                </div>

                                <c:forEach var="tr" items="${allTracks}" varStatus="st">
                                    <div class="track-item"
                                         data-name="${fn:escapeXml(tr.name)}"
                                         data-img="${fn:escapeXml(tr.img)}"
                                         data-artist="${fn:escapeXml(tr.artist.name)}"
                                         data-id="${tr.trackId}"
                                         data-file-path="${tr.filePath}"
                                         onclick="handleClick(this)"
                                         style="cursor: pointer;">
                                        <div>${st.index + 1}</div>
                                        <div class="d-flex align-items-center">
                                            <img src="${tr.img}" class="track-cover d-none d-md-block" alt="cover">
                                            <span class="track-title">${tr.name}</span>
                                        </div>
                                        <div class="track-title">${tr.artist.name}</div>
                                        <div class="track-title">${tr.viewCount}</div>
                                        <div class="track-title">${tr.album.name}</div>
                                        <div class="track-actions">
                                            <c:if test="${sessionScope.userName == artist.userName}">
                                                <form method="get" action="${pageContext.request.contextPath}/artist" class="d-inline">
                                                    <input type="hidden" name="trackId" value="${tr.trackId}" />
                                                    <button type="submit" name="view" value="editTrack" class="btn btn-sm btn-outline-light me-1" title="Edit">
                                                        <i class="bi bi-pencil"></i>
                                                    </button>
                                                    <button type="submit" name="view" value="deleteTrack" class="btn btn-sm btn-outline-danger" title="Delete">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </div>
                                </c:forEach>

                                <c:if test="${empty allTracks}">
                                    <div class="notyet text-center text-muted p-5">You have no tracks yet.</div>
                                </c:if>
                            </div>
                        </section>

                        <section class="discography">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h2 class="section-title mb-0">Discography</h2>
                            </div>
                            <div class="row g-4">
                                <c:forEach var="al" items="${albumList}" varStatus="st">
                                    <%-- Logic to show 6 by default, or all if requested --%>
                                    <c:if test="${param.view == 'allAlbums' or st.index < 6}">
                                        <div class="col-6 col-md-4 col-lg-2">
                                            <a href="${pageContext.request.contextPath}/artist?id=${artist.artistId}&view=albumTracks&albumId=${al.albumId}"
                                               class="text-decoration-none text-white">
                                                <div class="card album-card h-100">
                                                    <img src="${al.img}" class="card-img-top" alt="${al.name}">
                                                    <div class="card-body p-3">
                                                        <h6 class="card-title text-truncate">${al.name}</h6>
                                                        <p class="card-text small text-muted mb-0">${al.uploadDate}</p>
                                                    </div>
                                                </div>
                                            </a>
                                        </div>
                                    </c:if>
                                </c:forEach>
                            </div>
                        </section>
                    </div>

                    <div class="modal fade" id="tracksModal" tabindex="-1" aria-labelledby="tracksModalLabel">
                        <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <h5 class="modal-title" id="tracksModalLabel">${currentAlbum.name}</h5>
                                    <c:if test="${sessionScope.userName == artist.userName}">
                                        <div class="dropdown">
                                            <button class="btn btn-link text-white text-decoration-none" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                                                <i class="bi bi-three-dots-vertical fs-5"></i>
                                            </button>
                                            <ul class="dropdown-menu dropdown-menu-end modern-dropdown">
                                                <li>
                                                    <a class="dropdown-item" href="${pageContext.request.contextPath}/artist?albumId=${currentAlbum.albumId}&view=editAlbum">
                                                        <i class="bi bi-pencil-square me-2"></i> Edit Album
                                                    </a>
                                                </li>
                                                <li>
                                                    <a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/artist?albumId=${currentAlbum.albumId}&view=deleteAlbum">
                                                        <i class="bi bi-trash-fill me-2"></i> Delete Album
                                                    </a>
                                                </li>
                                            </ul>
                                        </div>
                                    </c:if>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                </div>
                                <div class="modal-body">
                                    <%-- The table inside the modal can be restyled too, or use Bootstrap's dark table --%>
                                    <table class="table table-dark table-hover align-middle">
                                        <thead>
                                            <tr><th>#</th><th>Title</th><th>Views</th><th>Duration</th></tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="t" items="${listTracks}" varStatus="st">
                                                <tr>
                                                    <td>${st.index + 1}</td>
                                                    <td>${t.name}</td>
                                                    <td>${t.viewCount}</td>
                                                    <td>${t.duration}</td>
                                                </tr>
                                            </c:forEach>
                                            <c:if test= "${sessionScope.userName == artist.userName}">
                                                <tr>
                                                    <td colspan="4" class="text-center pt-3">
                                                        <a href="${pageContext.request.contextPath}/artist?view=addTrack&albumId=${currentAlbum.albumId}" class="btn btn-success">
                                                            <i class="bi bi-plus-circle"></i> Add Track to this Album
                                                        </a>
                                                    </td>
                                                </tr>
                                            </c:if>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>



            <script>
                const loggedUserId = '<c:out value="${sessionScope.userId}" default=""/>';
                const userType = '<c:out value="${sessionScope.userType}" default="guest"/>';
                const role = '<c:out value="${sessionScope.role}" default="guest"/>';

                window.loggedUserId = loggedUserId;
                window.userType = userType;



                const allTracksData = [];
                <%
                    // Lấy lại danh sách allTrack vì nó có thể đã bị dùng ở trên
                    List<model.Tracks> tracksForJs = (List<model.Tracks>) request.getAttribute("allTracks");
                    if (tracksForJs != null && !tracksForJs.isEmpty()) {
                        for (model.Tracks tr : tracksForJs) {
                            System.out.println("DEBUG SERVER: tracksForJs (displayList) is NOT null or empty in main.jsp! Size: " + tracksForJs.size());
                            // Xây dựng đường dẫn ảnh và nhạc tương tự như bạn đang làm trong HTML
                            String jsAlbumImagePath = tr.getImg();
                            if (jsAlbumImagePath == null || jsAlbumImagePath.isEmpty()) {
                                jsAlbumImagePath = request.getContextPath() + "/images/default-album.png";
                            }
                            String jsTrackAudioSource = tr.getFilePath(); // Giả định getFilePath() là URL đầy đủ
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
                    } else {
                        System.out.println("DEBUG SERVER: tracksForJs (displayList) IS null or empty in main.jsp!");
                    }
                %>
                // Đặt biến này vào window để footer.js có thể truy cập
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
                // Hàm public để các phần khác của trang gọi khi click bài hát
                window.playTrackAndDisplay = function (trackId, trackName, artistName, trackSource, albumImg) {
                    console.log(`playTrackAndDisplay được gọi cho Track ID: ${trackId}`);
                    // Tìm vị trí của bài hát trong danh sách allTracks
                    const foundIndex = allTracks.findIndex(t => t.trackId === trackId);
                    console.log("allTracks:", allTracks);
                    console.log("foundIndex trong allTracks:", foundIndex);

                    if (foundIndex !== -1) {
                        // Nếu tìm thấy, cập nhật currentTrackIndex và playlist hiện tại
                        currentPlaylist = isShuffling ? [...shuffledTracks] : [...allTracks];
                        console.log("currentPlaylist sau khi cập nhật (có/không shuffle):", currentPlaylist);

                        // Nếu đang shuffle, cần tìm vị trí của bài hát này trong shuffledTracks
                        if (isShuffling) {
                            currentTrackIndex = currentPlaylist.findIndex(t => t.trackId === trackId);
                            console.log("Đang shuffle. currentTrackIndex trong shuffledTracks:", currentTrackIndex);
                        } else {
                            currentTrackIndex = foundIndex;
                            console.log("Không shuffle. currentTrackIndex trong allTracks:", currentTrackIndex);
                        }
                        playTrack(currentTrackIndex); // Phát bài hát
                    } else {
                        console.warn("Bài hát được phát không có trong allTracks. Không thể thiết lập playlist cho Next/Prev.");
                        // Nếu bài hát không có trong allTracks (ví dụ: phát một bài duy nhất từ đâu đó)
                        // Cập nhật thông tin và phát, nhưng không thiết lập currentTrackIndex cho next/prev
                        songTitleDisplay.textContent = trackName;
                        artistNameDisplay.textContent = artistName;
                        playerCoverImage.src = albumImg;
                        audioPlayer.src = trackSource;
                        audioPlayer.play();
                        playPauseIcon.src = CONTEXT_PATH + '/img/pause.png';
                        currentTrackIndex = -1; // Đặt về -1 để báo hiệu không thuộc playlist
                        currentPlaylist = []; // Xóa playlist hiện tại
                    }
                };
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
            <%@include file="/WEB-INF/include/rightcontent.jsp"%> 
        </div>
        <%-- Use your actual footer include --%>
        <%@include file="/WEB-INF/include/footer.jsp"%> 
    </body>
</html>