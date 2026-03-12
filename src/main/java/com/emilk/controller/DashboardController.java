package com.emilk.controller;

import com.emilk.dao.DashboardDAO;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;
import java.util.Map;

/**
 * DashboardController — serves the /dashboard page with KPI + chart data.
 */
@Controller
public class DashboardController {

    @Autowired
    private DashboardDAO dashboardDAO;

    @GetMapping("/dashboard")
    public String dashboard(Model model) throws Exception {

        // ---- KPI metrics ----
        model.addAttribute("totalMachines",     dashboardDAO.getTotalMachines());
        model.addAttribute("activeMachines",    dashboardDAO.getActiveMachines());
        model.addAttribute("totalTransactions", dashboardDAO.getTotalTransactions());
        model.addAttribute("totalRevenue",      dashboardDAO.getTotalRevenue());

        // ---- Chart data: serialize to JSON for Chart.js ----
        ObjectMapper mapper = new ObjectMapper();

        List<Map<String, Object>> monthlyRevenue = dashboardDAO.getMonthlyRevenue();
        List<Map<String, Object>> dailyTxns      = dashboardDAO.getDailyTransactions();

        model.addAttribute("monthlyRevenueJson", mapper.writeValueAsString(monthlyRevenue));
        model.addAttribute("dailyTxnJson",       mapper.writeValueAsString(dailyTxns));

        // Tell sidebar which item is active
        model.addAttribute("currentPage", "dashboard");

        return "dashboard";   // -> WEB-INF/views/dashboard.jsp
    }
}
