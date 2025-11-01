<%-- 
    Document   : upload
    Created on : Jun 23, 2025, 11:37:55 AM
    Author     : Group 4 - SE1902
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Upload Track</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
    </head>
    <body>
        <h2>🎵 Upload New Track</h2>
        <form action="upload" method="post" enctype="multipart/form-data">
            <input type="hidden" name="action" value="uploadTrack" />
            <label>Tên track:</label> <input type="text" name="trackName"  value=""/><br/><br/>
            <label>Chọn file mp3:</label> <input type="file" name="trackFile" accept="audio/mp3,audio/*" /><br/><br/>
            <button type="submit">Upload</button>
        </form>

    <c:if test="${not empty message}">
        <p style="color:green">${message}</p>
    </c:if>
    <c:if test="${not empty error}">
        <p style="color:red">${error}</p>
    </c:if>
</body>

</html>

