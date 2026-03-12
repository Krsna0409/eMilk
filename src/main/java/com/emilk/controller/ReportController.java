package com.emilk.controller;

import com.emilk.dao.ReportDAO;
import com.emilk.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.util.Calendar;

/**
 * ReportController — monthly reconciliation report page at /reports.
 */
@Controller
@RequestMapping("/reports")
public class ReportController {

    @Autowired private ReportDAO reportDAO;

    @GetMapping
    public String reports(
            @RequestParam(value = "year",  required = false) Integer year,
            @RequestParam(value = "month", required = false) Integer month,
            Model model,
            HttpSession session) {

        User me = (User) session.getAttribute("loggedInUser");
        if (me == null) return "redirect:/login";

        // Default to current year and month
        Calendar cal = Calendar.getInstance();
        if (year  == null) year  = cal.get(Calendar.YEAR);
        if (month == null) month = cal.get(Calendar.MONTH) + 1; // Calendar.MONTH is 0-based

        model.addAttribute("selectedYear",  year);
        model.addAttribute("selectedMonth", month);
        model.addAttribute("availableYears", reportDAO.getAvailableYears());

        if ("IDMC_ADMIN".equals(me.getRole())) {
            // IDMC Admin sees all customers' monthly report + annual summary
            model.addAttribute("monthlyReport",   reportDAO.getMonthlyReportAll(year, month));
            model.addAttribute("annualSummary",    reportDAO.getCustomerRevenueSummary(year));
        } else if ("CUST_ADMIN".equals(me.getRole())) {
            // Customer Admin sees machine-level breakdown for their customer
            model.addAttribute("machineReport",
                    reportDAO.getMonthlyReportByCustomer(me.getCustomerId(), year, month));
        } else {
            return "redirect:/dashboard";
        }

        model.addAttribute("currentPage", "reports");
        return "reports";
    }
}
