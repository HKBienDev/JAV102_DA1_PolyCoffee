<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<fmt:setLocale value="vi_VN" />

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Trang Chủ — PolyCoffee</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/home.css">
</head>

<body>
        <header class="site-header">
        <div class="container header-inner">
            <a href="${pageContext.request.contextPath}/home" class="brand">
                <span class="brand__mark" aria-hidden="true">☕</span>
                <span class="brand__text">
                    <strong>PolyCoffee</strong>
                    <small>Cà phê nguyên bản mỗi ngày</small>
                </span>
            </a>

            <!-- Thanh tìm kiếm trên Navbar + Dropdown lịch sử -->
            <div class="nav-search-wrap" id="navSearchWrap">
                <form action="${pageContext.request.contextPath}/home" method="get" class="nav-search-form" id="navSearchForm">
                    <c:if test="${selectedCategoryId > 0}">
                        <input type="hidden" name="categoryId" value="${selectedCategoryId}">
                    </c:if>
                    <input type="text"
                           id="navSearchInput"
                           name="keyword"
                           value="${fn:escapeXml(keyword)}"
                           placeholder="Tìm cà phê, trà sữa, bánh..."
                           autocomplete="off"
                           aria-label="Tìm kiếm sản phẩm">
                    <button type="submit" class="nav-search-btn" aria-label="Tìm kiếm">🔍</button>
                </form>

                <div class="search-history-dropdown" id="searchHistoryDropdown">
                    <div class="search-history-header">
                        <span>Lịch sử tìm kiếm</span>
                        <button type="button" id="clearHistoryBtn" class="history-clear-btn">Xóa tất cả</button>
                    </div>
                    <ul class="search-history-list" id="searchHistoryList">
                        <c:if test="${not empty sessionScope.currentUser}">
                            <c:choose>
                                <c:when test="${not empty searchHistory}">
                                    <c:forEach var="kw" items="${searchHistory}">
                                        <li class="search-history-item" data-keyword="${fn:escapeXml(kw)}">
                                            <span class="history-text" onclick="applyHistoryKeyword(this)">
                                                🕒 <c:out value="${kw}" />
                                            </span>
                                            <button type="button" class="history-del-btn"
                                                    onclick="removeHistoryItem(event, this)" aria-label="Xóa">&times;</button>
                                        </li>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <li class="search-history-empty">Chưa có lịch sử tìm kiếm</li>
                                </c:otherwise>
                            </c:choose>
                        </c:if>
                    </ul>
                </div>
            </div>

            <nav class="nav-links" aria-label="Điều hướng chính">
                <a href="${pageContext.request.contextPath}/home" class="nav-link is-active">Trang chủ</a>
                <a href="#menu-section" class="nav-link">Thực đơn</a>

                <!-- Nút Giỏ hàng -->
                <a href="${pageContext.request.contextPath}/cart" class="nav-cart-btn" title="Giỏ hàng">
                    🛒 <span>Giỏ hàng</span>
                    <span class="cart-badge" id="navCartBadge">0</span>
                </a>

                <!-- Chưa đăng nhập: hiện Đăng nhập & Đăng ký | Đã đăng nhập: hiện Avatar -->
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <div class="nav-avatar-wrap" id="navAvatarWrap">
                            <button type="button" class="nav-avatar-btn" onclick="toggleAvatarMenu()"
                                    title="<c:out value='${sessionScope.currentUser.fullName}' />">
                                <span class="avatar-circle">
                                    <c:out value="${fn:toUpperCase(fn:substring(not empty sessionScope.currentUser.fullName ? sessionScope.currentUser.fullName : sessionScope.currentUser.username, 0, 1))}" />
                                </span>
                                <span class="avatar-name">
                                    <c:out value="${sessionScope.currentUser.fullName}" />
                                </span>
                            </button>
                            <div class="avatar-dropdown" id="avatarDropdown">
                                <div class="avatar-dropdown__info">
                                    <strong><c:out value="${sessionScope.currentUser.fullName}" /></strong>
                                    <small><c:out value="${sessionScope.currentUser.email}" /></small>
                                </div>
                                <a href="${pageContext.request.contextPath}/profile">Thông tin tài khoản</a>
                                <a href="${pageContext.request.contextPath}/orders">Đơn hàng của tôi</a>
                                <a href="${pageContext.request.contextPath}/product-manage">Quản lý sản phẩm</a>
                                <a href="${pageContext.request.contextPath}/logout" class="logout-link">Đăng xuất</a>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-light btn-sm">Đăng nhập</a>
                        <a href="${pageContext.request.contextPath}/register" class="btn btn-accent btn-sm">Đăng ký</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>

    <section class="hero">
        <div class="container hero-inner">
            <div class="hero-content">
                <span class="hero-badge">PolyCoffee Signature Menu</span>
                <h1>Thưởng thức hương vị cà phê đậm đà &amp; thức uống tươi mát</h1>
                <p>
                    Từ những hạt cà phê rang xay chọn lọc đến trà trái cây thanh mát, mỗi ly nước tại
                    PolyCoffee được pha chế chuẩn vị để đồng hành cùng ngày làm việc của bạn.
                </p>
                <div class="hero-actions">
                    <a href="#menu-section" class="btn btn-accent">Khám phá thực đơn</a>
                    <a href="#menu-section" class="btn btn-ghost">Xem ${totalProducts} món hiện có</a>
                </div>
            </div>

            <div class="hero-highlight">
                <div class="highlight-card">
                    <div class="highlight-stat">
                        <strong>100%</strong>
                        <span>Hạt cà phê rang mới mỗi tuần</span>
                    </div>
                    <div class="highlight-stat">
                        <strong>3 Size</strong>
                        <span>Linh hoạt lựa chọn S / M / L</span>
                    </div>
                    <div class="highlight-stat">
                        <strong>Tươi mới</strong>
                        <span>Pha chế trực tiếp khi đặt món</span>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <main id="menu-section" class="menu-section">
        <div class="container">
                    <div class="section-header">
                <div>
                    <h2>Thực đơn nổi bật</h2>
                    <p class="section-subtitle">Chọn danh mục bên dưới hoặc tìm kiếm trên thanh công cụ</p>
                </div>
                <c:if test="${not empty keyword || selectedCategoryId > 0}">
                    <a href="${pageContext.request.contextPath}/home#menu-section" class="btn btn-secondary btn-sm">Xóa bộ lọc</a>
                </c:if>
            </div>

            <div class="category-bar" role="tablist" aria-label="Lọc theo danh mục">
                <c:url var="allCatUrl" value="/home">
                    <c:if test="${not empty keyword}">
                        <c:param name="keyword" value="${keyword}" />
                    </c:if>
                </c:url>
                <a href="${allCatUrl}#menu-section"
                   class="category-pill ${selectedCategoryId == 0 ? 'is-active' : ''}">
                    Tất cả
                </a>
                <c:forEach var="cat" items="${categories}">
                    <c:url var="catUrl" value="/home">
                        <c:param name="categoryId" value="${cat.id}" />
                        <c:if test="${not empty keyword}">
                            <c:param name="keyword" value="${keyword}" />
                        </c:if>
                    </c:url>
                    <a href="${catUrl}#menu-section"
                       class="category-pill ${selectedCategoryId == cat.id ? 'is-active' : ''}">
                        <c:out value="${cat.name}" />
                    </a>
                </c:forEach>
            </div>

            <c:if test="${not empty error}">
                <div class="alert-error">
                    <c:out value="${error}" />
                </div>
            </c:if>

            <div class="result-meta">
                <span>
                    Hiển thị <strong>${totalProducts}</strong> sản phẩm
                    <c:if test="${selectedCategoryId > 0 && not empty categoryMap[selectedCategoryId]}">
                        trong danh mục <strong><c:out value="${categoryMap[selectedCategoryId]}" /></strong>
                    </c:if>
                    <c:if test="${not empty keyword}">
                        cho từ khóa "<strong><c:out value="${keyword}" /></strong>"
                    </c:if>
                </span>
            </div>

            <c:choose>
                <c:when test="${not empty products}">
                    <div class="product-grid">
                        <c:forEach var="p" items="${products}">
                            <c:set var="cardProduct" value="${p}" scope="request" />
                            <jsp:include page="/views/components/product-card.jsp" />
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">
                        <div class="empty-state__icon" aria-hidden="true">☕</div>
                        <h3>Không tìm thấy sản phẩm phù hợp</h3>
                        <p>Vui lòng thử từ khóa khác hoặc quay lại xem toàn bộ thực đơn của PolyCoffee.</p>
                        <a href="${pageContext.request.contextPath}/home#menu-section" class="btn btn-primary">
                            Xem tất cả sản phẩm
                        </a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <div id="productModal" class="modal-backdrop" aria-hidden="true" role="dialog" aria-modal="true" aria-labelledby="modalTitle">
        <div class="modal-dialog">
            <button type="button" class="modal-close" onclick="closeProductModal()" aria-label="Đóng">&times;</button>
            <div class="modal-body">
                <div class="modal-media">
                    <img id="modalImage" src="" alt="" style="display: none;">
                    <div id="modalPlaceholder" class="product-card__placeholder">
                        <svg viewBox="0 0 24 24" aria-hidden="true">
                            <path d="M4 7h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V7Zm12 2h2.5a2.5 2.5 0 0 1 0 5H16V9ZM3 21h14"
                                  fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>
                        </svg>
                        <span>PolyCoffee</span>
                    </div>
                </div>
                <div class="modal-info">
                    <div class="modal-badges">
                        <span id="modalCategory" class="modal-category"></span>
                        <span id="modalStatus" class="modal-status"></span>
                    </div>
                    <h3 id="modalTitle"></h3>
                    <p id="modalDesc" class="modal-desc"></p>
                    <div class="modal-sizes-wrap">
                        <h4>Bảng giá theo kích cỡ</h4>
                        <div id="modalSizes" class="modal-sizes"></div>
                    </div>
                            <div class="modal-footer">
                        <span id="modalSelectedPrice" class="modal-price"></span>
                        <div class="modal-footer-actions">
                            <button type="button" id="modalAddCartBtn" class="btn btn-accent" onclick="addToCartFromModal()">
                                + Thêm vào giỏ
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="closeProductModal()">Đóng</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <footer class="site-footer">
        <div class="container footer-inner">
            <div>
                <strong>PolyCoffee</strong>
                <p>Hệ thống quản lý &amp; giới thiệu thực đơn quán cà phê JAV102.</p>
            </div>
            <div class="footer-links">
                <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
                <a href="#menu-section">Thực đơn</a>
                <a href="${pageContext.request.contextPath}/product-manage">Quản lý sản phẩm</a>
            </div>
        </div>
    </footer>

