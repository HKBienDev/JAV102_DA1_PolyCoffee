<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <c:set var="currentTab" value="${not empty param.activePage ? param.activePage : 'dashboard'}" />

        <!-- Lớp phủ mờ khi mở Sidebar trên Mobile -->
        <div class="sidebar-backdrop" id="sidebarBackdrop" aria-hidden="true"></div>

        <!-- ===== COMPONENT SIDEBAR DÙNG CHUNG ===== -->
        <aside class="sidebar" id="adminSidebar" aria-label="Điều hướng quản trị">
            <div class="sidebar-brand">
                <div class="brand-group">
                    <div class="brand-logo" aria-hidden="true">
                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                            stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M17 8h1a4 4 0 1 1 0 8h-1" />
                            <path d="M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4Z" />
                            <line x1="6" y1="2" x2="6" y2="4" />
                            <line x1="10" y1="2" x2="10" y2="4" />
                            <line x1="14" y1="2" x2="14" y2="4" />
                        </svg>
                    </div>
                    <div class="brand-text">
                        <h2>PolyCoffee</h2>
                        <span>Admin Console</span>
                    </div>
                </div>
                <button type="button" class="btn-sidebar-close" id="btnCloseSidebar" aria-label="Đóng thanh điều hướng">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                        stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <line x1="18" y1="6" x2="6" y2="18" />
                        <line x1="6" y1="6" x2="18" y2="18" />
                    </svg>
                </button>
            </div>

            <nav class="sidebar-nav">
                <div class="nav-section-title">Tổng quan</div>
                <a href="${pageContext.request.contextPath}/admin/dashboard"
                    class="nav-link ${currentTab == 'dashboard' ? 'active' : ''}" ${currentTab=='dashboard'
                    ? 'aria-current="page"' : '' }>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
                        stroke-linejoin="round" aria-hidden="true">
                        <rect x="3" y="3" width="7" height="9" rx="1" />
                        <rect x="14" y="3" width="7" height="5" rx="1" />
                        <rect x="14" y="12" width="7" height="9" rx="1" />
                        <rect x="3" y="16" width="7" height="5" rx="1" />
                    </svg>
                    <span>Bảng điều khiển</span>
                </a>

                <div class="nav-section-title">Quản lý cửa hàng</div>
                <a href="${pageContext.request.contextPath}/admin/product-manage"
                    class="nav-link ${currentTab == 'products' ? 'active' : ''}" ${currentTab=='products'
                    ? 'aria-current="page"' : '' }>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
                        stroke-linejoin="round" aria-hidden="true">
                        <path d="M10 2v2" />
                        <path d="M14 2v2" />
                        <path
                            d="M16 8a1 1 0 0 1 1 1v8a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V9a1 1 0 0 1 1-1h14a4 4 0 1 1 0 8h-1" />
                        <path d="M6 2v2" />
                    </svg>
                    <span>Quản lý sản phẩm</span>
                </a>

                <a href="${pageContext.request.contextPath}/admin/category-manage"
                    class="nav-link ${currentTab == 'categories' ? 'active' : ''}" ${currentTab=='categories'
                    ? 'aria-current="page"' : '' }>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
                        stroke-linejoin="round" aria-hidden="true">
                        <path
                            d="M4 20h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.93a2 2 0 0 1-1.66-.9l-.82-1.2A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13c0 1.1.9 2 2 2Z" />
                    </svg>
                    <span>Quản lý danh mục</span>
                </a>

                <a href="${pageContext.request.contextPath}/admin/order-manage"
                    class="nav-link ${currentTab == 'orders' ? 'active' : ''}" ${currentTab=='orders'
                    ? 'aria-current="page"' : '' }>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
                        stroke-linejoin="round" aria-hidden="true">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                        <polyline points="14 2 14 8 20 8" />
                        <line x1="16" y1="13" x2="8" y2="13" />
                        <line x1="16" y1="17" x2="8" y2="17" />
                    </svg>
                    <span>Quản lý hóa đơn</span>
                </a>

                <a href="${pageContext.request.contextPath}/admin/user-manage"
                    class="nav-link ${currentTab == 'users' ? 'active' : ''}" ${currentTab=='users'
                    ? 'aria-current="page"' : '' }>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
                        stroke-linejoin="round" aria-hidden="true">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                        <circle cx="9" cy="7" r="4" />
                        <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
                        <path d="M16 3.13a4 4 0 0 1 0 7.75" />
                    </svg>
                    <span>Quản lý nhân sự</span>
                </a>
            </nav>

            <div class="sidebar-footer">
                <a href="${pageContext.request.contextPath}/logout" class="nav-link logout">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
                        stroke-linejoin="round" aria-hidden="true">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                        <polyline points="16 17 21 12 16 7" />
                        <line x1="21" y1="12" x2="9" y2="12" />
                    </svg>
                    <span>Đăng xuất</span>
                </a>
            </div>
        </aside>

        <script>
            (function () {
                document.addEventListener("DOMContentLoaded", function () {
                    const sidebar = document.getElementById("adminSidebar");
                    const backdrop = document.getElementById("sidebarBackdrop");
                    const btnOpen = document.getElementById("btnOpenSidebar");
                    const btnClose = document.getElementById("btnCloseSidebar");
                    if (!sidebar || !backdrop) return;

                    function setSidebarOpen(isOpen) {
                        sidebar.classList.toggle("is-open", isOpen);
                        backdrop.classList.toggle("is-open", isOpen);
                        if (btnOpen) btnOpen.setAttribute("aria-expanded", String(isOpen));
                    }

                    if (btnOpen) btnOpen.addEventListener("click", () => setSidebarOpen(true));
                    if (btnClose) btnClose.addEventListener("click", () => setSidebarOpen(false));
                    backdrop.addEventListener("click", () => setSidebarOpen(false));

                    document.addEventListener("keydown", function (e) {
                        if (e.key === "Escape" && sidebar.classList.contains("is-open")) {
                            setSidebarOpen(false);
                            if (btnOpen) btnOpen.focus();
                        }
                    });
                });
            })();
        </script>