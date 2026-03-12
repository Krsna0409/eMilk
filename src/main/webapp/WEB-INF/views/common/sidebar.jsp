<%-- sidebar.jsp: Role-based collapsible sidebar navigation --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<nav id="sidebar" class="em-sidebar">
    <ul class="sidebar-nav list-unstyled mb-0">

        <!-- Dashboard — visible to ALL roles -->
        <li class="sidebar-item">
            <a href="${pageContext.request.contextPath}/dashboard"
               class="sidebar-link ${currentPage == 'dashboard' ? 'active' : ''}">
                <i class="bi bi-speedometer2"></i>
                <span class="sidebar-label">Dashboard</span>
            </a>
        </li>

        <!-- Customers — IDMC_ADMIN only -->
        <c:if test="${sessionScope.loggedInUser.role == 'IDMC_ADMIN'}">
            <li class="sidebar-item">
                <a href="${pageContext.request.contextPath}/customers"
                   class="sidebar-link ${currentPage == 'customers' ? 'active' : ''}">
                    <i class="bi bi-building"></i>
                    <span class="sidebar-label">Customers</span>
                </a>
            </li>
        </c:if>

        <!-- Machines — IDMC_ADMIN and CUST_ADMIN -->
        <c:if test="${sessionScope.loggedInUser.role == 'IDMC_ADMIN' || sessionScope.loggedInUser.role == 'CUST_ADMIN'}">
            <li class="sidebar-item">
                <a href="${pageContext.request.contextPath}/machines"
                   class="sidebar-link ${currentPage == 'machines' ? 'active' : ''}">
                    <i class="bi bi-cpu"></i>
                    <span class="sidebar-label">Machines</span>
                </a>
            </li>
        </c:if>

        <!-- Users — IDMC_ADMIN and CUST_ADMIN -->
        <c:if test="${sessionScope.loggedInUser.role == 'IDMC_ADMIN' || sessionScope.loggedInUser.role == 'CUST_ADMIN'}">
            <li class="sidebar-item">
                <a href="${pageContext.request.contextPath}/users"
                   class="sidebar-link ${currentPage == 'users' ? 'active' : ''}">
                    <i class="bi bi-people"></i>
                    <span class="sidebar-label">Users</span>
                </a>
            </li>
        </c:if>

        <!-- Transactions — ALL roles -->
        <li class="sidebar-item">
            <a href="${pageContext.request.contextPath}/transactions"
               class="sidebar-link ${currentPage == 'transactions' ? 'active' : ''}">
                <i class="bi bi-receipt"></i>
                <span class="sidebar-label">Transactions</span>
            </a>
        </li>

        <!-- Reports — IDMC_ADMIN and CUST_ADMIN -->
        <c:if test="${sessionScope.loggedInUser.role == 'IDMC_ADMIN' || sessionScope.loggedInUser.role == 'CUST_ADMIN'}">
            <li class="sidebar-item">
                <a href="${pageContext.request.contextPath}/reports"
                   class="sidebar-link ${currentPage == 'reports' ? 'active' : ''}">
                    <i class="bi bi-bar-chart-line"></i>
                    <span class="sidebar-label">Reports</span>
                </a>
            </li>
        </c:if>

    </ul>
</nav>

<!-- Main content area starts here -->
<main class="em-main-content" id="mainContent">
