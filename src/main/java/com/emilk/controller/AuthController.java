package com.emilk.controller;

import com.emilk.dao.UserDAO;
import com.emilk.model.User;
import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpSession;

/**
 * AuthController — handles /login (GET + POST) and /logout.
 */
@Controller
public class AuthController {

    @Autowired
    private UserDAO userDAO;

    /** GET /login — show the login form. */
    @GetMapping("/login")
    public String showLoginForm(HttpSession session) {
        // If already logged in, go straight to dashboard
        if (session.getAttribute("loggedInUser") != null) {
            return "redirect:/dashboard";
        }
        return "login";   // -> WEB-INF/views/login.jsp
    }

    /** POST /login — validate credentials. */
    @PostMapping("/login")
    public String processLogin(
            @RequestParam("email")    String email,
            @RequestParam("password") String password,
            HttpSession session,
            Model model) {

        // 1. Look up user by email
        User user = userDAO.findByEmail(email.trim().toLowerCase());

        // 2. Check user exists and password matches BCrypt hash
        if (user == null || !BCrypt.checkpw(password, user.getPassword())) {
            model.addAttribute("error", "Invalid email or password. Please try again.");
            return "login";
        }

        // 3. Store user in session — available across all pages
        session.setAttribute("loggedInUser", user);

        // 4. Redirect to dashboard
        return "redirect:/dashboard";
    }

    /** GET /logout — invalidate session and redirect to login. */
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login?logout=true";
    }
}
