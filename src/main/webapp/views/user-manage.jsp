<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Quản Lý Nhân Sự — PolyCoffee</title>
                <link rel="preconnect" href="https://fonts.googleapis.com">
                <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                <link
                    href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@600;700&display=swap"
                    rel="stylesheet">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/admin-dashboard.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/user-manage.css">
            </head>

            <body>
                <c:set var="baseUrl" value="${pageContext.request.contextPath}/admin/user-manage" />
                <c:set var="openStaffModal" value="${not empty form or isEdit}" />

                <div class="admin-layout">
                    <jsp:include page="/views/components/admin-sidebar.jsp">
                        <jsp:param name="activePage" value="users" />
                    </jsp:include>

                    <div class="main-wrapper">
                        <main class="user-content">
                            <!-- Header -->
                            <div class="page-header">
                                <div class="page-header-left">
                                    <button type="button" class="btn-menu-toggle" id="btnOpenSidebar"
                                        aria-label="Mở thanh điều hướng" aria-controls="adminSidebar"
                                        aria-expanded="false">
                                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round" aria-hidden="true">
                                            <line x1="3" y1="6" x2="21" y2="6" />
                                            <line x1="3" y1="12" x2="21" y2="12" />
                                            <line x1="3" y1="18" x2="21" y2="18" />
                                        </svg>
                                    </button>
                                    <div>
                                        <h1>Quản Lý Nhân Sự</h1>
                                        <p class="subtitle">Quản lý tài khoản, phân quyền và trạng thái hoạt động của
                                            nhân viên</p>
                                    </div>
                                </div>

                                <div class="page-header-actions">
                                    <a href="${baseUrl}" class="btn btn-secondary">Tải lại</a>
                                    <button type="button" class="btn btn-primary" id="btnOpenCreateModal">
                                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2.2" stroke-linecap="round"
                                            stroke-linejoin="round" aria-hidden="true">
                                            <line x1="12" y1="5" x2="12" y2="19" />
                                            <line x1="5" y1="12" x2="19" y2="12" />
                                        </svg>
                                        <span>Thêm nhân viên</span>
                                    </button>
                                </div>
                            </div>

                            <!-- Flash Messages -->
                            <c:if test="${not empty message}">
                                <div class="alert alert-success" role="status">${message}</div>
                            </c:if>
                            <c:if test="${not empty error and not openStaffModal}">
                                <div class="alert alert-error" role="alert">${error}</div>
                            </c:if>

                            <!-- KPI Stats -->
                            <section class="stats-grid" aria-label="Thống kê nhân sự">
                                <div class="stat-card">
                                    <div>
                                        <div class="stat-label">Tổng số nhân viên</div>
                                        <div class="stat-value">${totalStaff}</div>
                                    </div>
                                    <div class="stat-icon is-brand" aria-hidden="true">
                                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round">
                                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                                            <circle cx="9" cy="7" r="4" />
                                            <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
                                            <path d="M16 3.13a4 4 0 0 1 0 7.75" />
                                        </svg>
                                    </div>
                                </div>

                                <div class="stat-card">
                                    <div>
                                        <div class="stat-label">Đang hoạt động</div>
                                        <div class="stat-value">${activeStaff}</div>
                                    </div>
                                    <div class="stat-icon is-active" aria-hidden="true">
                                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round">
                                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
                                            <polyline points="22 4 12 14.01 9 11.01" />
                                        </svg>
                                    </div>
                                </div>

                                <div class="stat-card">
                                    <div>
                                        <div class="stat-label">Đang bị khóa</div>
                                        <div class="stat-value">${lockedStaff}</div>
                                    </div>
                                    <div class="stat-icon is-locked" aria-hidden="true">
                                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                            stroke-linejoin="round">
                                            <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
                                            <path d="M7 11V7a5 5 0 0 1 10 0v4" />
                                        </svg>
                                    </div>
                                </div>
                            </section>

                            <!-- Filter + Table Card -->
                            <section class="panel-card" aria-label="Danh sách nhân viên">
                                <form class="filter-bar" action="${baseUrl}" method="get">
                                    <div class="filter-group is-search">
                                        <label for="filterKeyword">Tìm kiếm</label>
                                        <input type="text" id="filterKeyword" name="keyword" class="form-control"
                                            value="${keyword}" placeholder="Nhập họ tên, username, email hoặc SĐT...">
                                    </div>

                                    <div class="filter-group">
                                        <label for="filterRole">Chức vụ</label>
                                        <select id="filterRole" name="roleId" class="form-control">
                                            <option value="0">Tất cả chức vụ</option>
                                            <c:forEach var="r" items="${staffRoles}">
                                                <option value="${r.id}" ${selectedRoleId==r.id ? 'selected' : '' }>
                                                    ${r.name}
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <div class="filter-group">
                                        <label for="filterStatus">Trạng thái</label>
                                        <select id="filterStatus" name="status" class="form-control">
                                            <option value="all" ${selectedStatus=='all' || empty selectedStatus
                                                ? 'selected' : '' }>Tất cả</option>
                                            <option value="active" ${selectedStatus=='active' ? 'selected' : '' }>Đang
                                                hoạt động</option>
                                            <option value="locked" ${selectedStatus=='locked' ? 'selected' : '' }>Đã
                                                khóa</option>
                                        </select>
                                    </div>

                                    <div class="filter-actions">
                                        <button type="submit" class="btn btn-primary">Lọc</button>
                                        <a href="${baseUrl}" class="btn btn-secondary">Xóa lọc</a>
                                    </div>
                                </form>

                                <div class="table-responsive">
                                    <table class="staff-table">
                                        <thead>
                                            <tr>
                                                <th>ID</th>
                                                <th>Nhân viên</th>
                                                <th>Liên hệ</th>
                                                <th>Chức vụ</th>
                                                <th>Trạng thái</th>
                                                <th>Thao tác</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:choose>
                                                <c:when test="${empty users}">
                                                    <tr>
                                                        <td colspan="6" class="empty-state">
                                                            Không tìm thấy nhân viên nào phù hợp với điều kiện lọc.
                                                        </td>
                                                    </tr>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach var="u" items="${users}">
                                                        <tr>
                                                            <td>#${u.id}</td>
                                                            <td>
                                                                <div class="staff-name-cell">
                                                                    <span class="staff-fullname">${u.fullName}</span>
                                                                    <span class="staff-username">@${u.username}</span>
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <div class="contact-cell">
                                                                    <span>${not empty u.email ? u.email : '—'}</span>
                                                                    <span class="contact-muted">${not empty u.phone ?
                                                                        u.phone : 'Chưa có SĐT'}</span>
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <span class="badge badge-role">
                                                                    ${not empty roleMap[u.roleId] ? roleMap[u.roleId] :
                                                                    'N/A'}
                                                                </span>
                                                            </td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${u.active}">
                                                                        <span class="badge badge-active">
                                                                            <span class="badge-dot"
                                                                                aria-hidden="true"></span>
                                                                            Hoạt động
                                                                        </span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <span class="badge badge-locked">
                                                                            <span class="badge-dot"
                                                                                aria-hidden="true"></span>
                                                                            Đã khóa
                                                                        </span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                            <td>
                                                                <div class="row-actions">
                                                                    <a href="${baseUrl}?action=edit&id=${u.id}"
                                                                        class="btn-icon-action" title="Sửa thông tin">
                                                                        Sửa
                                                                    </a>

                                                                    <button type="button"
                                                                        class="btn-icon-action btn-open-pwd-modal"
                                                                        data-user-id="${u.id}"
                                                                        data-user-name="${u.fullName} (@${u.username})"
                                                                        title="Đặt lại mật khẩu">
                                                                        Đổi MK
                                                                    </button>

                                                                    <form class="inline-form" action="${baseUrl}"
                                                                        method="post"
                                                                        onsubmit="return confirm('Bạn có chắc muốn ${u.active ? 'khóa' : 'mở khóa'} tài khoản @${u.username}?');">
                                                                        <input type="hidden" name="action"
                                                                            value="toggle-active">
                                                                        <input type="hidden" name="id" value="${u.id}">
                                                                        <button type="submit"
                                                                            class="btn-icon-action ${u.active ? 'is-warning' : 'is-success'}">
                                                                            ${u.active ? 'Khóa' : 'Mở khóa'}
                                                                        </button>
                                                                    </form>

                                                                    <form class="inline-form" action="${baseUrl}"
                                                                        method="post"
                                                                        onsubmit="return confirm('Xóa cứng nhân viên @${u.username}? Hành động này không thể hoàn tác!');">
                                                                        <input type="hidden" name="action"
                                                                            value="delete">
                                                                        <input type="hidden" name="id" value="${u.id}">
                                                                        <button type="submit"
                                                                            class="btn-icon-action is-danger">
                                                                            Xóa
                                                                        </button>
                                                                    </form>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                </c:otherwise>
                                            </c:choose>
                                        </tbody>
                                    </table>
                                </div>
                            </section>
                        </main>
                    </div>
                </div>

                <!-- ===== MODAL 1: THÊM / SỬA NHÂN VIÊN ===== -->
                <div class="modal-backdrop ${openStaffModal ? 'is-open' : ''}" id="staffModal" role="dialog"
                    aria-modal="true" aria-labelledby="staffModalTitle">
                    <div class="modal-dialog">
                        <div class="modal-header">
                            <h2 id="staffModalTitle">${isEdit ? 'Cập Nhật Nhân Viên' : 'Thêm Nhân Viên Mới'}</h2>
                            <button type="button" class="btn-modal-close" data-close-modal="staffModal"
                                aria-label="Đóng cửa sổ">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <line x1="18" y1="6" x2="6" y2="18" />
                                    <line x1="6" y1="6" x2="18" y2="18" />
                                </svg>
                            </button>
                        </div>

                        <form action="${baseUrl}" method="post" id="staffForm">
                            <input type="hidden" name="action" id="staffFormAction"
                                value="${isEdit ? 'update' : 'create'}">
                            <c:if test="${isEdit}">
                                <input type="hidden" name="id" value="${form.id}">
                            </c:if>

                            <div class="modal-body">
                                <c:if test="${not empty error and openStaffModal}">
                                    <div class="alert alert-error" id="staffModalError" role="alert">${error}</div>
                                </c:if>
                                <div class="modal-form-grid">
                                    <div class="form-field">
                                        <label for="username">Tên đăng nhập <span class="required-mark">*</span></label>
                                        <input type="text" id="username" name="username" class="form-control"
                                            value="${form.username}" placeholder="vd: nv_barista01" ${isEdit
                                            ? 'readonly' : 'required' }>
                                        <span class="field-hint">3–30 ký tự, không dấu, không khoảng trắng</span>
                                    </div>

                                    <div class="form-field" id="passwordFieldWrapper"
                                        style="${isEdit ? 'display:none;' : ''}">
                                        <label for="password">Mật khẩu khởi tạo <span
                                                class="required-mark">*</span></label>
                                        <input type="password" id="password" name="password" class="form-control"
                                            minlength="6" placeholder="Tối thiểu 6 ký tự" ${isEdit ? '' : 'required' }>
                                    </div>

                                    <div class="form-field full-width">
                                        <label for="fullName">Họ và tên <span class="required-mark">*</span></label>
                                        <input type="text" id="fullName" name="fullName" class="form-control"
                                            value="${form.fullName}" placeholder="Nhập họ tên đầy đủ" required>
                                    </div>

                                    <div class="form-field">
                                        <label for="email">Email</label>
                                        <input type="email" id="email" name="email" class="form-control"
                                            value="${form.email}" placeholder="nhanvien@polycoffee.vn">
                                    </div>

                                    <div class="form-field">
                                        <label for="phone">Số điện thoại</label>
                                        <input type="tel" id="phone" name="phone" class="form-control"
                                            value="${form.phone}" placeholder="09xxxxxxxx (10 số)">
                                    </div>

                                    <div class="form-field full-width">
                                        <label for="roleId">Chức vụ <span class="required-mark">*</span></label>
                                        <select id="roleId" name="roleId" class="form-control" required>
                                            <option value="">-- Chọn chức vụ --</option>
                                            <c:forEach var="r" items="${staffRoles}">
                                                <option value="${r.id}" ${form.roleId==r.id ? 'selected' : '' }>
                                                    ${r.name}
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <div class="form-field full-width">
                                        <div class="checkbox-inline">
                                            <input type="checkbox" id="active" name="active" value="true" ${empty form
                                                || form.active ? 'checked' : '' }>
                                            <input type="hidden" name="active" value="false">
                                            <label for="active">Cho phép tài khoản hoạt động</label>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary"
                                    data-close-modal="staffModal">Hủy</button>
                                <button type="submit" class="btn btn-primary" id="staffSubmitBtn">
                                    ${isEdit ? 'Lưu thay đổi' : 'Tạo nhân viên'}
                                </button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- ===== MODAL 2: ĐẶT LẠI MẬT KHẨU ===== -->
                <div class="modal-backdrop" id="passwordModal" role="dialog" aria-modal="true"
                    aria-labelledby="passwordModalTitle">
                    <div class="modal-dialog is-sm">
                        <div class="modal-header">
                            <h2 id="passwordModalTitle">Đặt Lại Mật Khẩu</h2>
                            <button type="button" class="btn-modal-close" data-close-modal="passwordModal"
                                aria-label="Đóng cửa sổ">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <line x1="18" y1="6" x2="6" y2="18" />
                                    <line x1="6" y1="6" x2="18" y2="18" />
                                </svg>
                            </button>
                        </div>

                        <form action="${baseUrl}" method="post">
                            <input type="hidden" name="action" value="change-password">
                            <input type="hidden" name="id" id="pwdUserId">

                            <div class="modal-body">
                                <p class="subtitle" style="margin: 0 0 16px;">
                                    Nhân viên: <strong id="pwdUserName"></strong>
                                </p>
                                <div class="modal-form-grid">
                                    <div class="form-field full-width">
                                        <label for="newPassword">Mật khẩu mới <span
                                                class="required-mark">*</span></label>
                                        <input type="password" id="newPassword" name="newPassword" class="form-control"
                                            minlength="6" placeholder="Tối thiểu 6 ký tự" required>
                                    </div>
                                    <div class="form-field full-width">
                                        <label for="confirmPassword">Xác nhận mật khẩu <span
                                                class="required-mark">*</span></label>
                                        <input type="password" id="confirmPassword" name="confirmPassword"
                                            class="form-control" minlength="6" placeholder="Nhập lại mật khẩu mới"
                                            required>
                                    </div>
                                </div>
                            </div>

                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary"
                                    data-close-modal="passwordModal">Hủy</button>
                                <button type="submit" class="btn btn-primary">Cập nhật mật khẩu</button>
                            </div>
                        </form>
                    </div>
                </div>

                <script>
                    (function () {
                        // Mobile sidebar toggle
                        const sidebar = document.getElementById('adminSidebar');
                        const backdrop = document.getElementById('sidebarBackdrop');
                        const btnOpenSidebar = document.getElementById('btnOpenSidebar');
                        const btnCloseSidebar = document.getElementById('btnCloseSidebar');

                        function toggleSidebar(open) {
                            if (!sidebar || !backdrop) return;
                            sidebar.classList.toggle('open', open);
                            backdrop.classList.toggle('open', open);
                            if (btnOpenSidebar) btnOpenSidebar.setAttribute('aria-expanded', String(open));
                        }

                        if (btnOpenSidebar) btnOpenSidebar.addEventListener('click', () => toggleSidebar(true));
                        if (btnCloseSidebar) btnCloseSidebar.addEventListener('click', () => toggleSidebar(false));
                        if (backdrop) backdrop.addEventListener('click', () => toggleSidebar(false));

                        // Modal helpers
                        const staffModal = document.getElementById('staffModal');
                        const passwordModal = document.getElementById('passwordModal');
                        const btnOpenCreate = document.getElementById('btnOpenCreateModal');

                        function closeModal(modalEl) {
                            if (!modalEl) return;
                            modalEl.classList.remove('is-open');
                            // Nếu đang mở từ ?action=edit&id=..., xóa query để F5 không mở lại modal sửa
                            if (modalEl === staffModal && window.location.search.includes('action=edit')) {
                                window.history.replaceState({}, '', '${baseUrl}');
                            }
                        }

                        // Nút Thêm nhân viên -> reset form về chế độ create
                        if (btnOpenCreate) {
                            btnOpenCreate.addEventListener('click', () => {
                                document.getElementById('staffModalTitle').textContent = 'Thêm Nhân Viên Mới';
                                document.getElementById('staffFormAction').value = 'create';
                                document.getElementById('staffSubmitBtn').textContent = 'Tạo nhân viên';

                                const idInput = document.querySelector('#staffForm input[name="id"]');
                                if (idInput) idInput.remove();

                                const usernameInput = document.getElementById('username');
                                usernameInput.readOnly = false;
                                usernameInput.required = true;
                                usernameInput.value = '';

                                const pwdWrapper = document.getElementById('passwordFieldWrapper');
                                const pwdInput = document.getElementById('password');
                                pwdWrapper.style.display = '';
                                pwdInput.required = true;
                                pwdInput.value = '';

                                document.getElementById('fullName').value = '';
                                document.getElementById('email').value = '';
                                document.getElementById('phone').value = '';
                                document.getElementById('roleId').value = '';
                                document.getElementById('active').checked = true;

                                const modalErr = document.getElementById('staffModalError');
                                if (modalErr) modalErr.remove();

                                staffModal.classList.add('is-open');
                                usernameInput.focus();
                            });
                        }

                        // Nút Đổi mật khẩu trên từng dòng
                        document.querySelectorAll('.btn-open-pwd-modal').forEach((btn) => {
                            btn.addEventListener('click', () => {
                                document.getElementById('pwdUserId').value = btn.dataset.userId;
                                document.getElementById('pwdUserName').textContent = btn.dataset.userName;
                                document.getElementById('newPassword').value = '';
                                document.getElementById('confirmPassword').value = '';
                                passwordModal.classList.add('is-open');
                                document.getElementById('newPassword').focus();
                            });
                        });

                        // Đóng modal bằng nút X, nút Hủy, click ra ngoài hoặc phím Esc
                        document.querySelectorAll('[data-close-modal]').forEach((btn) => {
                            btn.addEventListener('click', () => closeModal(document.getElementById(btn.dataset.closeModal)));
                        });

                        [staffModal, passwordModal].forEach((modal) => {
                            if (!modal) return;
                            modal.addEventListener('click', (e) => {
                                if (e.target === modal) closeModal(modal);
                            });
                        });

                        document.addEventListener('keydown', (e) => {
                            if (e.key === 'Escape') {
                                closeModal(staffModal);
                                closeModal(passwordModal);
                            }
                        });
                    })();
                </script>
            </body>

            </html>