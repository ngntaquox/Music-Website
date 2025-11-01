<%-- 
    Document   : editAlbum
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Edit Album - Spotify FX</title>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/color-thief/2.3.2/color-thief.umd.js"></script>
        <style>
            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap');
            @import url('https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css');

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
                height: 100vh;
                margin: 0;
                overflow: hidden;
                transition: background 1.5s ease-in-out;
            }

            body::before {
                content: '';
                position: absolute;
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

            .edit-album-card {
                width: 100%;
                max-width: 800px;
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

            .album-art-section {
                flex: 1;
                padding: 30px;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                border-right: 1px solid var(--border-color);
                position: relative;
            }

            .album-art-uploader {
                width: 250px;
                height: 250px;
                border-radius: 12px;
                background-color: #0d1117;
                position: relative;
                cursor: pointer;
                overflow: hidden;
                box-shadow: 0 8px 24px rgba(0,0,0,0.5);
                transition: transform 0.3s ease, box-shadow 0.3s ease;
            }

            #album-art-preview {
                width: 100%;
                height: 100%;
                transition: transform 0.4s ease;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            #album-art-preview img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }


            .album-art-uploader:hover #album-art-preview {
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

            .album-art-uploader:hover .upload-overlay {
                opacity: 1;
            }

            .play-icon {
                color: white;
                font-size: 4em;
                text-shadow: 0 0 15px rgba(0,0,0,0.5);
                transition: transform 0.3s ease, opacity 0.3s ease;
            }

            .album-art-uploader:hover .play-icon {
                transform: scale(1.1);
            }

            #albumArtInput {
                display: none;
            }

            .form-section {
                flex: 1.5;
                padding: 40px;
                display: flex;
                flex-direction: column;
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
                margin-bottom: 40px;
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
                margin-top: auto;
                box-shadow: 0 4px 20px rgba(29, 185, 84, 0.3);
            }

            .btn-submit:hover {
                background: var(--primary-color-darker);
                transform: translateY(-3px);
                box-shadow: 0 7px 25px rgba(29, 185, 84, 0.4);
            }
        </style>
    </head>

    <body id="page-body">
        <div class="edit-album-card">
            <section class="form-section">
                <form action="artist" method="post" enctype="multipart/form-data" style="display: flex; flex-direction: column; height: 100%;">
                    <!-- hidden để servlet nhận biết -->
                    <input type="hidden" name="view" value="editAlbum" />
                    <input type="hidden" name="albumId" value="${editAlbum.albumId}" />

                    <!-- phần upload cover cũ hoặc mới -->
                    <section class="album-art-section">
                        <div class="album-art-uploader" id="albumArtUploader">
                            <div id="album-art-preview">
                                <img src="${editAlbum.img}" alt="Current Cover" style="max-width:100%;" />
                            </div>
                            <div class="upload-overlay">
                                <i class="fa-solid fa-play play-icon"></i>
                            </div>
                        </div>
                        <input type="file" id="albumArtInput" name="albumCover" accept="image/*">
                    </section>
                    <%-- CODE ?? HI?N TH? L?I --%>
                    <%
                        String error = (String) request.getAttribute("error");
                        if (error != null) {
                    %>
                    <div style="color: red; text-align: center; margin-bottom: 15px;">
                        <%= error%>
                    </div>
                    <%
                        }
                    %>
                    <!-- phần nhập tên album mới -->
                    <div>
                        <h1>Edit Album</h1>
                        <p class="subtitle">Update album details and cover art.</p>
                    </div>
                    <div class="form-group">
                        <label for="albumName" class="form-label">Album Name</label>
                        <input type="text" id="albumName" name="albumName" class="form-control"
                               placeholder="e.g. My New Album" value="${editAlbum.name}" required>
                    </div>
                    <button type="submit" class="btn-submit">Save Changes</button>
                </form>

            </section>
        </div>

        <script>
            const colorThief = new ColorThief();
            const uploader = document.getElementById('albumArtUploader');
            const fileInput = document.getElementById('albumArtInput');
            const artPreview = document.getElementById('album-art-preview');
            const pageBody = document.getElementById('page-body');

            // --- Event Listeners ---
            uploader.addEventListener('click', () => fileInput.click());
            fileInput.addEventListener('change', handleFileSelect);

            // --- Drag and Drop ---
            uploader.addEventListener('dragover', (e) => {
                e.preventDefault();
                uploader.style.transform = 'scale(1.05)';
            });
            uploader.addEventListener('dragleave', (e) => {
                e.preventDefault();
                uploader.style.transform = 'scale(1)';
            });
            uploader.addEventListener('drop', (e) => {
                e.preventDefault();
                uploader.style.transform = 'scale(1)';
                if (e.dataTransfer.files.length) {
                    fileInput.files = e.dataTransfer.files;
                    handleFileSelect({target: fileInput});
                }
            });

            /**
             * Handles the file selection, updates the preview, and changes the background.
             */
            function handleFileSelect(event) {
                const file = event.target.files[0];
                if (!file || !file.type.startsWith('image/'))
                    return;

                const reader = new FileReader();
                reader.onload = function (e) {
                    const imageUrl = e.target.result;

                    // Nếu dùng <img>, update src thay vì background
                    const imgTag = artPreview.querySelector('img');
                    if (imgTag) {
                        imgTag.src = imageUrl;
                    }

                    // Cũng nên dùng ảnh mới này để lấy màu
                    const tempImg = new Image();
                    tempImg.onload = function () {
                        const dominantColor = colorThief.getColor(tempImg);
                        updateDynamicBackground(dominantColor);
                    };
                    tempImg.src = imageUrl;
                };
                reader.readAsDataURL(file);
            }

            /**
             * Updates the page's background gradient with the new dominant color.
             * @param {Array<number>} rgb - The [r, g, b] color array.
             */
            function updateDynamicBackground(rgb) {
                const [r, g, b] = rgb;
                const newAurora = `radial-gradient(circle at 20% 25%, rgba(${r},${g},${b}, 0.8), transparent 30%),
                                   radial-gradient(circle at 80% 75%, #1f242c, transparent 30%)`;
                // Get the pseudo-element style
                const style = document.styleSheets[0].cssRules[2]; // The 'body::before' rule
                if (style) {
                    style.style.setProperty('background-image', newAurora);
                }
            }

            // Initialize with the default image's color
            window.addEventListener('load', () => {
                const defaultImg = new Image();
                defaultImg.crossOrigin = "Anonymous"; // Required for cross-domain images
                defaultImg.onload = function () {
                    const dominantColor = colorThief.getColor(defaultImg);
                    updateDynamicBackground(dominantColor);
                };
                defaultImg.src = artPreview.style.backgroundImage.slice(5, -2); // Get URL from style
            });

        </script>
    </body>
</html>