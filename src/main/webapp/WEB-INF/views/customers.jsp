<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="common/header.jsp" %>
<%@ include file="common/sidebar.jsp" %>

<div class="page-header d-flex align-items-center justify-content-between">
    <div>
        <h1><i class="bi bi-building me-2 text-primary"></i>Customers</h1>
        <p class="text-muted mb-0 small">Manage client organizations that operate eMilk ATMs</p>
    </div>
    <button class="btn btn-em-primary" data-bs-toggle="modal" data-bs-target="#customerModal" onclick="resetForm()">
        <i class="bi bi-plus-circle me-1"></i> Add Customer
    </button>
</div>

<!-- Flash messages -->
<c:if test="${not empty successMsg}">
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        <i class="bi bi-check-circle me-2"></i>${successMsg}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${not empty errorMsg}">
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        <i class="bi bi-exclamation-triangle me-2"></i>${errorMsg}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<!-- Customers Table -->
<div class="em-card p-0">
    <div class="table-responsive">
        <table class="table em-table mb-0">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Company Name</th>
                    <th>Contact</th>
                    <th>Email</th>
                    <th>Phone</th>
                    <th>City / State</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="c" items="${customers}" varStatus="st">
                    <tr>
                        <td class="text-muted">${st.count}</td>
                        <td class="fw-500"><c:out value="${c.name}"/></td>
                        <td><c:out value="${c.contactName}"/></td>
                        <td><c:out value="${c.email}"/></td>
                        <td><c:out value="${c.phone}"/></td>
                        <td><c:out value="${c.city}"/>, <c:out value="${c.state}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${c.active}">
                                    <span class="badge badge-active rounded-pill px-3 py-1">Active</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-inactive rounded-pill px-3 py-1">Inactive</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <button class="btn btn-sm btn-em-edit me-1"
                                    onclick="editCustomer(${c.id},'<c:out value="${c.name}"/>',
                                    '<c:out value="${c.contactName}"/>','<c:out value="${c.email}"/>',
                                    '<c:out value="${c.phone}"/>','<c:out value="${c.address}"/>',
                                    '<c:out value="${c.city}"/>','<c:out value="${c.state}"/>')">
                                <i class="bi bi-pencil"></i>
                            </button>
                            <form action="${pageContext.request.contextPath}/customers/delete/${c.id}"
                                  method="post" class="d-inline"
                                  onsubmit="return confirm('Deactivate this customer?')">
                                <button type="submit" class="btn btn-sm btn-em-danger">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty customers}">
                    <tr><td colspan="8" class="text-center text-muted py-4">No customers found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<!-- Add/Edit Customer Modal -->
<div class="modal fade" id="customerModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <form action="${pageContext.request.contextPath}/customers/save" method="post">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="modalTitle">Add Customer</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="id" id="customerId" value="0"/>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Company Name *</label>
                            <input type="text" name="name" id="custName" class="form-control" required/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Contact Person</label>
                            <input type="text" name="contactName" id="custContact" class="form-control"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Email *</label>
                            <input type="email" name="email" id="custEmail" class="form-control" required/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Phone</label>
                            <input type="text" name="phone" id="custPhone" class="form-control"/>
                        </div>
                        <div class="col-12">
                            <label class="form-label">Address</label>
                            <textarea name="address" id="custAddress" class="form-control" rows="2"></textarea>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">City</label>
                            <input type="text" name="city" id="custCity" class="form-control"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">State</label>
                            <input type="text" name="state" id="custState" class="form-control"/>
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
function resetForm() {
    document.getElementById('modalTitle').textContent = 'Add Customer';
    document.getElementById('customerId').value = '0';
    ['custName','custContact','custEmail','custPhone','custAddress','custCity','custState']
        .forEach(function(id){ document.getElementById(id).value = ''; });
}
function editCustomer(id, name, contact, email, phone, address, city, state) {
    document.getElementById('modalTitle').textContent = 'Edit Customer';
    document.getElementById('customerId').value  = id;
    document.getElementById('custName').value    = name;
    document.getElementById('custContact').value = contact;
    document.getElementById('custEmail').value   = email;
    document.getElementById('custPhone').value   = phone;
    document.getElementById('custAddress').value = address;
    document.getElementById('custCity').value    = city;
    document.getElementById('custState').value   = state;
    new bootstrap.Modal(document.getElementById('customerModal')).show();
}
</script>

<%@ include file="common/footer.jsp" %>
