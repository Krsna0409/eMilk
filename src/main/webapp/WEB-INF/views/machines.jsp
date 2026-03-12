<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="common/header.jsp" %>
<%@ include file="common/sidebar.jsp" %>

<div class="page-header d-flex align-items-center justify-content-between">
    <div>
        <h1><i class="bi bi-cpu me-2 text-primary"></i>Machines</h1>
        <p class="text-muted mb-0 small">Manage milk ATM units across all locations</p>
    </div>
    <button class="btn btn-em-primary" data-bs-toggle="modal" data-bs-target="#machineModal" onclick="resetMachineForm()">
        <i class="bi bi-plus-circle me-1"></i> Add Machine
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

<!-- Machines Table -->
<div class="em-card p-0">
    <div class="table-responsive">
        <table class="table em-table mb-0">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Machine Code</th>
                    <th>Location</th>
                    <th>Customer</th>
                    <th>Capacity (L)</th>
                    <th>Installed On</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="m" items="${machines}" varStatus="st">
                    <tr>
                        <td class="text-muted">${st.count}</td>
                        <td class="fw-bold text-info"><c:out value="${m.machineCode}"/></td>
                        <td><c:out value="${m.location}"/></td>
                        <td><c:out value="${m.customerName}"/></td>
                        <td>${m.capacityLtr}</td>
                        <td>${m.installedOn}</td>
                        <td>
                            <c:choose>
                                <c:when test="${m.status == 'ACTIVE'}">
                                    <span class="badge badge-active rounded-pill px-3">Active</span>
                                </c:when>
                                <c:when test="${m.status == 'MAINTENANCE'}">
                                    <span class="badge badge-maintenance rounded-pill px-3">Maintenance</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-inactive rounded-pill px-3">Inactive</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <button class="btn btn-sm btn-em-edit me-1"
                                    onclick="editMachine(${m.id},'<c:out value="${m.machineCode}"/>',
                                    '<c:out value="${m.location}"/>',${m.customerId},
                                    ${m.capacityLtr},'${m.status}','${m.installedOn}')">
                                <i class="bi bi-pencil"></i>
                            </button>
                            <form action="${pageContext.request.contextPath}/machines/delete/${m.id}"
                                  method="post" class="d-inline"
                                  onsubmit="return confirm('Delete this machine?')">
                                <button type="submit" class="btn btn-sm btn-em-danger">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty machines}">
                    <tr><td colspan="8" class="text-center text-muted py-4">No machines found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<!-- Add/Edit Machine Modal -->
<div class="modal fade" id="machineModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <form action="${pageContext.request.contextPath}/machines/save" method="post">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="machineModalTitle">Add Machine</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="id" id="machineId" value="0"/>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Machine Code *</label>
                            <input type="text" name="machineCode" id="mCode" class="form-control"
                                   placeholder="e.g. ATM-MUM-001" required/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Customer *</label>
                            <select name="customerId" id="mCustomer" class="form-select" required>
                                <option value="">-- Select Customer --</option>
                                <c:forEach var="cust" items="${customers}">
                                    <option value="${cust.id}"><c:out value="${cust.name}"/></option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-12">
                            <label class="form-label">Location</label>
                            <input type="text" name="location" id="mLocation" class="form-control"
                                   placeholder="e.g. Andheri West, Mumbai"/>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Capacity (Litres)</label>
                            <input type="number" name="capacityLtr" id="mCapacity" class="form-control"
                                   value="100" step="0.01" min="1"/>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Status</label>
                            <select name="status" id="mStatus" class="form-select">
                                <option value="ACTIVE">Active</option>
                                <option value="INACTIVE">Inactive</option>
                                <option value="MAINTENANCE">Maintenance</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Installed On</label>
                            <input type="date" name="installedOnStr" id="mInstalled" class="form-control"/>
                        </div>
                    </div>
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
function resetMachineForm() {
    document.getElementById('machineModalTitle').textContent = 'Add Machine';
    document.getElementById('machineId').value = '0';
    ['mCode','mLocation','mInstalled'].forEach(function(id){ document.getElementById(id).value = ''; });
    document.getElementById('mCapacity').value = '100';
    document.getElementById('mStatus').value = 'ACTIVE';
    document.getElementById('mCustomer').value = '';
}
function editMachine(id, code, location, custId, capacity, status, installed) {
    document.getElementById('machineModalTitle').textContent = 'Edit Machine';
    document.getElementById('machineId').value   = id;
    document.getElementById('mCode').value       = code;
    document.getElementById('mLocation').value   = location;
    document.getElementById('mCustomer').value   = custId;
    document.getElementById('mCapacity').value   = capacity;
    document.getElementById('mStatus').value     = status;
    document.getElementById('mInstalled').value  = installed;
    new bootstrap.Modal(document.getElementById('machineModal')).show();
}
</script>

<%@ include file="common/footer.jsp" %>
