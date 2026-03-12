<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="common/header.jsp" %>
<%@ include file="common/sidebar.jsp" %>

<div class="page-header d-flex align-items-center justify-content-between flex-wrap gap-2">
    <div>
        <h1><i class="bi bi-bar-chart-line me-2 text-primary"></i>Reports</h1>
        <p class="text-muted mb-0 small">Monthly reconciliation and revenue summaries</p>
    </div>

    <!-- Month / Year filter form -->
    <form method="get" action="${pageContext.request.contextPath}/reports" class="d-flex gap-2 align-items-center">
        <select name="month" class="form-select form-select-sm" style="width:130px;">
            <c:forEach begin="1" end="12" var="m">
                <option value="${m}" ${selectedMonth == m ? 'selected' : ''}>
                    <fmt:parseDate value="${m}" pattern="M" var="mDate"/>
                    <fmt:formatDate value="${mDate}" pattern="MMMM"/>
                </option>
            </c:forEach>
        </select>
        <select name="year" class="form-select form-select-sm" style="width:100px;">
            <c:forEach var="yr" items="${availableYears}">
                <option value="${yr}" ${selectedYear == yr ? 'selected' : ''}>${yr}</option>
            </c:forEach>
        </select>
        <button type="submit" class="btn btn-em-primary btn-sm">
            <i class="bi bi-funnel me-1"></i>Filter
        </button>
    </form>
</div>

<!-- ============ IDMC_ADMIN VIEW ============ -->
<c:if test="${sessionScope.loggedInUser.role == 'IDMC_ADMIN'}">

    <!-- Monthly Customer-wise Report -->
    <h6 class="mb-2 text-muted small text-uppercase fw-bold letter-spacing-1">
        <i class="bi bi-calendar3 me-1"></i>
        Monthly Report — Month ${selectedMonth} / ${selectedYear}
    </h6>
    <div class="em-card p-0 mb-4">
        <div class="table-responsive">
            <table class="table em-table mb-0">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Customer</th>
                        <th>Transactions</th>
                        <th>Total Qty (L)</th>
                        <th>Total Revenue</th>
                    </tr>
                </thead>
                <tbody>
                    <c:set var="grandTxn" value="0"/>
                    <c:set var="grandQty" value="0"/>
                    <c:set var="grandRev" value="0"/>
                    <c:forEach var="r" items="${monthlyReport}" varStatus="st">
                        <c:set var="grandTxn" value="${grandTxn + r.txn_count}"/>
                        <c:set var="grandQty" value="${grandQty + r.total_quantity}"/>
                        <c:set var="grandRev" value="${grandRev + r.total_revenue}"/>
                        <tr>
                            <td class="text-muted">${st.count}</td>
                            <td class="fw-500"><c:out value="${r.customer_name}"/></td>
                            <td>${r.txn_count}</td>
                            <td><fmt:formatNumber value="${r.total_quantity}" pattern="0.000"/></td>
                            <td class="fw-bold text-warning">
                                ₹<fmt:formatNumber value="${r.total_revenue}" pattern="#,##0.00"/>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty monthlyReport}">
                        <tr><td colspan="5" class="text-center text-muted py-4">No transaction data for this period.</td></tr>
                    </c:if>
                    <c:if test="${not empty monthlyReport}">
                        <tr style="border-top:2px solid rgba(255,255,255,0.15);">
                            <td colspan="2" class="fw-bold text-end text-muted">TOTAL</td>
                            <td class="fw-bold">${grandTxn}</td>
                            <td class="fw-bold"><fmt:formatNumber value="${grandQty}" pattern="0.000"/></td>
                            <td class="fw-bold text-success fs-6">
                                ₹<fmt:formatNumber value="${grandRev}" pattern="#,##0.00"/>
                            </td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Annual Customer Revenue Summary -->
    <h6 class="mb-2 text-muted small text-uppercase fw-bold">
        <i class="bi bi-trophy me-1"></i>Annual Revenue Summary — ${selectedYear}
    </h6>
    <div class="row g-3 mb-4">
        <c:forEach var="r" items="${annualSummary}" varStatus="st">
            <div class="col-md-4">
                <div class="em-card d-flex align-items-center gap-3">
                    <div class="kpi-icon" style="background:rgba(13,110,253,0.15);">
                        <i class="bi bi-building text-primary"></i>
                    </div>
                    <div>
                        <div class="fw-bold"><c:out value="${r.customerName}"/></div>
                        <div class="text-warning fw-bold fs-6">
                            ₹<fmt:formatNumber value="${r.totalRevenue}" pattern="#,##0.00"/>
                        </div>
                        <div class="text-muted small">
                            ${r.txnCount} txns &bull;
                            <fmt:formatNumber value="${r.totalQuantity}" pattern="0.00"/> L
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
        <c:if test="${empty annualSummary}">
            <div class="col-12">
                <div class="em-card text-center text-muted py-4">No annual data available.</div>
            </div>
        </c:if>
    </div>

</c:if>

<!-- ============ CUST_ADMIN VIEW (machine-level breakdown) ============ -->
<c:if test="${sessionScope.loggedInUser.role == 'CUST_ADMIN'}">

    <h6 class="mb-2 text-muted small text-uppercase fw-bold">
        <i class="bi bi-cpu me-1"></i>Machine-wise Report — Month ${selectedMonth} / ${selectedYear}
    </h6>
    <div class="em-card p-0 mb-4">
        <div class="table-responsive">
            <table class="table em-table mb-0">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Machine Code</th>
                        <th>Location</th>
                        <th>Transactions</th>
                        <th>Total Qty (L)</th>
                        <th>Total Revenue</th>
                    </tr>
                </thead>
                <tbody>
                    <c:set var="mGrandRev" value="0"/>
                    <c:forEach var="r" items="${machineReport}" varStatus="st">
                        <c:set var="mGrandRev" value="${mGrandRev + r.totalRevenue}"/>
                        <tr>
                            <td class="text-muted">${st.count}</td>
                            <td class="fw-bold text-info"><c:out value="${r.machineCode}"/></td>
                            <td><c:out value="${r.location}"/></td>
                            <td>${r.txnCount}</td>
                            <td><fmt:formatNumber value="${r.totalQuantity}" pattern="0.000"/></td>
                            <td class="fw-bold text-warning">
                                ₹<fmt:formatNumber value="${r.totalRevenue}" pattern="#,##0.00"/>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty machineReport}">
                        <tr><td colspan="6" class="text-center text-muted py-4">No data for this period.</td></tr>
                    </c:if>
                    <c:if test="${not empty machineReport}">
                        <tr style="border-top:2px solid rgba(255,255,255,0.15);">
                            <td colspan="5" class="fw-bold text-end text-muted">TOTAL REVENUE</td>
                            <td class="fw-bold text-success fs-6">
                                ₹<fmt:formatNumber value="${mGrandRev}" pattern="#,##0.00"/>
                            </td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>

</c:if>

<%@ include file="common/footer.jsp" %>
