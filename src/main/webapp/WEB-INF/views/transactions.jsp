<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="common/header.jsp" %>
<%@ include file="common/sidebar.jsp" %>

<div class="page-header d-flex align-items-center justify-content-between">
    <div>
        <h1><i class="bi bi-receipt me-2 text-primary"></i>Transactions</h1>
        <p class="text-muted mb-0 small">Real-time milk dispensing transaction log</p>
    </div>
</div>

<!-- Search/filter bar -->
<div class="em-card mb-3">
    <div class="row g-2 align-items-center">
        <div class="col-md-4">
            <input type="text" id="txnSearch" class="form-control form-control-sm"
                   placeholder="&#128269; Search machine, customer, ref…"/>
        </div>
        <div class="col-md-3">
            <select id="statusFilter" class="form-select form-select-sm">
                <option value="">All Statuses</option>
                <option value="SUCCESS">Success</option>
                <option value="FAILED">Failed</option>
                <option value="PENDING">Pending</option>
            </select>
        </div>
        <div class="col-md-3">
            <select id="modeFilter" class="form-select form-select-sm">
                <option value="">All Payment Modes</option>
                <option value="UPI">UPI</option>
                <option value="CASH">Cash</option>
                <option value="CARD">Card</option>
                <option value="RFID">RFID</option>
            </select>
        </div>
    </div>
</div>

<!-- Transactions Table -->
<div class="em-card p-0">
    <div class="table-responsive">
        <table class="table em-table mb-0" id="txnTable">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Date & Time</th>
                    <th>Machine</th>
                    <th>Customer</th>
                    <th>Qty (L)</th>
                    <th>Rate/L</th>
                    <th>Amount</th>
                    <th>Mode</th>
                    <th>Ref</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="t" items="${transactions}" varStatus="st">
                    <tr class="txn-row">
                        <td class="text-muted">${st.count}</td>
                        <td>
                            <fmt:formatDate value="${t.txnTime}" pattern="dd MMM yyyy"/>
                            <br><small class="text-muted"><fmt:formatDate value="${t.txnTime}" pattern="hh:mm a"/></small>
                        </td>
                        <td class="text-info fw-bold"><c:out value="${t.machineCode}"/></td>
                        <td><c:out value="${t.customerName}"/></td>
                        <td><fmt:formatNumber value="${t.quantityLtr}" pattern="0.000"/></td>
                        <td>₹<fmt:formatNumber value="${t.ratePerLtr}" pattern="0.00"/></td>
                        <td class="fw-bold">₹<fmt:formatNumber value="${t.amount}" pattern="#,##0.00"/></td>
                        <td><span class="badge bg-secondary px-2"><c:out value="${t.paymentMode}"/></span></td>
                        <td><small class="text-muted"><c:out value="${t.txnRef}"/></small></td>
                        <td>
                            <c:choose>
                                <c:when test="${t.paymentStatus == 'SUCCESS'}">
                                    <span class="badge badge-success rounded-pill px-3">Success</span>
                                </c:when>
                                <c:when test="${t.paymentStatus == 'FAILED'}">
                                    <span class="badge badge-failed rounded-pill px-3">Failed</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-pending rounded-pill px-3">Pending</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty transactions}">
                    <tr><td colspan="10" class="text-center text-muted py-4">No transactions found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<script>
// Client-side live search + filter
(function () {
    var searchEl  = document.getElementById('txnSearch');
    var statusEl  = document.getElementById('statusFilter');
    var modeEl    = document.getElementById('modeFilter');

    function applyFilters() {
        var search = searchEl.value.toLowerCase();
        var status = statusEl.value.toLowerCase();
        var mode   = modeEl.value.toLowerCase();
        var rows   = document.querySelectorAll('.txn-row');
        rows.forEach(function (row) {
            var text    = row.textContent.toLowerCase();
            var rowStat = row.cells[9].textContent.trim().toLowerCase();
            var rowMode = row.cells[7].textContent.trim().toLowerCase();
            var show = text.includes(search)
                && (status === '' || rowStat.includes(status))
                && (mode   === '' || rowMode.includes(mode));
            row.style.display = show ? '' : 'none';
        });
    }
    searchEl.addEventListener('input', applyFilters);
    statusEl.addEventListener('change', applyFilters);
    modeEl.addEventListener('change', applyFilters);
})();
</script>

<%@ include file="common/footer.jsp" %>
