package com.emilk.controller;

import com.emilk.dao.MachineDAO;
import com.emilk.dao.TransactionDAO;
import com.emilk.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;

/**
 * TransactionController — readonly view of transactions.
 */
@Controller
@RequestMapping("/transactions")
public class TransactionController {

    @Autowired private TransactionDAO transactionDAO;
    @Autowired private MachineDAO     machineDAO;

    @GetMapping
    public String list(Model model, HttpSession session) {
        User u = (User) session.getAttribute("loggedInUser");
        if (u == null) return "redirect:/login";

        if ("IDMC_ADMIN".equals(u.getRole())) {
            model.addAttribute("transactions", transactionDAO.findAll());
        } else {
            model.addAttribute("transactions", transactionDAO.findByCustomer(u.getCustomerId()));
        }
        model.addAttribute("currentPage", "transactions");
        return "transactions";
    }
}
