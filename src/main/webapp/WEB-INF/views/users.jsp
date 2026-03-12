<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="common/header.jsp" %>
<%@ include file="common/sidebar.jsp" %>

<div class="page-header d-flex align-items-center justify-content-between">
    <div>
        <h1><i class="bi bi-people me-2 text-primary"></i>User Management</h1>
        <p class="text-muted mb-0 small">Manage system user accounts and roles</p>
    </div>
    <button class="btn btn-em-primary" data-bs-toggle="modal" data-bs-target="#userModal" onclick="resetUserForm()">
        <i class="bi bi-person-plus me-1"></i> Add User
    </button>
</div>

<!-- Flash messages -->
<c:if test="${not empty successMsg}">
    <div class="alert alert-success alert-dismissible fade show">
        <i class="bi bi-check-circle me-2"></i>${successMsg}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${not empty errorMsg}">
    <div class="alert alert-danger alert-dismissible fade show">
        <i class="bi bi-exclamation-triangle me-2"></i>${errorMsg}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<!-- Users Table -->
<div class="em-card p-0">
    <div class="table-responsive">
        <table class="table em-table mb-0">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Full Name</th>
                    <th>Email</th>
                    <th>Role</th>
                    <th>Customer</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="u" items="${users}" varStatus="st">
                    <tr>
                        <td class="text-muted">${st.count}</td>
                        <td>
                            <i class="bi bi-person-circle me-1 text-primary"></i>
                            <c:out value="${u.fullName}"/>
                        </td>
                        <td><c:out value="${u.email}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.role == 'IDMC_ADMIN'}">
                                    <span class="badge" style="background:rgba(220,53,69,0.15);color:#dc3545;border:1px solid rgba(220,53,69,0.3);">IDMC Admin</span>
                                </c:when>
                                <c:when test="${u.role == 'CUST_ADMIN'}">
                                    <span class="badge" style="background:rgba(13,110,253,0.15);color:#0d6efd;border:1px solid rgba(13,110,253,0.3);">Cust Admin</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-secondary">Operator</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${u.customerId == null}">
                                    <span class="text-muted">— (IDMC)</span>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="cust" items="${customers}">
                                        <c:if test="${cust.id == u.customerId}">
                                            <c:out value="${cust.name}"/>
                                        </c:if>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${u.active}">
                                    <span class="badge badge-active rounded-pill px-3">Active</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-inactive rounded-pill px-3">Inactive</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <button class="btn btn-sm btn-em-edit me-1"
                                    onclick="editUser(${u.id},'<c:out value="${u.fullName}"/>',
                                    '<c:out value="${u.email}"/>','${u.role}',
                                    '${u.customerId != null ? u.customerId : ""}')">
                                <i class="bi bi-pencil"></i>
                            </button>
                            <!-- Prevent deactivating own account -->
                            <c:if test="${u.id != sessionScope.loggedInUser.id}">
                                <form action="${pageContext.request.contextPath}/users/delete/${u.id}"
                                      method="post" class="d-inline"
                                      onsubmit="return confirm('Deactivate this user?')">
                                    <button type="submit" class="btn btn-sm btn-em-danger">
                                        <i class="bi bi-person-x"></i>
                                    </button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty users}">
                    <tr><td colspan="7" class="text-center text-muted py-4">No users found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<!-- Add/Edit User Modal -->
<div class="modal fade" id="userModal" tabindex="-1">
    <div class="modal-dialog">
        <form action="${pageContext.request.contextPath}/users/save" method="post">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="userModalTitle">Add User</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="id" id="userId" value="0"/>
                    <div class="mb-3">
                        <label class="form-label">Full Name *</label>
                        <input type="text" name="fullName" id="uFullName" class="form-control" required/>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Email Address *</label>
                        <input type="email" name="email" id="uEmail" class="form-control" required/>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" id="pwLabel">Password *</label>
                        <input type="password" name="rawPassword" id="uPassword" class="form-control"
                               placeholder="Leave blank to keep existing password"/>
                        <small class="text-muted" id="pwHint"></small>
                    </div>
                    <!-- Role only for IDMC_ADMIN -->
                    <c:if test="${sessionScope.loggedInUser.role == 'IDMC_ADMIN'}">
                        <div class="mb-3">
                            <label class="form-label">Role *</label>
                            <select name="role" id="uRole" class="form-select">
                                <option value="IDMC_ADMIN">IDMC Admin</option>
                                <option value="CUST_ADMIN">Customer Admin</option>
                                <option value="USER">Operator (User)</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Customer</label>
                            <select name="customerId" id="uCustomer" class="form-select">
                                <option value="">— None (IDMC Admin) —</option>
                                <c:forEach var="cust" items="${customers}">
                                    <option value="${cust.id}"><c:out value="${cust.name}"/></option>
                                </c:forEach>
                            </select>
                        </div>
                    </c:if>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-em-primary"><i class="bi bi-save me-1"></i>Save</button>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
function resetUserForm() {
    document.getElementById('userModalTitle').textContent = 'Add User';
    document.getElementById('userId').value = '0';
    ['uFullName','uEmail','uPassword'].forEach(function(id){ document.getElementById(id).value = ''; });
    var hint = document.getElementById('pwHint');
    if (hint) hint.textContent = '';
    var role = document.getElementById('uRole');
    if (role) role.value = 'USER';
    var cust = document.getElementById('uCustomer');
    if (cust) cust.value = '';
}
function editUser(id, name, email, role, custId) {
    document.getElementById('userModalTitle').textContent = 'Edit User';
    document.getElementById('userId').value      = id;
    document.getElementById('uFullName').value   = name;
    document.getElementById('uEmail').value      = email;
    document.getElementById('uPassword').value   = '';
    var hint = document.getElementById('pwHint');
    if (hint) hint.textContent = 'Leave blank to keep the existing password.';
    var roleEl = document.getElementById('uRole');
    if (roleEl) roleEl.value = role;
    var custEl = document.getElementById('uCustomer');
    if (custEl) custEl.value = custId;
    new bootstrap.Modal(document.getElementById('userModal')).show();
}
</script>

<%@ include file="common/footer.jsp" %>
