<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<fmt:setLocale value="vi_VN" />

<c:set var="p" value="${cardProduct}" />
<c:set var="pCategoryName" value="${not empty cardCategoryName ? cardCategoryName : categoryMap[p.categoryId]}" />
<c:set var="pSizes" value="${not empty cardSizes ? cardSizes : productSizesMap[p.id]}" />
<c:set var="pMinPrice" value="${not empty cardMinPrice ? cardMinPrice : minPriceMap[p.id]}" />

<c:set var="resolvedImageUrl" value="" />
<c:if test="${not empty p.imageUrl}">
    <c:set var="ctxPrefix" value="${pageContext.request.contextPath}/" />
    <c:choose>
        <c:when test="${fn:startsWith(p.imageUrl, 'http://') || fn:startsWith(p.imageUrl, 'https://') || fn:startsWith(p.imageUrl, ctxPrefix)}">
            <c:set var="resolvedImageUrl" value="${p.imageUrl}" />
        </c:when>
        <c:when test="${fn:startsWith(p.imageUrl, '/')}">
            <c:set var="resolvedImageUrl" value="${pageContext.request.contextPath}${p.imageUrl}" />
        </c:when>
        <c:otherwise>
            <c:set var="resolvedImageUrl" value="${pageContext.request.contextPath}/${p.imageUrl}" />
        </c:otherwise>
    </c:choose>
</c:if>

<article class="product-card ${p.available ? '' : 'is-unavailable-card'}"
         onclick="openProductModal(this)"
         data-product-id="${p.id}"
         data-product-name="${fn:escapeXml(p.name)}"
         data-product-category="${fn:escapeXml(not empty pCategoryName ? pCategoryName : 'Đồ uống')}"
         data-product-desc="${fn:escapeXml(not empty p.description ? p.description : 'Hương vị đặc trưng được pha chế tươi mới mỗi ngày tại PolyCoffee.')}"
         data-product-image="${fn:escapeXml(resolvedImageUrl)}"
         data-product-available="${p.available}">

    <div class="product-card__media">
        <c:choose>
            <c:when test="${not empty resolvedImageUrl}">
                <img src="${fn:escapeXml(resolvedImageUrl)}"
                     alt="${fn:escapeXml(p.name)}"
                     class="product-card__img"
                     loading="lazy"
                     onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <div class="product-card__placeholder" style="display: none;">
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M4 7h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V7Zm12 2h2.5a2.5 2.5 0 0 1 0 5H16V9ZM3 21h14"
                              fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>
                    </svg>
                    <span>PolyCoffee</span>
                </div>
            </c:when>
            <c:otherwise>
                <div class="product-card__placeholder">
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M4 7h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V7Zm12 2h2.5a2.5 2.5 0 0 1 0 5H16V9ZM3 21h14"
                              fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>
                    </svg>
                    <span>PolyCoffee</span>
                </div>
            </c:otherwise>
        </c:choose>

        <span class="product-card__category">
            <c:out value="${not empty pCategoryName ? pCategoryName : 'Thực đơn'}" />
        </span>

        <span class="product-card__status ${p.available ? 'is-available' : 'is-unavailable'}">
            ${p.available ? 'Còn món' : 'Hết món'}
        </span>
    </div>

    <div class="product-card__body">
        <h3 class="product-card__title">
            <c:out value="${p.name}" />
        </h3>

        <p class="product-card__desc">
            <c:choose>
                <c:when test="${not empty p.description}">
                    <c:out value="${p.description}" />
                </c:when>
                <c:otherwise>Hương vị đặc trưng được pha chế tươi mới mỗi ngày tại PolyCoffee.</c:otherwise>
            </c:choose>
        </p>

        <c:if test="${not empty pSizes}">
            <div class="product-card__sizes" role="group" aria-label="Chọn kích cỡ">
                <c:forEach var="sz" items="${pSizes}" varStatus="st">
                    <fmt:formatNumber value="${sz.price}" type="number" maxFractionDigits="0" groupingUsed="true" var="szFormattedPrice" />
                        <button type="button"
                            class="size-chip ${st.first ? 'is-active' : ''}"
                            data-size-id="${sz.id}"
                            data-size="${fn:escapeXml(sz.size)}"
                            data-price="${szFormattedPrice} ₫"
                            onclick="event.stopPropagation(); selectCardSize(this)">
                        Size <c:out value="${sz.size}" />
                    </button>
                </c:forEach>
            </div>
        </c:if>
    </div>

    <div class="product-card__footer">
        <div class="product-card__price-wrap">
            <span class="product-card__price-label">Giá bán</span>
            <span class="product-card__price">
                <c:choose>
                    <c:when test="${not empty pSizes}">
                        <fmt:formatNumber value="${pSizes[0].price}" type="number" maxFractionDigits="0" groupingUsed="true" /> ₫
                    </c:when>
                    <c:when test="${not empty pMinPrice}">
                        <fmt:formatNumber value="${pMinPrice}" type="number" maxFractionDigits="0" groupingUsed="true" /> ₫
                    </c:when>
                    <c:otherwise>Liên hệ</c:otherwise>
                </c:choose>
            </span>
        </div>

                <button type="button"
                class="product-card__action"
                ${p.available ? '' : 'disabled'}
                onclick="event.stopPropagation(); addToCartFromCard(this)">
            + Thêm vào giỏ
        </button>
    </div>
</article>
