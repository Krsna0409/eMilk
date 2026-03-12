/* =========================================================
   eMilk ATM System — Global App JS
   ========================================================= */

$(function () {

    /* ---- Sidebar toggle ---- */
    var $sidebar     = $('#sidebar');
    var $main        = $('#mainContent');
    var $footer      = $('.em-footer');
    var collapsed    = false;

    $('#sidebarToggleBtn').on('click', function () {
        collapsed = !collapsed;
        $sidebar.toggleClass('collapsed', collapsed);
        $main.toggleClass('sidebar-collapsed', collapsed);
        $footer.toggleClass('sidebar-collapsed', collapsed);
    });

    /* ---- Auto-dismiss alerts after 4 seconds ---- */
    setTimeout(function () {
        $('.alert-dismissible').fadeOut('slow');
    }, 4000);

    /* ---- Confirm delete dialog for inline delete buttons ---- */
    $(document).on('click', '.btn-delete-confirm', function (e) {
        if (!confirm('Are you sure you want to delete this record? This action cannot be undone.')) {
            e.preventDefault();
        }
    });

    /* ---- AJAX success/error toast helper ---- */
    window.showToast = function (message, type) {
        type = type || 'success';
        var toast = $('<div class="em-alert alert alert-' + type + ' alert-dismissible fade show position-fixed" ' +
            'style="top:70px;right:20px;z-index:9999;min-width:280px;" role="alert">' +
            '<i class="bi bi-' + (type === 'success' ? 'check-circle' : 'exclamation-triangle') + ' me-2"></i>' +
            message +
            '<button type="button" class="btn-close" data-bs-dismiss="alert"></button>' +
            '</div>');
        $('body').append(toast);
        setTimeout(function () { toast.alert('close'); }, 4000);
    };

});
