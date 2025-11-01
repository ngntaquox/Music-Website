<%-- 
    Document   : AlbumList
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<div class="right-content p-3">

    <!-- 🎵 CURRENT TRACK INFORMATION -->
    <c:if test="${not empty name}">
        <div class="d-flex align-items-center justify-content-center mb-3 gap-3">
            <!-- Left side: track image -->
            <c:choose>
                <c:when test="${empty img}">    
                    <%-- Optional default image can be added here if needed --%>
                </c:when>
                <c:otherwise>
                    <img id="trackImg" src="${img}" alt="Track image" class="rounded" style="width: 100px; height: 100px; object-fit: cover;">
                </c:otherwise>
            </c:choose>

            <!-- Right side: name, artist, rating -->
            <div>
                <h5 id="currentTrackName" class="mb-1">${name}</h5>
                <p id="currentTrackArtist" class="text-muted mb-1">${artist}</p>
                <c:choose>
                    <c:when test="${empty rating}">
                        <p class="text-warning fw-semibold mb-0"></p>
                    </c:when>
                    <c:otherwise>
                        <p class="text-warning fw-semibold mb-0">${rating} ★</p>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Hidden fields for JavaScript access -->
        <input type="hidden" id="currentTrackNameInput" value="${name}">
        <input type="hidden" id="trackImgInput" value="${img}">
        <input type="hidden" id="currentTrackArtistInput" value="${artist}">
        <input type="hidden" id="currentTrackId" value="${trackId}">
    </c:if>


    <!-- ⭐ RATING FORM -->
    <form id="ratingForm" method="post" action="rate" class="mb-4">
        <input type="hidden" name="trackId" value="${trackId}">

        <div class="d-flex align-items-center">
            <span class="me-2">Your rating:</span>
            <c:forEach var="i" begin="1" end="5">
                <label class="me-1" style="cursor: pointer; font-size: 20px; color: gold;">
                    <input type="radio" name="rating" value="${i}" style="display: none;" onchange="submitRating(this.value)">
                    ★
                </label>
            </c:forEach>
        </div>
    </form>

    <!-- 💬 COMMENT FORM -->
    <form action="comments" method="post" id="commentForm" class="mb-3">
        <input type="hidden" name="trackId" value="${trackId}">
        <input type="hidden" name="action" value="add" id="commentAction">
        <input type="hidden" name="commentId" id="commentIdForEdit">

        <textarea name="commentContent" id="commentContent" class="form-control" rows="2" placeholder="Write a comment..." required>${comment}</textarea>
        <div class="d-flex justify-content-end mt-2">
            <button type="button" class="btn btn-secondary btn-sm me-2" id="cancelEditBtn" style="display: none;">Cancel</button>
            <button type="submit" class="btn btn-primary btn-sm" id="submitCommentBtn">Submit</button>
        </div>
    </form>

    <!-- 🗨️ COMMENT LIST -->
    <div class="comment-list">
        <h6 class="fw-bold mb-3">Comments</h6>
        <div id="commentsContainer">
            <c:if test="${not empty comments}">
                <c:forEach var="cmt" items="${comments}">
                    <div class="mb-3 pb-2 border-bottom comment-item"
                         data-comment-id="${cmt.commentId}"
                         data-comment-content="${fn:escapeXml(cmt.content)}">

                        <div class="d-flex justify-content-between">
                            <!-- Comment author and timestamp -->
                            <div>
                                <strong>
                                    <c:choose>
                                        <c:when test="${not empty cmt.user}">
                                            ${cmt.user.name}
                                        </c:when>
                                        <c:when test="${not empty cmt.artist}">
                                            ${cmt.artist.name}
                                        </c:when>
                                    </c:choose>
                                </strong>
                                <small class="text-muted ms-2">[${cmt.createdAt}]</small>
                            </div>

                            <!-- Only owner (user/artist) can edit or delete -->
                            <c:if test="${not empty sessionScope.loggedUser and (
                                          (not empty cmt.user and sessionScope.userType == 'user' and sessionScope.userId == cmt.user.userId)
                                          or 
                                          (not empty cmt.artist and sessionScope.userType == 'artist' and sessionScope.userId == cmt.artist.artistId)
                                          )}">
                                  <div>
                                      <button type="button"
                                              class="btn btn-sm btn-outline-primary edit-comment-btn me-1"
                                              data-comment-id="${cmt.commentId}"
                                              data-comment-content="${fn:escapeXml(cmt.content)}">
                                          Edit
                                      </button>
                                      <button type="button"
                                              class="btn btn-sm btn-outline-danger delete-comment-btn">
                                          Delete
                                      </button>
                                  </div>
                            </c:if>
                        </div>

                        <!-- Actual comment content -->
                        <div class="mt-1 comment-content-text">${cmt.content}</div>
                    </div>
                </c:forEach>
            </c:if>
        </div>
    </div>
</div>
