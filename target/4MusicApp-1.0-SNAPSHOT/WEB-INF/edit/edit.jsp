

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Edit Track</title>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/color-thief/2.3.2/color-thief.umd.js"></script>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">

        <style>
            /* --- COPY CSS TỪ TRANG EDIT ALBUM VÀO ĐÂY --- */
            :root {
                --background-color: #0d1117;
                --surface-color: rgba(22, 27, 34, 0.85);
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

            @keyframes fadeIn {
                from {
                    opacity: 0;
                    transform: translateY(20px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            body {
                background-color: var(--background-color);
                color: var(--text-color);
                font-family: var(--font-family);
                display: flex;
                justify-content: center;
                align-items: center;
                min-height: 100vh;
                margin: 0;
                padding: 40px 0;
                overflow-x: hidden;
                transition: background 1.5s ease-in-out;
            }

            body::before {
                content: '';
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background-image: radial-gradient(circle at 20% 25%, var(--primary-color), transparent 25%),
                    radial-gradient(circle at 80% 75%, #1f242c, transparent 25%);
                background-size: 200% 200%;
                animation: aurora 15s ease-in-out infinite;
                filter: blur(80px);
                opacity: 0.3;
                z-index: -1;
                transition: background-image 1.5s ease-in-out;
            }

            .edit-track-card {
                width: 100%;
                max-width: 850px;
                background: var(--surface-color);
                border: 1px solid var(--border-color);
                border-radius: 16px;
                backdrop-filter: blur(25px);
                -webkit-backdrop-filter: blur(25px);
                box-shadow: 0 16px 50px rgba(0, 0, 0, 0.6);
                display: flex;
                overflow: hidden;
                animation: fadeIn 0.8s ease-out forwards;
            }

            .track-art-section {
                flex: 1;
                padding: 40px;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                border-right: 1px solid var(--border-color);
                position: relative;
            }

            .track-art-uploader {
                width: 250px;
                height: 250px;
                border-radius: 12px;
                background-color: #0d1117;
                position: relative;
                cursor: pointer;
                overflow: hidden;
                box-shadow: 0 8px 24px rgba(0,0,0,0.5);
                transition: transform 0.3s ease, box-shadow 0.3s ease;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .track-art-uploader:hover {
                transform: scale(1.05);
                box-shadow: 0 12px 30px rgba(0,0,0,0.6);
            }

            #track-art-preview img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                transition: transform 0.4s ease;
            }

            .track-art-uploader:hover #track-art-preview img {
                transform: scale(1.1);
            }

            .upload-overlay {
                position: absolute;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0,0,0,0.6);
                display: flex;
                align-items: center;
                justify-content: center;
                opacity: 0;
                transition: opacity 0.3s ease;
            }

            .track-art-uploader:hover .upload-overlay {
                opacity: 1;
            }

            .upload-overlay i {
                color: white;
                font-size: 3em;
            }

            /* Ẩn input file gốc */
            .hidden-file-input {
                display: none;
            }

            .form-section {
                flex: 1.5;
                padding: 40px;
                display: flex;
                flex-direction: column;
                justify-content: space-between;
            }

            h1 {
                font-size: 2.2rem;
                font-weight: 700;
                margin: 0 0 10px 0;
                color: #fff;
            }

            .subtitle {
                font-size: 1rem;
                color: var(--text-color-darker);
                margin-bottom: 30px;
            }

            .form-group {
                margin-bottom: 25px;
            }
            .form-label {
                display: block;
                margin-bottom: 10px;
                font-size: 0.9rem;
                font-weight: 600;
                color: var(--text-color-darker);
            }

            .form-control {
                box-sizing: border-box;
                width: 100%;
                padding: 14px 16px;
                background-color: rgba(13, 17, 23, 0.8);
                border: 1px solid var(--border-color);
                border-radius: 8px;
                color: var(--text-color);
                font-size: 1rem;
                font-family: var(--font-family);
                transition: border-color 0.2s, box-shadow 0.2s;
            }

            .form-control:focus {
                outline: none;
                border-color: var(--primary-color);
                box-shadow: 0 0 15px rgba(29, 185, 84, 0.3);
            }

            .file-input-label {
                display: flex;
                align-items: center;
                padding: 14px 16px;
                background-color: rgba(13, 17, 23, 0.8);
                border: 1px solid var(--border-color);
                border-radius: 8px;
                cursor: pointer;
                transition: border-color 0.2s, box-shadow 0.2s;
            }

            .file-input-label:hover {
                border-color: var(--primary-color);
            }

            .file-input-label i {
                margin-right: 12px;
                color: var(--text-color-darker);
            }

            .file-name-display {
                margin-top: 8px;
                font-size: 0.85rem;
                color: var(--text-color-darker);
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
            }

            .actions {
                margin-top: auto; /* Đẩy nút xuống dưới cùng */
                display: flex;
                flex-direction: column;
                align-items: center;
            }

            .btn-submit {
                background: var(--primary-color);
                color: #fff;
                border: none;
                padding: 15px;
                border-radius: 50px;
                font-weight: 700;
                font-size: 1rem;
                cursor: pointer;
                transition: background-color 0.2s, transform 0.2s, box-shadow 0.3s;
                width: 100%;
                box-shadow: 0 4px 20px rgba(29, 185, 84, 0.3);
            }

            .btn-submit:hover {
                background: var(--primary-color-darker);
                transform: translateY(-3px);
                box-shadow: 0 7px 25px rgba(29, 185, 84, 0.4);
            }

            .back-link {
                color: #b3b3b3;
                text-decoration: none;
                text-align: center;
                margin-top: 20px;
            }
            .back-link:hover {
                color: #fff;
            }
            /* Spotify‑FX style error toast */
            .error-box {
                position: fixed;
                top: 30px;
                left: 50%;
                transform: translateX(-50%);
                background: rgba(255, 0, 0, 0.1);
                border: 1px solid #ff4d4f;
                color: #ff4d4f;
                backdrop-filter: blur(10px);
                padding: 12px 20px;
                border-radius: 12px;
                font-family: var(--font-family);
                font-size: 0.95rem;
                box-shadow: 0 4px 20px rgba(0,0,0,0.3);
                opacity: 0;
                animation: toastIn 0.5s forwards, toastOut 0.5s ease-in 4.5s forwards;
                z-index: 2000;
                max-width: calc(100% - 40px);
                text-align: center;
            }

            @keyframes toastIn {
                from {
                    opacity: 0;
                    transform: translate(-50%, -10px);
                }
                to   {
                    opacity: 1;
                    transform: translate(-50%, 0);
                }
            }
            @keyframes toastOut {
                to   {
                    opacity: 0;
                }
            }
        </style>
    </head>
    <!-- Error box ẩn sẵn -->
    <c:if test="${not empty error}">
        <div id="errorBox" class="error-box">${fn:escapeXml(error)}</div>
    </c:if>
    <body id="page-body">

        <div class="edit-track-card">
            <form method="post" action="${pageContext.request.contextPath}/artist?view=editTrack" enctype="multipart/form-data" style="display: flex; width: 100%;">

                <input type="hidden" name="existingAlbumId" value="${existingAlbumId}" />
                <input type="hidden" name="trackId" value="${trackId}" />

                <section class="track-art-section">
                    <div class="track-art-uploader" id="trackArtUploader">
                        <div id="track-art-preview">
                            <img id="previewImage" src="${img}" alt="Current Track Art" />
                        </div>
                        <div class="upload-overlay">
                            <i class="fas fa-camera"></i>
                        </div>
                    </div>
                    <input type="file" name="trackImg" id="trackArtInput" class="hidden-file-input" accept="image/*" />
                </section>

                <section class="form-section">
                    <div>
                        <h1>Edit Track</h1>
                        <p class="subtitle">Update track details, audio and cover art.</p>
                    </div>

                    <div class="form-group">
                        <label for="name" class="form-label">Track Name</label>
                        <input type="text" name="name" id="name" class="form-control" value="${name}" required />
                    </div>

                    <div class="form-group">
                        <label for="trackFile" class="form-label">MP3 File</label>
                        <input type="file" name="trackFile" id="trackFile" class="hidden-file-input" accept="audio/mp3,audio/*" />
                        <label for="trackFile" class="file-input-label">
                            <i class="fas fa-music"></i>
                            <span id="track-file-name">Choose new MP3 file (optional)</span>
                        </label>
                    </div>

                    <div class="actions">
                        <button type="submit" class="btn-submit">Save Changes</button>
                        <a href="artist" class="back-link">← Back to Home</a>
                    </div>
                </section>

            </form>
        </div>

        <script>
            const colorThief = new ColorThief();
            const uploader = document.getElementById('trackArtUploader');
            const artFileInput = document.getElementById('trackArtInput');
            const previewImage = document.getElementById('previewImage');
            const pageBody = document.getElementById('page-body');

            // --- Event Listeners cho việc upload ảnh ---
            uploader.addEventListener('click', () => artFileInput.click());
            artFileInput.addEventListener('change', handleArtFileSelect);

            // --- Event Listener cho input file audio ---
            const audioFileInput = document.getElementById('trackFile');
            const audioFileNameSpan = document.getElementById('track-file-name');
            audioFileInput.addEventListener('change', (event) => {
                if (event.target.files.length > 0) {
                    audioFileNameSpan.textContent = event.target.files[0].name;
                } else {
                    audioFileNameSpan.textContent = 'Choose new MP3 file (optional)';
                }
            });

            /**
             * Xử lý khi người dùng chọn file ảnh mới
             */
            function handleArtFileSelect(event) {
                const file = event.target.files[0];
                if (!file || !file.type.startsWith('image/'))
                    return;

                const reader = new FileReader();
                reader.onload = function (e) {
                    const imageUrl = e.target.result;
                    // Cập nhật ảnh preview
                    previewImage.src = imageUrl;

                    // Khi ảnh đã load xong, lấy màu và cập nhật nền
                    previewImage.onload = () => {
                        const dominantColor = colorThief.getColor(previewImage);
                        updateDynamicBackground(dominantColor);
                    };
                };
                reader.readAsDataURL(file);
            }

            /**
             * Cập nhật màu nền aurora dựa trên màu chủ đạo của ảnh
             * @param {Array<number>} rgb - Mảng màu [r, g, b].
             */
            function updateDynamicBackground(rgb) {
                const [r, g, b] = rgb;
                const newAurora = `radial-gradient(circle at 20% 25%, rgba(${r},${g},${b}, 0.7), transparent 35%), 
                                   radial-gradient(circle at 80% 75%, #1f242c, transparent 35%)`;

                // Tìm rule CSS của body::before và cập nhật nó
                // Giả định rằng đây là rule thứ 2 trong stylesheet đầu tiên.
                // Cách này có thể không ổn định nếu bạn thêm rule mới vào trước nó.
                try {
                    const styleSheet = document.styleSheets[0];
                    // Tìm đúng rule thay vì giả định vị trí
                    const beforeRule = Array.from(styleSheet.cssRules).find(rule => rule.selectorText === 'body::before');
                    if (beforeRule) {
                        beforeRule.style.setProperty('background-image', newAurora);
                    }
                } catch (e) {
                    console.error("Could not update dynamic background:", e);
                }
            }

            // Lấy màu từ ảnh mặc định khi tải trang
            window.addEventListener('load', () => {
                // Đảm bảo ảnh đã được tải xong hoàn toàn
                if (previewImage.complete) {
                    try {
                        const dominantColor = colorThief.getColor(previewImage);
                        updateDynamicBackground(dominantColor);
                    } catch (e) {
                        console.error("ColorThief error on initial load:", e);
                    }
                } else {
                    previewImage.addEventListener('load', function () {
                        try {
                            const dominantColor = colorThief.getColor(previewImage);
                            updateDynamicBackground(dominantColor);
                        } catch (e) {
                            console.error("ColorThief error on image 'load' event:", e);
                        }
                    });
                }
            });
        </script>
        <script>
            const errorMsg = "${fn:escapeXml(error)}";
            if (errorMsg) {
                const box = document.getElementById('errorBox');
                box.textContent = errorMsg;
                // animation fadeIn sẽ tự bật, fadeOut sẽ tự ẩn
            }
        </script>
    </body>
</html>