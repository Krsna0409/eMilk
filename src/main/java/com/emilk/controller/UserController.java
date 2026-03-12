package com.emilk.controller;

import com.emilk.dao.CustomerDAO;
import com.emilk.dao.UserDAO;
import com.emilk.model.User;
import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

/**
 * UserController — handles /users CRUD.
 * IDMC_ADMIN sees all users; CUST_ADMIN sees users in their customer only.
 */
@Controller
@RequestMapping("/users")
public class UserController {

    @Autowired private UserDAO     userDAO;
    @Autowired private CustomerDAO customerDAO;

    /** GET /users — list users */
    @GetMapping
    public String list(Model model, HttpSession session) {
        User me = currentUser(session);
        if (me == null) return "redirect:/login";

        if ("IDMC_ADMIN".equals(me.getRole())) {
            model.addAttribute("users", userDAO.findAll());
        } else if ("CUST_ADMIN".equals(me.getRole())) {
            model.addAttribute("users", userDAO.findByCustomer(me.getCustomerId()));
        } else {
            return "redirect:/dashboard";   // plain operators cannot manage users
        }

        model.addAttribute("customers", customerDAO.findAll());
        model.addAttribute("currentPage", "users");
        return "users";
    }

    /** POST /users/save — create or update a user */
    @PostMapping("/save")
    public String save(@ModelAttribute User user,
                       @RequestParam(value = "rawPassword", required = false) String rawPassword,
                       HttpSession session,
                       RedirectAttributes ra) {

        User me = currentUser(session);
        if (me == null) return "redirect:/login";

        try {
            if (user.getId() == 0) {
                // New user — password required
                if (rawPassword == null || rawPassword.trim().isEmpty()) {
                    ra.addFlashAttribute("errorMsg", "Password is required for a new user.");
                    return "redirect:/users";
                }
                user.setPassword(BCrypt.hashpw(rawPassword, BCrypt.gensalt(10)));

                // CUST_ADMIN can only create users under their own customer
                if ("CUST_ADMIN".equals(me.getRole())) {
                    user.setCustomerId(me.getCustomerId());
                    user.setRole("USER");   // CUST_ADMIN cannot create other admins
                }

                userDAO.save(user);
                ra.addFlashAttribute("successMsg", "User created successfully.");
            } else {
                // Existing user — update fields; update password only if provided
                userDAO.update(user);
                if (rawPassword != null && !rawPassword.trim().isEmpty()) {
                    userDAO.updatePassword(user.getId(), BCrypt.hashpw(rawPassword, BCrypt.gensalt(10)));
                }
                ra.addFlashAttribute("successMsg", "User updated successfully.");
            }
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Error: " + e.getMessage());
        }
        return "redirect:/users";
    }

    /** GET /users/edit/{id} — returns user JSON for AJAX modal population */
    @GetMapping("/edit/{id}")
    @ResponseBody
    public User edit(@PathVariable int id) {
        User u = userDAO.findById(id);
        if (u != null) u.setPassword("");   // never expose hash to frontend
        return u;
    }

    /** POST /users/delete/{id} — soft-deactivate */
    @PostMapping("/delete/{id}")
    public String delete(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        User me = currentUser(session);
        if (me == null) return "redirect:/login";
        if (me.getId() == id) {
            ra.addFlashAttribute("errorMsg", "You cannot deactivate your own account.");
            return "redirect:/users";
        }
        userDAO.deactivate(id);
        ra.addFlashAttribute("successMsg", "User deactivated.");
        return "redirect:/users";
    }

    private User currentUser(HttpSession session) {
        return (User) session.getAttribute("loggedInUser");
    }
}