<script>
    // ===== CẤU HÌNH CHUNG (nhận biến từ JSP) =====
    const $ = id => document.getElementById(id); // Viết tắt lấy phần tử theo ID
    const CONTEXT_PATH = "${pageContext.request.contextPath}";
    const IS_LOGGED_IN = "${not empty sessionScope.currentUser}" === "true";
    const GUEST_HISTORY_KEY = "polycoffee_guest_search_history";
    const CART_KEY = "polycoffee_cart";
    let currentModalCard = null;

    // ===== 1. CHỌN SIZE & POPUP CHI TIẾT SẢN PHẨM =====
    // Đổi nút Size đang chọn và cập nhật giá hiển thị trên thẻ sản phẩm
    function selectCardSize(buttonEl) {
        const card = buttonEl.closest(".product-card");
        if (!card) return;
        card.querySelectorAll(".size-chip").forEach(btn => btn.classList.remove("is-active"));
        buttonEl.classList.add("is-active");
        const priceEl = card.querySelector(".product-card__price");
        if (priceEl && buttonEl.dataset.price) priceEl.textContent = buttonEl.dataset.price;
    }

    // Mở popup chi tiết: đọc thông tin từ các thuộc tính data-product-* của thẻ vừa bấm
    function openProductModal(triggerEl) {
        const card = triggerEl.classList.contains("product-card") ? triggerEl : triggerEl.closest(".product-card");
        if (!card) return;
        currentModalCard = card;

        const isAvailable = card.dataset.productAvailable !== "false";
        const imageUrl = card.dataset.productImage || "";

        // Điền thông tin cơ bản vào modal
        $("modalCategory").textContent = card.dataset.productCategory || "Thực đơn";
        $("modalStatus").textContent = isAvailable ? "Còn món" : "Hết món";
        $("modalStatus").className = "modal-status " + (isAvailable ? "is-available" : "is-unavailable");
        $("modalTitle").textContent = card.dataset.productName || "";
        $("modalDesc").textContent = card.dataset.productDesc || "";
        if ($("modalAddCartBtn")) $("modalAddCartBtn").disabled = !isAvailable;

        // Xử lý hiển thị ảnh hoặc placeholder nếu không có ảnh
        const modalImg = $("modalImage"), modalPlaceholder = $("modalPlaceholder");
        if (imageUrl) {
            modalImg.src = imageUrl;
            modalImg.alt = card.dataset.productName || "";
            modalImg.style.display = "block";
            modalPlaceholder.style.display = "none";
            modalImg.onerror = () => { modalImg.style.display = "none"; modalPlaceholder.style.display = "flex"; };
        } else {
            modalImg.style.display = "none";
            modalPlaceholder.style.display = "flex";
        }

        // Tạo danh sách nút chọn Size trong modal đồng bộ với thẻ bên ngoài
        const modalSizes = $("modalSizes"), modalPrice = $("modalSelectedPrice");
        modalSizes.innerHTML = "";
        const cardSizeBtns = card.querySelectorAll(".size-chip");

        if (cardSizeBtns.length > 0) {
            cardSizeBtns.forEach(btn => {
                const row = document.createElement("button");
                row.type = "button";
                row.className = "modal-size-row" + (btn.classList.contains("is-active") ? " is-active" : "");
                row.innerHTML = `<span>${btn.textContent.trim()}</span><strong>${btn.dataset.price || ""}</strong>`;
                row.onclick = () => {
                    modalSizes.querySelectorAll(".modal-size-row").forEach(el => el.classList.remove("is-active"));
                    row.classList.add("is-active");
                    modalPrice.textContent = btn.dataset.price || "";
                    selectCardSize(btn);
                };
                modalSizes.appendChild(row);
            });
            modalPrice.textContent = card.querySelector(".product-card__price")?.textContent.trim() || "";
        } else {
            modalSizes.innerHTML = '<div class="modal-size-empty">Chưa cấu hình kích cỡ riêng — vui lòng liên hệ quầy.</div>';
            modalPrice.textContent = card.querySelector(".product-card__price")?.textContent.trim() || "Liên hệ";
        }

        // Hiện modal và khóa cuộn trang nền
        $("productModal").classList.add("is-open");
        $("productModal").setAttribute("aria-hidden", "false");
        document.body.style.overflow = "hidden";
    }

    // Đóng popup chi tiết
    function closeProductModal() {
        $("productModal").classList.remove("is-open");
        $("productModal").setAttribute("aria-hidden", "true");
        document.body.style.overflow = "";
    }

    $("productModal").addEventListener("click", e => { if (e.target === $("productModal")) closeProductModal(); });
    document.addEventListener("keydown", e => { if (e.key === "Escape") closeProductModal(); });

    // ===== 2. AVATAR DROPDOWN & ĐÓNG MENU KHI CLICK RA NGOÀI =====
    function toggleAvatarMenu() {
        $("avatarDropdown")?.classList.toggle("is-open");
    }

    document.addEventListener("click", e => {
        if ($("navAvatarWrap") && !$("navAvatarWrap").contains(e.target)) $("avatarDropdown")?.classList.remove("is-open");
        if ($("navSearchWrap") && !$("navSearchWrap").contains(e.target)) $("searchHistoryDropdown")?.classList.remove("is-open");
    });

    // ===== 3. LỊCH SỬ TÌM KIẾM (User đã đăng nhập -> DB | Khách -> sessionStorage) =====
    const getGuestHistory = () => {
        try { return JSON.parse(sessionStorage.getItem(GUEST_HISTORY_KEY)) || []; } catch { return []; }
    };

    function saveGuestHistory(keyword) {
        const clean = keyword.trim();
        if (!clean) return;
        const list = [clean, ...getGuestHistory().filter(i => i.toLowerCase() !== clean.toLowerCase())].slice(0, 8);
        sessionStorage.setItem(GUEST_HISTORY_KEY, JSON.stringify(list));
    }

    function renderGuestHistory() {
        if (IS_LOGGED_IN || !$("searchHistoryList")) return;
        const items = getGuestHistory();
        $("searchHistoryList").innerHTML = items.length === 0
            ? '<li class="search-history-empty">Chưa có lịch sử tìm kiếm</li>'
            : items.map(kw => `
                <li class="search-history-item" data-keyword="${kw.replace(/"/g, '&quot;')}">
                    <span class="history-text" onclick="applyHistoryKeyword(this)">🕒 ${kw}</span>
                    <button type="button" class="history-del-btn" onclick="removeHistoryItem(event, this)">&times;</button>
                </li>`).join("");
    }

    // Chọn 1 từ khóa trong lịch sử để tìm ngay
    function applyHistoryKeyword(spanEl) {
        const kw = spanEl.closest(".search-history-item")?.dataset.keyword || "";
        if ($("navSearchInput") && $("navSearchForm")) {
            $("navSearchInput").value = kw;
            $("navSearchForm").submit();
        }
    }

    // Xóa 1 từ khóa khỏi lịch sử (gọi HomeServlet nếu đã đăng nhập, hoặc xóa sessionStorage nếu là khách)
    function removeHistoryItem(event, btnEl) {
        event.stopPropagation();
        const li = btnEl.closest(".search-history-item");
        const kw = li?.dataset.keyword;
        if (!kw) return;
        if (IS_LOGGED_IN) {
            fetch(`${CONTEXT_PATH}/home?action=deleteHistory&keyword=${encodeURIComponent(kw)}`).then(() => li.remove());
        } else {
            sessionStorage.setItem(GUEST_HISTORY_KEY, JSON.stringify(getGuestHistory().filter(i => i.toLowerCase() !== kw.toLowerCase())));
            renderGuestHistory();
        }
    }

    // Gắn sự kiện cho ô tìm kiếm & nút xóa tất cả lịch sử
    $("navSearchInput")?.addEventListener("focus", () => { renderGuestHistory(); $("searchHistoryDropdown")?.classList.add("is-open"); });
    $("navSearchForm")?.addEventListener("submit", () => { if (!IS_LOGGED_IN) saveGuestHistory($("navSearchInput").value); });
    $("clearHistoryBtn")?.addEventListener("click", () => {
        if (IS_LOGGED_IN) {
            fetch(`${CONTEXT_PATH}/home?action=clearHistory`).then(() => {
                $("searchHistoryList").innerHTML = '<li class="search-history-empty">Chưa có lịch sử tìm kiếm</li>';
            });
        } else {
            sessionStorage.removeItem(GUEST_HISTORY_KEY);
            renderGuestHistory();
        }
    });

    // ===== 4. GIỎ HÀNG (Lưu tạm bằng localStorage trên trình duyệt) =====
    const getCart = () => {
        try { return JSON.parse(localStorage.getItem(CART_KEY)) || []; } catch { return []; }
    };

    function updateCartBadge() {
        if ($("navCartBadge")) {
            $("navCartBadge").textContent = getCart().reduce((sum, item) => sum + (item.qty || 1), 0);
        }
    }

    function addToCartFromCard(triggerEl) {
        const card = triggerEl.classList.contains("product-card") ? triggerEl : triggerEl.closest(".product-card");
        if (!card) return;
        const id = card.dataset.productId;
        const name = card.dataset.productName;
        const activeSize = card.querySelector(".size-chip.is-active");
        const size = activeSize ? activeSize.dataset.size : "Mặc định";
        const priceText = activeSize ? activeSize.dataset.price : (card.querySelector(".product-card__price")?.textContent.trim() || "0");

        const cart = getCart();
        const existing = cart.find(i => i.id === id && i.size === size);
        existing ? (existing.qty += 1) : cart.push({ id, name, size, priceText, qty: 1 });

        localStorage.setItem(CART_KEY, JSON.stringify(cart));
        updateCartBadge();
        alert(`Đã thêm "${name}" (Size ${size}) vào giỏ hàng!`);
    }

    function addToCartFromModal() {
        if (currentModalCard) { addToCartFromCard(currentModalCard); closeProductModal(); }
    }

    // Khởi chạy cập nhật số lượng giỏ hàng khi vừa tải trang
    updateCartBadge();
</script>
</body>

</html>
