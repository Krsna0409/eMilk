<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="common/header.jsp" %>
<%@ include file="common/sidebar.jsp" %>

<!-- Dashboard Page Content -->
<div class="page-header d-flex align-items-center justify-content-between">
    <div>
        <h1><i class="bi bi-speedometer2 me-2 text-primary"></i>Dashboard</h1>
        <p class="text-muted mb-0 small">Real-time overview of your eMilk ATM network</p>
    </div>
    <span class="badge bg-primary px-3 py-2">
        <i class="bi bi-calendar3 me-1"></i>
        <c:set var="now" value="<%=new java.util.Date()%>"/>
        <fmt:formatDate value="${now}" pattern="dd MMM yyyy, hh:mm a"/>
    </span>
</div>

<!-- ================================================================
     KPI Cards Row
     ================================================================ -->
<div class="row g-3 mb-4">

    <!-- Total Machines -->
    <div class="col-xl-3 col-md-6">
        <div class="kpi-card em-card">
            <div class="kpi-icon" style="background:rgba(13,110,253,0.15);">
                <i class="bi bi-cpu text-primary"></i>
            </div>
            <div>
                <div class="kpi-value">${totalMachines}</div>
                <div class="kpi-label">Total Machines</div>
            </div>
        </div>
    </div>

    <!-- Active Machines -->
    <div class="col-xl-3 col-md-6">
        <div class="kpi-card em-card">
            <div class="kpi-icon" style="background:rgba(25,135,84,0.15);">
                <i class="bi bi-check-circle text-success"></i>
            </div>
            <div>
                <div class="kpi-value text-success">${activeMachines}</div>
                <div class="kpi-label">Active Machines</div>
            </div>
        </div>
    </div>

    <!-- Total Transactions -->
    <div class="col-xl-3 col-md-6">
        <div class="kpi-card em-card">
            <div class="kpi-icon" style="background:rgba(13,202,240,0.15);">
                <i class="bi bi-receipt text-info"></i>
            </div>
            <div>
                <div class="kpi-value">${totalTransactions}</div>
                <div class="kpi-label">Total Transactions</div>
            </div>
        </div>
    </div>

    <!-- Total Revenue -->
    <div class="col-xl-3 col-md-6">
        <div class="kpi-card em-card">
            <div class="kpi-icon" style="background:rgba(255,193,7,0.15);">
                <i class="bi bi-currency-rupee" style="color:#ffc107;"></i>
            </div>
            <div>
                <div class="kpi-value" style="color:#ffc107;">
                    ₹<fmt:formatNumber value="${totalRevenue}" pattern="#,##0.00"/>
                </div>
                <div class="kpi-label">Total Revenue</div>
            </div>
        </div>
    </div>
</div>

<!-- ================================================================
     Charts Row
     ================================================================ -->
<div class="row g-3 mb-4">

    <!-- Monthly Revenue Bar Chart -->
    <div class="col-lg-8">
        <div class="em-card h-100">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h6 class="mb-0 fw-600">
                    <i class="bi bi-bar-chart-fill me-2 text-primary"></i>Monthly Revenue (Last 12 Months)
                </h6>
            </div>
            <div class="chart-wrapper" style="height:260px;">
                <canvas id="revenueChart"></canvas>
            </div>
        </div>
    </div>

    <!-- Daily Transactions Line Chart -->
    <div class="col-lg-4">
        <div class="em-card h-100">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h6 class="mb-0 fw-600">
                    <i class="bi bi-activity me-2 text-info"></i>Daily Transactions (7 Days)
                </h6>
            </div>
            <div class="chart-wrapper" style="height:260px;">
                <canvas id="dailyTxnChart"></canvas>
            </div>
        </div>
    </div>
</div>

<!-- ================================================================
     Quick Summary Row
     ================================================================ -->
<div class="row g-3">
    <div class="col-12">
        <div class="em-card">
            <h6 class="mb-3 fw-600"><i class="bi bi-info-circle me-2 text-primary"></i>Quick System Summary</h6>
            <div class="row text-center">
                <div class="col-md-3 border-end" style="border-color:rgba(255,255,255,0.08) !important;">
                    <p class="mb-0 fs-5 fw-bold">${totalMachines}</p>
                    <p class="text-muted small mb-0">Total ATMs</p>
                </div>
                <div class="col-md-3 border-end" style="border-color:rgba(255,255,255,0.08) !important;">
                    <p class="mb-0 fs-5 fw-bold text-success">${activeMachines}</p>
                    <p class="text-muted small mb-0">Online</p>
                </div>
                <div class="col-md-3 border-end" style="border-color:rgba(255,255,255,0.08) !important;">
                    <p class="mb-0 fs-5 fw-bold text-warning">${totalMachines - activeMachines}</p>
                    <p class="text-muted small mb-0">Offline / Maintenance</p>
                </div>
                <div class="col-md-3">
                    <p class="mb-0 fs-5 fw-bold text-info">${totalTransactions}</p>
                    <p class="text-muted small mb-0">All-time Dispensing Events</p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- ================================================================
     Chart.js Scripts
     ================================================================ -->
<script>
(function () {
    // Monthly Revenue data from Spring Model
    var monthlyData = ${monthlyRevenueJson};
    var dailyData   = ${dailyTxnJson};

    var gridColor  = 'rgba(255,255,255,0.05)';
    var textColor  = '#8896b0';

    // ---- Revenue Bar Chart ----
    var revenueCtx = document.getElementById('revenueChart').getContext('2d');
    new Chart(revenueCtx, {
        type: 'bar',
        data: {
            labels:   monthlyData.map(function(d){ return d.month; }),
            datasets: [{
                label: 'Revenue (₹)',
                data:  monthlyData.map(function(d){ return d.revenue; }),
                backgroundColor: 'rgba(13,110,253,0.7)',
                borderColor:     'rgba(13,110,253,1)',
                borderWidth: 1,
                borderRadius: 6
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                x: { grid: { color: gridColor }, ticks: { color: textColor, font: { size: 11 } } },
                y: { grid: { color: gridColor }, ticks: {
                    color: textColor, font: { size: 11 },
                    callback: function(val){ return '₹' + val.toLocaleString('en-IN'); }
                }}
            }
        }
    });

    // ---- Daily Transactions Line Chart ----
    var txnCtx = document.getElementById('dailyTxnChart').getContext('2d');
    new Chart(txnCtx, {
        type: 'line',
        data: {
            labels:   dailyData.map(function(d){ return d.day; }),
            datasets: [{
                label: 'Transactions',
                data:  dailyData.map(function(d){ return d.txnCount; }),
                borderColor: '#0dcaf0',
                backgroundColor: 'rgba(13,202,240,0.1)',
                fill: true,
                tension: 0.4,
                pointBackgroundColor: '#0dcaf0',
                pointRadius: 4
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                x: { grid: { color: gridColor }, ticks: { color: textColor } },
                y: { grid: { color: gridColor }, ticks: { color: textColor, stepSize: 1 } }
            }
        }
    });
})();
</script>

<%@ include file="common/footer.jsp" %>
