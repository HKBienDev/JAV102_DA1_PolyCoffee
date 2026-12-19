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
                                <form action="${pageContext.request.contextPath}/home" method="get"
                                    class="nav-search-form" id="navSearchForm">
                                    <c:if test="${selectedCategoryId > 0}">
                                        <input type="hidden" name="categoryId" value="${selectedCategoryId}">
                                    </c:if>
                                    <input type="text" id="navSearchInput" name="keyword"
                                        value="${fn:escapeXml(keyword)}" placeholder="Tìm cà phê, trà sữa, bánh..."
                                        autocomplete="off" aria-label="Tìm kiếm sản phẩm">
                                    <button type="submit" class="nav-search-btn" aria-label="Tìm kiếm">🔍</button>
                                </form>

                                <div class="search-history-dropdown" id="searchHistoryDropdown">
                                    <div class="search-history-header">
                                        <span>Lịch sử tìm kiếm</span>
                                        <button type="button" id="clearHistoryBtn" class="history-clear-btn">Xóa tất
                                            cả</button>
                                    </div>
                                    <ul class="search-history-list" id="searchHistoryList">
                                        <c:if test="${not empty sessionScope.currentUser}">
                                            <c:choose>
                                                <c:when test="${not empty searchHistory}">
                                                    <c:forEach var="kw" items="${searchHistory}">
                                                        <li class="search-history-item"
                                                            data-keyword="${fn:escapeXml(kw)}">
                                                            <span class="history-text"
                                                                onclick="applyHistoryKeyword(this)">
                                                                🕒
                                                                <c:out value="${kw}" />
                                                            </span>
                                                            <button type="button" class="history-del-btn"
                                                                onclick="removeHistoryItem(event, this)"
                                                                aria-label="Xóa">&times;</button>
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
                                <a href="${pageContext.request.contextPath}/my-orders" class="nav-link">Lịch sử đơn</a>
                                <a href="#menu-section" class="nav-link">Thực đơn</a>

                                <!-- Nút Giỏ hàng -->
                                <a href="${pageContext.request.contextPath}/cart" class="nav-cart-btn" title="Giỏ hàng">
                                    🛒 <span>Giỏ hàng</span>
                                    <span class="cart-badge" id="navCartBadge">
                                        ${not empty sessionScope.customerCart ? sessionScope.customerCart.totalQuantity
                                        : 0}
                                    </span>
                                </a>

                                <!-- Chưa đăng nhập: hiện Đăng nhập & Đăng ký | Đã đăng nhập: hiện Avatar -->
                                <c:choose>
                                    <c:when test="${not empty sessionScope.currentUser}">
                                        <div class="nav-avatar-wrap" id="navAvatarWrap">
                                            <button type="button" class="nav-avatar-btn" onclick="toggleAvatarMenu()"
                                                title="<c:out value='${sessionScope.currentUser.fullName}' />">
                                                <span class="avatar-circle">
                                                    <c:out
                                                        value="${fn:toUpperCase(fn:substring(not empty sessionScope.currentUser.fullName ? sessionScope.currentUser.fullName : sessionScope.currentUser.username, 0, 1))}" />
                                                </span>
                                                <span class="avatar-name">
                                                    <c:out value="${sessionScope.currentUser.fullName}" />
                                                </span>
                                            </button>
                                            <div class="avatar-dropdown" id="avatarDropdown">
                                                <div class="avatar-dropdown__info">
                                                    <strong>
                                                        <c:out value="${sessionScope.currentUser.fullName}" />
                                                    </strong>
                                                    <small>
                                                        <c:out value="${sessionScope.currentUser.email}" />
                                                    </small>
                                                </div>

                                                <c:choose>
                                                    <c:when test="${sessionScope.currentRole == 'ADMIN'}">
                                                        <a href="${pageContext.request.contextPath}/admin/dashboard">Trang
                                                            quản trị (Admin)</a>
                                                    </c:when>
                                                    <c:when test="${sessionScope.currentRole == 'STAFF'}">
                                                        <a href="${pageContext.request.contextPath}/pos">Màn hình bán
                                                            hàng (POS)</a>
                                                    </c:when>
                                                </c:choose>

                                                <a href="javascript:void(0)"
                                                    onclick="alert('Chức năng đang phát triển!')">Thông tin tài
                                                    khoản</a>
                                                <a href="javascript:void(0)"
                                                    onclick="alert('Chức năng đang phát triển!')">Đơn hàng của tôi</a>
                                                <a href="${pageContext.request.contextPath}/logout"
                                                    class="logout-link">Đăng xuất</a>
                                            </div>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/login"
                                            class="btn btn-outline-light btn-sm">Đăng nhập</a>
                                        <a href="${pageContext.request.contextPath}/register"
                                            class="btn btn-accent btn-sm">Đăng ký</a>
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
                                        <strong>${availableSizeCount} Size</strong>
                                        <span>Linh hoạt lựa chọn
                                            <c:out value="${availableSizeLabel}" />
                                        </span>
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
                                    <p class="section-subtitle">Chọn danh mục bên dưới hoặc tìm kiếm trên thanh công cụ
                                    </p>
                                </div>
                                <c:if test="${not empty keyword || selectedCategoryId > 0}">
                                    <a href="${pageContext.request.contextPath}/home#menu-section"
                                        class="btn btn-secondary btn-sm">Xóa bộ lọc</a>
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
                                        trong danh mục <strong>
                                            <c:out value="${categoryMap[selectedCategoryId]}" />
                                        </strong>
                                    </c:if>
                                    <c:if test="${not empty keyword}">
                                        cho từ khóa "<strong>
                                            <c:out value="${keyword}" />
                                        </strong>"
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
                                        <p>Vui lòng thử từ khóa khác hoặc quay lại xem toàn bộ thực đơn của PolyCoffee.
                                        </p>
                                        <a href="${pageContext.request.contextPath}/home#menu-section"
                                            class="btn btn-primary">
                                            Xem tất cả sản phẩm
                                        </a>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </main>

                    <div id="productModal" class="modal-backdrop" aria-hidden="true" role="dialog" aria-modal="true"
                        aria-labelledby="modalTitle">
                        <div class="modal-dialog">
                            <button type="button" class="modal-close" onclick="closeProductModal()"
                                aria-label="Đóng">&times;</button>
                            <div class="modal-body">
                                <div class="modal-media">
                                    <img id="modalImage" src="" alt="" style="display: none;">
                                    <div id="modalPlaceholder" class="product-card__placeholder">
                                        <svg viewBox="0 0 24 24" aria-hidden="true">
                                            <path
                                                d="M4 7h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V7Zm12 2h2.5a2.5 2.5 0 0 1 0 5H16V9ZM3 21h14"
                                                fill="none" stroke="currentColor" stroke-width="1.8"
                                                stroke-linecap="round" stroke-linejoin="round" />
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
                                            <button type="button" id="modalAddCartBtn" class="btn btn-accent"
                                                onclick="addToCartFromModal()">
                                                + Thêm vào giỏ
                                            </button>
                                            <button type="button" class="btn btn-secondary"
                                                onclick="closeProductModal()">Đóng</button>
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
                    <div id="toastContainer"></div>
                    <script>
                        const CONTEXT_PATH = "${pageContext.request.contextPath}";
                        const IS_LOGGED_IN = "${not empty sessionScope.currentUser}" === "true";
                        const GUEST_HISTORY_KEY = "polycoffee_guest_search_history";

                        let currentModalCard = null;

                        // ===== 1. CHỌN SIZE & POPUP CHI TIẾT SẢN PHẨM =====
                        function selectCardSize(buttonEl) {
                            const card = buttonEl.closest(".product-card");
                            if (!card) return;

                            card.querySelectorAll(".size-chip").forEach(btn => btn.classList.remove("is-active"));
                            buttonEl.classList.add("is-active");

                            const priceEl = card.querySelector(".product-card__price");
                            const newPrice = buttonEl.getAttribute("data-price");
                            if (priceEl && newPrice) {
                                priceEl.textContent = newPrice;
                            }
                        }

                        function openProductModal(triggerEl) {
                            const card = triggerEl.classList.contains("product-card")
                                ? triggerEl
                                : triggerEl.closest(".product-card");
                            if (!card) return;
                            currentModalCard = card;

                            const modal = document.getElementById("productModal");
                            const modalImg = document.getElementById("modalImage");
                            const modalPlaceholder = document.getElementById("modalPlaceholder");
                            const modalCategory = document.getElementById("modalCategory");
                            const modalStatus = document.getElementById("modalStatus");
                            const modalTitle = document.getElementById("modalTitle");
                            const modalDesc = document.getElementById("modalDesc");
                            const modalSizes = document.getElementById("modalSizes");
                            const modalPrice = document.getElementById("modalSelectedPrice");
                            const modalAddBtn = document.getElementById("modalAddCartBtn");

                            const name = card.getAttribute("data-product-name") || "";
                            const category = card.getAttribute("data-product-category") || "Thực đơn";
                            const desc = card.getAttribute("data-product-desc") || "";
                            const imageUrl = card.getAttribute("data-product-image") || "";
                            const isAvailable = card.getAttribute("data-product-available") !== "false";

                            modalCategory.textContent = category;
                            modalStatus.textContent = isAvailable ? "Còn món" : "Hết món";
                            modalStatus.className = "modal-status " + (isAvailable ? "is-available" : "is-unavailable");
                            modalTitle.textContent = name;
                            modalDesc.textContent = desc;
                            modalPrice.textContent = "";
                            if (modalAddBtn) modalAddBtn.disabled = !isAvailable;

                            if (imageUrl) {
                                modalImg.src = imageUrl;
                                modalImg.alt = name;
                                modalImg.style.display = "block";
                                modalPlaceholder.style.display = "none";
                                modalImg.onerror = function () {
                                    modalImg.style.display = "none";
                                    modalPlaceholder.style.display = "flex";
                                };
                            } else {
                                modalImg.style.display = "none";
                                modalPlaceholder.style.display = "flex";
                            }

                            modalSizes.innerHTML = "";
                            const cardSizeButtons = card.querySelectorAll(".size-chip");
                            if (cardSizeButtons.length > 0) {
                                cardSizeButtons.forEach((btn, idx) => {
                                    const row = document.createElement("button");
                                    row.type = "button";
                                    row.className = "modal-size-row" + (btn.classList.contains("is-active") ? " is-active" : "");
                                    const label = document.createElement("span");
                                    label.textContent = btn.textContent.trim();
                                    const priceText = btn.getAttribute("data-price") || "";
                                    const price = document.createElement("strong");
                                    price.textContent = priceText;
                                    row.appendChild(label);
                                    row.appendChild(price);
                                    row.addEventListener("click", function () {
                                        modalSizes.querySelectorAll(".modal-size-row").forEach(el => el.classList.remove("is-active"));
                                        row.classList.add("is-active");
                                        modalPrice.textContent = priceText;
                                        selectCardSize(btn);
                                    });
                                    modalSizes.appendChild(row);
                                    if (idx === 0 && !modalPrice.textContent) {
                                        modalPrice.textContent = priceText;
                                    }
                                });
                                const activePriceEl = card.querySelector(".product-card__price");
                                if (activePriceEl && activePriceEl.textContent.trim()) {
                                    modalPrice.textContent = activePriceEl.textContent.trim();
                                }
                            } else {
                                const emptySize = document.createElement("div");
                                emptySize.className = "modal-size-empty";
                                emptySize.textContent = "Chưa cấu hình kích cỡ riêng — vui lòng liên hệ quầy.";
                                modalSizes.appendChild(emptySize);
                                const cardPrice = card.querySelector(".product-card__price");
                                modalPrice.textContent = cardPrice ? cardPrice.textContent.trim() : "Liên hệ";
                            }

                            modal.classList.add("is-open");
                            modal.setAttribute("aria-hidden", "false");
                            document.body.style.overflow = "hidden";
                        }

                        function closeProductModal() {
                            const modal = document.getElementById("productModal");
                            modal.classList.remove("is-open");
                            modal.setAttribute("aria-hidden", "true");
                            document.body.style.overflow = "";
                        }

                        document.getElementById("productModal").addEventListener("click", function (event) {
                            if (event.target === this) closeProductModal();
                        });

                        document.addEventListener("keydown", function (event) {
                            if (event.key === "Escape") closeProductModal();
                        });

                        // ===== 2. AVATAR DROPDOWN =====
                        function toggleAvatarMenu() {
                            const menu = document.getElementById("avatarDropdown");
                            if (menu) menu.classList.toggle("is-open");
                        }

                        document.addEventListener("click", function (e) {
                            const avatarWrap = document.getElementById("navAvatarWrap");
                            const avatarMenu = document.getElementById("avatarDropdown");
                            if (avatarWrap && avatarMenu && !avatarWrap.contains(e.target)) {
                                avatarMenu.classList.remove("is-open");
                            }
                            const searchWrap = document.getElementById("navSearchWrap");
                            const historyDrop = document.getElementById("searchHistoryDropdown");
                            if (searchWrap && historyDrop && !searchWrap.contains(e.target)) {
                                historyDrop.classList.remove("is-open");
                            }
                        });

                        // ===== 3. LỊCH SỬ TÌM KIẾM (Đã đăng nhập -> DB | Khách -> sessionStorage) =====
                        function getGuestHistory() {
                            try { return JSON.parse(sessionStorage.getItem(GUEST_HISTORY_KEY)) || []; }
                            catch (e) { return []; }
                        }

                        function saveGuestHistory(keyword) {
                            const clean = keyword.trim();
                            if (!clean) return;
                            let list = getGuestHistory().filter(item => item.toLowerCase() !== clean.toLowerCase());
                            list.unshift(clean);
                            list = list.slice(0, 8);
                            sessionStorage.setItem(GUEST_HISTORY_KEY, JSON.stringify(list));
                        }

                        function renderGuestHistory() {
                            if (IS_LOGGED_IN) return; // Khách đã đăng nhập dùng lịch sử từ DB
                            const listEl = document.getElementById("searchHistoryList");
                            if (!listEl) return;
                            const items = getGuestHistory();
                            listEl.innerHTML = "";
                            if (items.length === 0) {
                                listEl.innerHTML = '<li class="search-history-empty">Chưa có lịch sử tìm kiếm</li>';
                                return;
                            }
                            items.forEach(kw => {
                                const li = document.createElement("li");
                                li.className = "search-history-item";
                                li.setAttribute("data-keyword", kw);

                                const span = document.createElement("span");
                                span.className = "history-text";
                                span.textContent = "🕒 " + kw;
                                span.onclick = function () { applyHistoryKeyword(span); };

                                const delBtn = document.createElement("button");
                                delBtn.type = "button";
                                delBtn.className = "history-del-btn";
                                delBtn.textContent = "×";
                                delBtn.onclick = function (ev) { removeHistoryItem(ev, delBtn); };

                                li.appendChild(span);
                                li.appendChild(delBtn);
                                listEl.appendChild(li);
                            });
                        }

                        function applyHistoryKeyword(spanEl) {
                            const li = spanEl.closest(".search-history-item");
                            const kw = li ? li.getAttribute("data-keyword") : "";
                            const input = document.getElementById("navSearchInput");
                            const form = document.getElementById("navSearchForm");
                            if (input && form) {
                                input.value = kw;
                                form.submit();
                            }
                        }

                        function removeHistoryItem(event, btnEl) {
                            event.stopPropagation();
                            const li = btnEl.closest(".search-history-item");
                            const kw = li ? li.getAttribute("data-keyword") : "";
                            if (!kw) return;

                            if (IS_LOGGED_IN) {
                                fetch(CONTEXT_PATH + "/home?action=deleteHistory&keyword=" + encodeURIComponent(kw))
                                    .then(() => li.remove());
                            } else {
                                const updated = getGuestHistory().filter(item => item.toLowerCase() !== kw.toLowerCase());
                                sessionStorage.setItem(GUEST_HISTORY_KEY, JSON.stringify(updated));
                                renderGuestHistory();
                            }
                        }

                        const navSearchInput = document.getElementById("navSearchInput");
                        const navSearchForm = document.getElementById("navSearchForm");
                        const searchHistoryDropdown = document.getElementById("searchHistoryDropdown");
                        const clearHistoryBtn = document.getElementById("clearHistoryBtn");

                        if (navSearchInput && searchHistoryDropdown) {
                            navSearchInput.addEventListener("focus", function () {
                                renderGuestHistory();
                                searchHistoryDropdown.classList.add("is-open");
                            });
                        }

                        if (navSearchForm) {
                            navSearchForm.addEventListener("submit", function () {
                                if (!IS_LOGGED_IN && navSearchInput.value.trim()) {
                                    saveGuestHistory(navSearchInput.value);
                                }
                            });
                        }

                        if (clearHistoryBtn) {
                            clearHistoryBtn.addEventListener("click", function () {
                                if (IS_LOGGED_IN) {
                                    fetch(CONTEXT_PATH + "/home?action=clearHistory").then(() => {
                                        document.getElementById("searchHistoryList").innerHTML =
                                            '<li class="search-history-empty">Chưa có lịch sử tìm kiếm</li>';
                                    });
                                } else {
                                    sessionStorage.removeItem(GUEST_HISTORY_KEY);
                                    renderGuestHistory();
                                }
                            });
                        }

                        // ===== 4. GIỎ HÀNG (lưu trên Session server) =====

                        function showToast(message, isError = false) {
                            const container = document.getElementById("toastContainer");
                            if (!container) return;

                            const toast = document.createElement("div");
                            toast.className = "toast" + (isError ? " is-error" : "");
                            toast.textContent = message;
                            container.appendChild(toast);

                            setTimeout(() => toast.classList.add("is-show"), 10);
                            setTimeout(() => {
                                toast.classList.remove("is-show");
                                setTimeout(() => toast.remove(), 250);
                            }, 2500);
                        }

                        localStorage.removeItem("polycoffee_cart");

                        async function addToCartFromCard(triggerEl) {
                            const card = triggerEl.classList.contains("product-card")
                                ? triggerEl
                                : triggerEl.closest(".product-card");
                            if (!card) return;

                            const name = card.getAttribute("data-product-name");
                            const activeSize = card.querySelector(".size-chip.is-active");
                            const productSizeId = activeSize ? activeSize.getAttribute("data-size-id") : "";
                            const size = activeSize ? activeSize.getAttribute("data-size") : "";

                            if (!productSizeId) {
                                showToast("Sản phẩm này chưa có kích cỡ để đặt hàng.", true);
                                return;
                            }

                            const body = new URLSearchParams({
                                action: "add",
                                productSizeId: productSizeId,
                                quantity: "1",
                                sugarLevel: "100%",
                                iceLevel: "100%"
                            });

                            const res = await fetch(CONTEXT_PATH + "/cart", {
                                method: "POST",
                                headers: {
                                    "Content-Type": "application/x-www-form-urlencoded",
                                    "X-Requested-With": "XMLHttpRequest"
                                },
                                body: body.toString()
                            });

                            const data = await res.json();
                            if (!res.ok) {
                                showToast(data.error || "Không thể thêm vào giỏ hàng.", true);
                                return;
                            }

                            const badge = document.getElementById("navCartBadge");
                            if (badge) badge.textContent = data.totalQuantity;
                            showToast('Đã thêm "' + name + '" (Size ' + size + ') vào giỏ hàng!');
                        }

                        function addToCartFromModal() {
                            if (currentModalCard) {
                                addToCartFromCard(currentModalCard);
                                closeProductModal();
                            }
                        }
                    </script>
                </body>

                </html>