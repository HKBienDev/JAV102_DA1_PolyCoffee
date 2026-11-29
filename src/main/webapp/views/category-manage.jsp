<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Quản Lý Danh Mục — PolyCoffee</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/admin-dashboard.css">
            <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/product-manage.css">
        </head>


                <body style="padding: 0;">
                    <div class="admin-layout">
                        <jsp:include page="/views/components/admin-sidebar.jsp">
                            <jsp:param name="activePage" value="categories" />
                        </jsp:include>

                        <div class="main-wrapper" style="padding: 24px;">
                            <div class="container">
                                <div class="page-header">
                                    <div>
                                        <h1>Quản Lý Danh Mục</h1>
                                        <p class="subtitle">Thêm - Sửa - Xóa - Ẩn/Hiện các nhóm đồ uống, bánh ngọt
                                            (Entity: Category)
                                        </p>
                                    </div>
                                    <div style="display: flex; gap: 8px;">
                                        <a href="${pageContext.request.contextPath}/product-manage"
                                            class="btn btn-update">Sang QL Sản
                                            phẩm</a>
                                        <a href="${pageContext.request.contextPath}/category-manage"
                                            class="btn btn-reset">Tải lại</a>
                                    </div>
                                </div>

                                <c:if test="${not empty message}">
                                    <div class="alert alert-success">${message}</div>
                                </c:if>
                                <c:if test="${not empty error}">
                                    <div class="alert alert-error">${error}</div>
                                </c:if>

                                <div class="card">
                                    <h2>Thông tin danh mục</h2>
                                    <form action="${pageContext.request.contextPath}/category-manage" method="post">
                                        <div class="form-grid">
                                            <div class="form-group">
                                                <label for="id">ID danh mục</label>
                                                <input type="number" id="id" name="id"
                                                    value="${form.id > 0 ? form.id : ''}" readonly
                                                    placeholder="Tự tăng khi thêm mới">
                                            </div>

                                            <div class="form-group">
                                                <label for="name">Tên danh mục</label>
                                                <input type="text" id="name" name="name" value="${form.name}"
                                                    placeholder="Ví dụ: Cà phê, Trà trái cây, Đá xay..." required>
                                            </div>

                                            <div class="form-group full-width">
                                                <label for="description">Mô tả danh mục</label>
                                                <textarea id="description" name="description" rows="2"
                                                    placeholder="Nhập mô tả ngắn cho danh mục...">${form.description}</textarea>
                                            </div>

                                            <div class="form-group full-width">
                                                <div class="checkbox-row">
                                                    <input type="checkbox" id="active" name="active" value="true"
                                                        ${empty form || form.active ? 'checked' : '' }>
                                                    <label for="active">Đang hoạt động (Hiển thị trên menu bán
                                                        hàng)</label>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="btn-group">
                                            <button type="submit" name="action" value="create" class="btn btn-add">Thêm
                                                mới</button>
                                            <button type="submit" name="action" value="update"
                                                class="btn btn-update">Cập nhật</button>
                                            <c:if test="${not empty form and form.id > 0}">
                                                <button type="submit" name="action" value="delete"
                                                    class="btn btn-delete"
                                                    onclick="return confirm('Bạn có chắc muốn xóa danh mục này không?');">Xóa</button>
                                            </c:if>
                                            <a href="${pageContext.request.contextPath}/category-manage"
                                                class="btn btn-reset">Làm mới
                                                form</a>
                                        </div>
                                    </form>
                                </div>

                                <div class="card">
                                    <div class="toolbar">
                                        <h2 style="margin: 0;">Danh sách danh mục</h2>
                                        <form action="${pageContext.request.contextPath}/category-manage" method="get"
                                            class="search-form">
                                            <input type="text" name="keyword" value="${param.keyword}"
                                                placeholder="Tìm tên hoặc mô tả danh mục...">
                                            <button type="submit" class="btn btn-update btn-sm">Tìm</button>
                                        </form>
                                    </div>

                                    <div class="table-wrapper">
                                        <table>
                                            <thead>
                                                <tr>
                                                    <th>ID</th>
                                                    <th>Tên danh mục</th>
                                                    <th>Mô tả</th>
                                                    <th>Trạng thái</th>
                                                    <th>Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="cat" items="${categories}">
                                                    <tr>
                                                        <td>${cat.id}</td>
                                                        <td><strong>${cat.name}</strong></td>
                                                        <td>${not empty cat.description ? cat.description : '—'}</td>
                                                        <td>
                                                            <span
                                                                class="badge ${cat.active ? 'badge-active' : 'badge-inactive'}">
                                                                ${cat.active ? 'Đang hoạt động' : 'Đã ẩn'}
                                                            </span>
                                                        </td>
                                                        <td class="actions-cell">
                                                            <a href="${pageContext.request.contextPath}/category-manage?action=edit&id=${cat.id}"
                                                                class="btn btn-update btn-sm">Sửa</a>

                                                            <form
                                                                action="${pageContext.request.contextPath}/category-manage"
                                                                method="post">
                                                                <input type="hidden" name="id" value="${cat.id}">
                                                                <button type="submit" name="action"
                                                                    value="toggle-active" class="btn btn-reset btn-sm">
                                                                    ${cat.active ? 'Ẩn' : 'Hiện'}
                                                                </button>
                                                            </form>

                                                            <form
                                                                action="${pageContext.request.contextPath}/category-manage"
                                                                method="post">
                                                                <input type="hidden" name="id" value="${cat.id}">
                                                                <button type="submit" name="action" value="delete"
                                                                    class="btn btn-delete btn-sm"
                                                                    onclick="return confirm('Xóa danh mục #${cat.id} (${cat.name})?');">Xóa</button>
                                                            </form>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                                <c:if test="${empty categories}">
                                                    <tr>
                                                        <td colspan="5" class="empty-row">Chưa có danh mục nào trong
                                                            danh sách.</td>
                                                    </tr>
                                                </c:if>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </body>

        </html>