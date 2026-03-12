package com.emilk.controller;

import com.emilk.dao.CustomerDAO;
import com.emilk.model.Customer;
import com.emilk.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

/**
 * CustomerController — handles /customers list, add, edit, delete.
 * IDMC_ADMIN only (enforced by role check).
 */
@Controller
@RequestMapping("/customers")
public class CustomerController {

    @Autowired private CustomerDAO customerDAO;

    /** GET /customers — list all customers */
    @GetMapping
    public String list(Model model, HttpSession session) {
        if (!isAdmin(session)) return "redirect:/dashboard";
        model.addAttribute("customers", customerDAO.findAll());
        model.addAttribute("currentPage", "customers");
        return "customers";
    }

    /** POST /customers/save — create or update */
    @PostMapping("/save")
    public String save(@ModelAttribute Customer customer,
                       HttpSession session,
                       RedirectAttributes ra) {
        if (!isAdmin(session)) return "redirect:/dashboard";
        try {
            if (customer.getId() == 0) {
                customerDAO.save(customer);
                ra.addFlashAttribute("successMsg", "Customer added successfully.");
            } else {
                customerDAO.update(customer);
                ra.addFlashAttribute("successMsg", "Customer updated successfully.");
            }
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Error: " + e.getMessage());
        }
        return "redirect:/customers";
    }

    /** GET /customers/edit/{id} — returns JSON for modal population via AJAX */
    @GetMapping("/edit/{id}")
    @ResponseBody
    public Customer edit(@PathVariable int id, HttpSession session) {
        if (!isAdmin(session)) return null;
        return customerDAO.findById(id);
    }

    /** POST /customers/delete/{id} — soft delete */
    @PostMapping("/delete/{id}")
    public String delete(@PathVariable int id,
                         HttpSession session,
                         RedirectAttributes ra) {
        if (!isAdmin(session)) return "redirect:/dashboard";
        customerDAO.delete(id);
        ra.addFlashAttribute("successMsg", "Customer deactivated.");
        return "redirect:/customers";
    }

    private boolean isAdmin(HttpSession session) {
        User u = (User) session.getAttribute("loggedInUser");
        return u != null && "IDMC_ADMIN".equals(u.getRole());
    }
}
